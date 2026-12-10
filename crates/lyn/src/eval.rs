//! Tree-walk interpreter (prototipo). Validar semántica antes de codegen nativo.

use std::cell::Cell;
use std::collections::HashMap;
use std::io::Write;

use crate::ast::{BinOp, EpistemicTag, Expr, FnItem, Item, Module, Pattern, Stmt};
use std::thread;
use std::time::Duration;
use crate::check;
use crate::error::{Error, Result};
use crate::host;

thread_local! {
    /// Remaining `@fuel` for the current contract frame (None = unlimited).
    static CONTRACT_FUEL: Cell<Option<i64>> = const { Cell::new(None) };
}

fn burn_fuel(where_: &str) -> Result<()> {
    CONTRACT_FUEL.with(|c| {
        let Some(left) = c.get() else {
            return Ok(());
        };
        if left <= 0 {
            return Err(Error::Runtime {
                message: format!("E504: fuel exhausted in {where_}"),
            });
        }
        c.set(Some(left - 1));
        Ok(())
    })
}

/// Remaining `@fuel` in the current frame, or `-1` if unlimited (F-NS-08).
pub fn contract_fuel_left() -> i64 {
    CONTRACT_FUEL.get().unwrap_or(-1)
}

#[derive(Debug, Clone, PartialEq)]
pub enum Value {
    Unit,
    Str(String),
    Int(i64),
    Float(f64),
    /// F-ML-03 forward-mode dual (primal + tangent); not a surface type.
    Dual {
        primal: f64,
        tangent: f64,
    },
    /// F-HF-01 epistemic wrapper.
    Epistemic {
        tag: EpistemicTag,
        value: Box<Value>,
    },
    /// F-NS-01 content-addressed memory ref (`@mem:hash`).
    MemRef {
        hash: String,
    },
    Bool(bool),
    List(Vec<Value>),
    /// F-ML-01 — row-major tensor; `shape` product must equal `data.len()`.
    Tensor {
        shape: Vec<i64>,
        data: Vec<Value>,
    },
    /// String-keyed map (Wave 2).
    Map(HashMap<String, Value>),
    Record {
        name: String,
        fields: HashMap<String, Value>,
    },
    /// Concurrent task id (see `task` registry).
    Task(u64),
    /// Channel id (see `channel` registry).
    Chan(u64),
    /// First-class function (module fn name).
    FnRef(String),
    /// Closure with captured env.
    Closure {
        params: Vec<String>,
        body: Box<Expr>,
        env: HashMap<String, Value>,
    },
}

enum Flow {
    Value(Value),
    Return(Value),
}

impl Flow {
    fn value(self) -> Result<Value> {
        match self {
            Flow::Value(v) => Ok(v),
            Flow::Return(v) => Ok(v),
        }
    }

    fn unwrap_value(self) -> Result<Value> {
        match self {
            Flow::Value(v) => Ok(v),
            Flow::Return(_) => Err(Error::Runtime {
                message: "unexpected early return in expression".into(),
            }),
        }
    }
}

impl std::fmt::Display for Value {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            Value::Unit => write!(f, "()"),
            Value::Str(s) => write!(f, "{s}"),
            Value::Int(n) => write!(f, "{n}"),
            Value::Float(n) => write!(f, "{n}"),
            Value::Dual { primal, tangent } => write!(f, "Dual({primal},{tangent})"),
            Value::Epistemic { tag, value } => write!(f, "{}[{value}]", tag.as_str()),
            Value::MemRef { hash } => write!(f, "@mem:{hash}"),
            Value::Bool(b) => write!(f, "{b}"),
            Value::List(xs) => {
                write!(f, "[")?;
                for (i, x) in xs.iter().enumerate() {
                    if i > 0 {
                        write!(f, ", ")?;
                    }
                    write!(f, "{x}")?;
                }
                write!(f, "]")
            }
            Value::Tensor { shape, data } => {
                write!(f, "Ten{:?}{{", shape)?;
                for (i, x) in data.iter().enumerate() {
                    if i > 0 {
                        write!(f, ",")?;
                    }
                    write!(f, "{x}")?;
                }
                write!(f, "}}")
            }
            Value::Map(m) => {
                write!(f, "{{")?;
                let mut keys: Vec<_> = m.keys().collect();
                keys.sort();
                for (i, k) in keys.iter().enumerate() {
                    if i > 0 {
                        write!(f, ", ")?;
                    }
                    write!(f, " {k}: {}", m.get(*k).unwrap())?;
                }
                write!(f, " }}")
            }
            Value::Record { name, fields } => {
                write!(f, "{name} {{")?;
                let mut keys: Vec<_> = fields.keys().collect();
                keys.sort();
                for (i, k) in keys.iter().enumerate() {
                    if i > 0 {
                        write!(f, ", ")?;
                    }
                    write!(f, " {k}: {}", fields.get(*k).unwrap())?;
                }
                write!(f, " }}")
            }
            Value::Task(id) => write!(f, "Task#{id}"),
            Value::Chan(id) => write!(f, "Chan#{id}"),
            Value::FnRef(n) => write!(f, "fn:{n}"),
            Value::Closure { params, .. } => {
                write!(f, "|{}| …", params.join(", "))
            }
        }
    }
}

/// Run `main` in a checked module. Writes builtin `print` to `out`.
/// #30 — run the interpreter on a large-stack thread so deep recursion (after
/// the user raises `recursion_limit(n)`) does not abort the process with a raw
/// stack overflow. The default 1024-frame guard (`quota.rs`) keeps ordinary
/// runs a clean `E506`; this thread gives raised limits real headroom.
pub fn run_module(module: &Module, out: &mut dyn Write) -> Result<Value> {
    let module = module.clone();
    // #30: kits are thread-local — carry the caller's registry to the worker.
    let kits = crate::host_kits::snapshot_kits();
    let spawned = std::thread::Builder::new()
        // #30: 1 GiB virtual reservation (lazily committed) — a Lyn call
        // costs several Rust frames, so ~10k+ deep recursion needs headroom.
        .stack_size(1024 * 1024 * 1024)
        .spawn(move || {
            crate::host_kits::restore_kits(kits.0, kits.1);
            let mut buf: Vec<u8> = Vec::new();
            let r = run_module_inner(&module, &mut buf);
            (r, buf)
        });
    let (r, buf) = match spawned {
        Ok(handle) => match handle.join() {
            Ok(pair) => pair,
            Err(_) => {
                return Err(Error::Runtime {
                    message: "interpreter thread panicked (deep recursion? reduce depth or raise recursion_limit(n))".into(),
                });
            }
        },
        Err(_) => {
            return Err(Error::Runtime {
                message: "cannot spawn interpreter thread".into(),
            });
        }
    };
    out.write_all(&buf).ok();
    r
}

/// #30/#35: (re-)register thread-local host kits + reset global execution
/// state. Shared by `run_module_inner` (eval worker thread) and the
/// `--parity` native runner so both see the same builtin surface and clean
/// state. Idempotent per thread.
pub fn prepare_thread_state() {
    crate::process_cli::ensure_os_kit();
    let _ = crate::py_lib::register_py_lib_kit();
    let _ = crate::port_kit::register_oracle_kit();
    crate::mem::reset();
    crate::intent_auction::reset();
    crate::quota::reset();
    crate::sandbox::reset();
    crate::clock::reset();
    crate::lod::reset();
    crate::skill::reset();
    crate::scar::reset();
    crate::constitution::reset();
    crate::resource::reset();
    crate::stagnation::reset();
    crate::checkpoint::reset();
    crate::audit::reset();
    crate::state_hist::reset();
    crate::reputation::reset();
    crate::degrade::reset();
    crate::batch::reset();
    crate::tool_stream::reset();
    crate::kernel_fuse::reset();
    crate::device::reset();
    host::reset();
    crate::task::reset();
    CONTRACT_FUEL.set(None);
}

fn run_module_inner(module: &Module, out: &mut dyn Write) -> Result<Value> {
    // #30: host kits are thread-local and execution now happens on the
    // large-stack worker thread — (re-)register the same surfaces the CLI
    // registers (idempotent per thread).
    prepare_thread_state();
    check::check(module)?;
    check::install_wave4(module);

    let mut fns: HashMap<&str, &FnItem> = HashMap::new();
    for item in &module.items {
        if let Item::Fn(f) = item {
            fns.insert(f.name.as_str(), f);
        }
    }

    let main = fns.get("main").ok_or_else(|| Error::Runtime {
        message: "no `main` function".into(),
    })?;

    if !main.params.is_empty() {
        return Err(Error::Runtime {
            message: "`main` must take zero parameters".into(),
        });
    }

    crate::sandbox::grant_effects(&main.effects);
    eval_fn(main, &[], &fns, out)
}

pub fn run_source(source: &str, out: &mut dyn Write) -> Result<Value> {
    crate::process_cli::ensure_os_kit();
    let module = crate::parse(source)?;
    run_module(&module, out)
}

fn eval_fn(
    f: &FnItem,
    args: &[Value],
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    if f.params.len() != args.len() {
        return Err(Error::Runtime {
            message: format!(
                "`{}` expects {} arg(s), got {}",
                f.name,
                f.params.len(),
                args.len()
            ),
        });
    }

    crate::quota::enter(&f.name)?;
    let result = eval_fn_body(f, args, fns, out);
    crate::quota::leave();
    result
}

fn eval_fn_body(
    f: &FnItem,
    args: &[Value],
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    let mut env: HashMap<String, Value> = HashMap::new();
    for (p, v) in f.params.iter().zip(args.iter()) {
        env.insert(p.name.clone(), v.clone());
    }

    // F-AG-04 @pre
    if let Some(pre) = &f.contract.pre {
        match eval_expr(pre, &mut env, fns, out)?.unwrap_value()? {
            Value::Bool(true) => {}
            Value::Bool(false) => {
                return Err(Error::Runtime {
                    message: format!("E503: `@pre` failed in `{}`", f.name),
                });
            }
            other => {
                return Err(Error::Runtime {
                    message: format!("E503: `@pre` in `{}` returned non-Bool {other}", f.name),
                });
            }
        }
    }

    let prev_fuel = CONTRACT_FUEL.get();
    if let Some(fuel) = f.contract.fuel {
        CONTRACT_FUEL.set(Some(fuel));
    }

    let body_res = eval_block(&f.body, &mut env, fns, out);
    let ret_val = match body_res {
        Ok(flow) => flow.value()?,
        Err(e) => {
            CONTRACT_FUEL.set(prev_fuel);
            return Err(e);
        }
    };
    CONTRACT_FUEL.set(prev_fuel);

    // F-AG-04 @post — `ret` bound to return value
    if let Some(post) = &f.contract.post {
        env.insert("ret".into(), ret_val.clone());
        match eval_expr(post, &mut env, fns, out)?.unwrap_value()? {
            Value::Bool(true) => {}
            Value::Bool(false) => {
                return Err(Error::Runtime {
                    message: format!("E503: `@post` failed in `{}`", f.name),
                });
            }
            other => {
                return Err(Error::Runtime {
                    message: format!("E503: `@post` in `{}` returned non-Bool {other}", f.name),
                });
            }
        }
    }

    Ok(ret_val)
}

fn eval_block(
    body: &[Stmt],
    env: &mut HashMap<String, Value>,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Flow> {
    let mut last = Flow::Value(Value::Unit);
    for stmt in body {
        burn_fuel("statement")?;
        match eval_stmt(stmt, env, fns, out)? {
            Flow::Return(v) => return Ok(Flow::Return(v)),
            Flow::Value(v) => last = Flow::Value(v),
        }
    }
    Ok(last)
}

fn eval_stmt(
    stmt: &Stmt,
    env: &mut HashMap<String, Value>,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Flow> {
    match stmt {
        Stmt::Let { name, value } => {
            let v = eval_expr(value, env, fns, out)?;
            let v = match v {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            env.insert(name.clone(), v);
            Ok(Flow::Value(Value::Unit))
        }
        Stmt::Assign { name, value } => {
            if !env.contains_key(name) {
                return Err(Error::Runtime {
                    message: format!("assign to undefined `{name}`"),
                });
            }
            let v = eval_expr(value, env, fns, out)?;
            let v = match v {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            env.insert(name.clone(), v);
            Ok(Flow::Value(Value::Unit))
        }
        Stmt::If {
            cond,
            then_body,
            else_body,
        } => {
            let c = eval_expr(cond, env, fns, out)?.unwrap_value()?;
            match c {
                Value::Bool(true) => eval_block(then_body, env, fns, out),
                Value::Bool(false) => eval_block(else_body, env, fns, out),
                _ => Err(Error::Runtime {
                    message: "if condition not Bool".into(),
                }),
            }
        }
        Stmt::While { cond, body } => {
            loop {
                let c = eval_expr(cond, env, fns, out)?.unwrap_value()?;
                match c {
                    Value::Bool(true) => {
                        if let Flow::Return(v) = eval_block(body, env, fns, out)? {
                            return Ok(Flow::Return(v));
                        }
                    }
                    Value::Bool(false) => break,
                    _ => {
                        return Err(Error::Runtime {
                            message: "while condition not Bool".into(),
                        });
                    }
                }
            }
            Ok(Flow::Value(Value::Unit))
        }
        Stmt::For { name, iter, body } => {
            let it = eval_expr(iter, env, fns, out)?.unwrap_value()?;
            let Value::List(xs) = it else {
                return Err(Error::Runtime {
                    message: "for-in expects List".into(),
                });
            };
            for x in xs {
                env.insert(name.clone(), x);
                if let Flow::Return(v) = eval_block(body, env, fns, out)? {
                    return Ok(Flow::Return(v));
                }
            }
            Ok(Flow::Value(Value::Unit))
        }
        Stmt::Return { value } => {
            let v = eval_expr(value, env, fns, out)?.unwrap_value()?;
            Ok(Flow::Return(v))
        }
        Stmt::Match { scrutinee, arms } => {
            let v = eval_expr(scrutinee, env, fns, out)?.unwrap_value()?;
            for arm in arms {
                let mut binds = HashMap::new();
                if pattern_match_bind(&arm.pattern, &v, &mut binds) {
                    // Bind into parent env so assigns in the arm persist (Zap-style loops).
                    let mut saved: Vec<(String, Option<Value>)> = Vec::new();
                    for (name, val) in &binds {
                        saved.push((name.clone(), env.get(name).cloned()));
                        env.insert(name.clone(), val.clone());
                    }
                    let flow = eval_block(&arm.body, env, fns, out)?;
                    for (name, prev) in saved {
                        match prev {
                            Some(v) => {
                                env.insert(name, v);
                            }
                            None => {
                                env.remove(&name);
                            }
                        }
                    }
                    return Ok(flow);
                }
            }
            Err(Error::Runtime {
                message: "match: no arm matched".into(),
            })
        }
        Stmt::Expr { expr } => eval_expr(expr, env, fns, out),
    }
}

fn pattern_match_bind(p: &Pattern, v: &Value, binds: &mut HashMap<String, Value>) -> bool {
    match (p, v) {
        (Pattern::Wild, _) => true,
        (Pattern::Bind { name }, v) => {
            binds.insert(name.clone(), v.clone());
            true
        }
        (Pattern::Int { value }, Value::Int(n)) => value == n,
        (Pattern::Bool { value }, Value::Bool(b)) => value == b,
        (Pattern::Str { value }, Value::Str(s)) => value == s,
        (Pattern::Ctor { name, args }, Value::Record { name: rn, fields }) if name == rn => {
            if name == "None" && args.is_empty() && fields.is_empty() {
                return true;
            }
            if args.is_empty() {
                return fields.is_empty() || fields.values().all(|v| matches!(v, Value::Unit));
            }
            for (i, arg) in args.iter().enumerate() {
                let Some(payload) = fields.get(&i.to_string()) else {
                    return false;
                };
                if !pattern_match_bind(arg, payload, binds) {
                    return false;
                }
            }
            true
        }
        (Pattern::Record { name, fields: fps }, Value::Record { name: rn, fields })
            if name == rn =>
        {
            for fp in fps {
                let Some(fv) = fields.get(&fp.name) else {
                    return false;
                };
                if !pattern_match_bind(&fp.pattern, fv, binds) {
                    return false;
                }
            }
            true
        }
        _ => false,
    }
}

fn expr_qual_path(expr: &Expr) -> Option<String> {
    match expr {
        Expr::Name { name } => Some(name.clone()),
        Expr::Field { object, field } => {
            let prefix = expr_qual_path(object)?;
            Some(format!("{prefix}.{field}"))
        }
        _ => None,
    }
}

fn eval_expr(
    expr: &Expr,
    env: &HashMap<String, Value>,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Flow> {
    match expr {
        Expr::Str { value } => Ok(Flow::Value(Value::Str(value.clone()))),
        Expr::Int { value } => Ok(Flow::Value(Value::Int(*value))),
        Expr::Float { bits } => Ok(Flow::Value(Value::Float(f64::from_bits(*bits)))),
        Expr::Ascribe { expr, .. } => eval_expr(expr, env, fns, out),
        Expr::Bool { value } => Ok(Flow::Value(Value::Bool(*value))),
        Expr::Name { name } => {
            if let Some(v) = env.get(name) {
                return Ok(Flow::Value(v.clone()));
            }
            if check::is_enum_variant(name) {
                return Ok(Flow::Value(Value::Record {
                    name: name.clone(),
                    fields: HashMap::new(),
                }));
            }
            if fns.contains_key(name.as_str()) {
                return Ok(Flow::Value(Value::FnRef(name.clone())));
            }
            Err(Error::Runtime {
                message: format!("undefined name `{name}`"),
            })
        }
        Expr::List { elems } => {
            let mut xs = Vec::with_capacity(elems.len());
            for e in elems {
                match eval_expr(e, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => xs.push(v),
                }
            }
            Ok(Flow::Value(Value::List(xs)))
        }
        Expr::RecordLit { name, fields, .. } => {
            let mut map = HashMap::new();
            for f in fields {
                let v = match eval_expr(&f.value, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => v,
                };
                map.insert(f.name.clone(), v);
            }
            Ok(Flow::Value(Value::Record {
                name: name.clone(),
                fields: map,
            }))
        }
        Expr::Field { object, field } => {
            let v = match eval_expr(object, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            match v {
                Value::Record { fields, .. } => fields
                    .get(field)
                    .cloned()
                    .map(Flow::Value)
                    .ok_or_else(|| Error::Runtime {
                        message: format!("missing field `{field}`"),
                    }),
                _ => Err(Error::Runtime {
                    message: "field access on non-record".into(),
                }),
            }
        }
        Expr::Index { base, index } => {
            let b = match eval_expr(base, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            let i = match eval_expr(index, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            let Value::Int(i) = i else {
                return Err(Error::Runtime {
                    message: "index not Int".into(),
                });
            };
            let Value::List(xs) = b else {
                return Err(Error::Runtime {
                    message: "index on non-list".into(),
                });
            };
            if i < 0 || i as usize >= xs.len() {
                return Err(Error::Runtime {
                    message: format!("index {i} out of bounds (len {})", xs.len()),
                });
            }
            Ok(Flow::Value(xs[i as usize].clone()))
        }
        Expr::MemLit { hash } => Ok(Flow::Value(Value::MemRef {
            hash: hash.clone(),
        })),
        Expr::If {
            cond,
            then,
            else_,
        } => {
            let c = eval_expr(cond, env, fns, out)?.unwrap_value()?;
            match c {
                Value::Bool(true) => eval_expr(then, env, fns, out),
                Value::Bool(false) => eval_expr(else_, env, fns, out),
                _ => Err(Error::Runtime {
                    message: "ternary condition not Bool".into(),
                }),
            }
        }
        Expr::Binary { op, left, right } => {
            let l = match eval_expr(left, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            // `&&` short-circuit (#25): skip the right side when left is false.
            if matches!(op, BinOp::And) {
                if let Value::Bool(false) = l {
                    return Ok(Flow::Value(Value::Bool(false)));
                }
            }
            let r = match eval_expr(right, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            Ok(Flow::Value(eval_binary(*op, l, r)?))
        }
        Expr::Call { callee, args, .. } => {
            let mut values = Vec::with_capacity(args.len());
            for a in args {
                match eval_expr(a, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => values.push(v),
                }
            }
            if let Some(v) = env.get(callee) {
                return Ok(Flow::Value(eval_callable(v, &values, fns, out)?));
            }
            Ok(Flow::Value(eval_call(callee, &values, fns, out)?))
        }
        Expr::MethodCall {
            object,
            method,
            args,
        } => {
            if let Some(prefix) = expr_qual_path(object) {
                let callee = format!("{prefix}.{method}");
                if fns.contains_key(callee.as_str()) {
                    let mut values = Vec::with_capacity(args.len());
                    for a in args {
                        match eval_expr(a, env, fns, out)? {
                            Flow::Return(r) => return Ok(Flow::Return(r)),
                            Flow::Value(v) => values.push(v),
                        }
                    }
                    return Ok(Flow::Value(eval_call(&callee, &values, fns, out)?));
                }
                // #465 — imported module namespace: honest missing-member
                // error instead of falling through to "undefined name".
                let mod_prefix = format!("{prefix}.");
                if fns.keys().any(|k| k.starts_with(&mod_prefix)) {
                    return Err(Error::Runtime {
                        message: format!(
                            "module `{prefix}` has no member `{method}` (check spelling, or add it to the module)"
                        ),
                    });
                }
            }
            let obj = match eval_expr(object, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            let ty_name = match &obj {
                Value::Record { name, .. } => {
                    if let Some(en) = check::enum_of_variant(name) {
                        en
                    } else {
                        name.clone()
                    }
                }
                other => {
                    return Err(Error::Runtime {
                        message: format!("method call on non-record {other}"),
                    });
                }
            };
            let mut values = Vec::with_capacity(args.len() + 1);
            values.push(obj);
            for a in args {
                match eval_expr(a, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => values.push(v),
                }
            }
            let callee = format!("{ty_name}.{method}");
            Ok(Flow::Value(eval_call(&callee, &values, fns, out)?))
        }
        Expr::CallValue { callee, args } => {
            let c = match eval_expr(callee, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            let mut values = Vec::with_capacity(args.len());
            for a in args {
                match eval_expr(a, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => values.push(v),
                }
            }
            Ok(Flow::Value(eval_callable(&c, &values, fns, out)?))
        }
        Expr::Closure { params, body } => Ok(Flow::Value(Value::Closure {
            params: params.clone(),
            body: body.clone(),
            env: env.clone(),
        })),
        Expr::Try { inner } => {
            let v = match eval_expr(inner, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
            match &v {
                Value::Record { name, fields } if name == "Ok" => {
                    Ok(Flow::Value(fields.get("0").cloned().unwrap_or(Value::Unit)))
                }
                Value::Record { name, .. } if name == "Err" => Ok(Flow::Return(v)),
                other => Err(Error::Runtime {
                    message: format!("`?` on non-Result: {other}"),
                }),
            }
        }
        Expr::Spawn { callee, args, .. } => {
            let mut values = Vec::with_capacity(args.len());
            for a in args {
                match eval_expr(a, env, fns, out)? {
                    Flow::Return(r) => return Ok(Flow::Return(r)),
                    Flow::Value(v) => values.push(v),
                }
            }
            if callee == "str_format" {
                let (Some(Value::Str(fmt)), Some(Value::Str(a))) = (values.first(), values.get(1))
                else {
                    return Err(Error::Runtime {
                        message: "str_format expects (Str, Str)".into(),
                    });
                };
                return Ok(Flow::Value(Value::Str(fmt.replace("{0}", a))));
            }
            if callee == "sleep_ms" {
                let ms = match values.first() {
                    Some(Value::Int(n)) => (*n).clamp(0, 60_000) as u64,
                    _ => {
                        return Err(Error::Runtime {
                            message: "sleep_ms expects Int".into(),
                        });
                    }
                };
                return Ok(Flow::Value(Value::Task(crate::task::spawn_sleep_ms(ms))));
            }
            let callee = callee.clone();
            let fns_owned: HashMap<String, crate::ast::FnItem> = fns
                .iter()
                .map(|(k, v)| ((*k).to_string(), (*v).clone()))
                .collect();
            let id = crate::task::spawn_work(move || {
                let map: HashMap<&str, &crate::ast::FnItem> =
                    fns_owned.iter().map(|(k, v)| (k.as_str(), v)).collect();
                let mut buf = Vec::new();
                match eval_call(&callee, &values, &map, &mut buf) {
                    Ok(v) => Ok((v, buf)),
                    Err(e) => Err(e.to_string()),
                }
            });
            Ok(Flow::Value(Value::Task(id)))
        }
        Expr::Await { inner } => match eval_expr(inner, env, fns, out)? {
            Flow::Return(r) => Ok(Flow::Return(r)),
            Flow::Value(Value::Task(id)) => {
                let (v, buf) = crate::task::await_task(id)?;
                if !buf.is_empty() {
                    out.write_all(&buf).map_err(|e| Error::Runtime {
                        message: format!("io error: {e}"),
                    })?;
                }
                Ok(Flow::Value(v))
            }
            Flow::Value(other) => Err(Error::Runtime {
                message: format!("await on non-Task: {other}"),
            }),
        },
    }
}

/// #39 — VM contract bridge: evaluates a `@pre`/`@post` expression with the
/// given bindings using the interpreter evaluator, so `--vm` enforces the
/// exact same E503 semantics as tree-walk eval (parity by construction).
pub fn eval_contract_expr(
    expr: &Expr,
    bindings: &HashMap<String, Value>,
    fns_map: &HashMap<String, FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    let mut env = bindings.clone();
    let fns: HashMap<&str, &FnItem> = fns_map
        .iter()
        .map(|(k, v)| (k.as_str(), v))
        .collect();
    eval_expr(expr, &mut env, &fns, out)?.unwrap_value()
}

pub fn eval_callable(
    callee: &Value,
    values: &[Value],
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    match callee {
        Value::FnRef(name) => eval_call(name, values, fns, out),
        Value::Closure {
            params,
            body,
            env: captured,
        } => {
            if params.len() != values.len() {
                return Err(Error::Runtime {
                    message: format!(
                        "closure expects {} arg(s), got {}",
                        params.len(),
                        values.len()
                    ),
                });
            }
            let mut env = captured.clone();
            for (p, v) in params.iter().zip(values.iter()) {
                env.insert(p.clone(), v.clone());
            }
            eval_expr(body, &env, fns, out)?.value()
        }
        _ => Err(Error::Runtime {
            message: format!("call on non-function {callee}"),
        }),
    }
}

fn eval_call(
    callee: &str,
    values: &[Value],
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    let canon = crate::stdlib::canonicalize(callee);
    let callee = canon.as_str();
    if let Some(v) = crate::host_kits::try_host_call(callee, values, out)? {
        return Ok(v);
    }
    if crate::batch::is_batch_builtin(callee) {
        return crate::batch::dispatch(callee, values);
    }
    if crate::tool_stream::is_builtin(callee) {
        return crate::tool_stream::dispatch(callee, values);
    }
    if crate::tensor_dsl::is_builtin(callee) {
        return crate::tensor_dsl::dispatch(callee, values);
    }
    if crate::kernel_fuse::is_builtin(callee) {
        return crate::kernel_fuse::dispatch(callee, values);
    }
    if crate::ftp::is_builtin(callee) {
        return crate::ftp::dispatch(callee, values);
    }
    if crate::neuro_sym::is_builtin(callee) {
        return crate::neuro_sym::dispatch(callee, values);
    }
    if crate::par_nodes::is_builtin(callee) {
        return crate::par_nodes::dispatch(callee, values);
    }
    if crate::device::is_builtin(callee) {
        return crate::device::dispatch(callee, values);
    }
    if crate::vendor::is_builtin(callee) {
        return crate::vendor::dispatch(callee, values);
    }
    if matches!(
        callee,
        "print"
            | "page_title"
            | "heading"
            | "text"
            | "set_bg"
            | "set_fg"
            | "set_accent"
            | "button"
            | "on_click"
    ) {
        let msg = match values.first() {
            Some(Value::Str(s)) => s.as_str(),
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects Str"),
                });
            }
        };
        let line = match callee {
            "page_title" => format!("title: {msg}"),
            "heading" => format!("# {msg}"),
            "set_bg" => format!("style bg: {msg}"),
            "set_fg" => format!("style fg: {msg}"),
            "set_accent" => format!("style accent: {msg}"),
            "button" => format!("button: {msg}"),
            "on_click" => format!("on_click: {msg}"),
            _ => msg.to_string(),
        };
        writeln!(out, "{line}").map_err(|e| Error::Runtime {
            message: format!("io error: {e}"),
        })?;
        return Ok(Value::Unit);
    }

    if callee == "Some" {
        let v = values.first().cloned().ok_or_else(|| Error::Runtime {
            message: "Some expects 1 arg".into(),
        })?;
        let mut fields = HashMap::new();
        fields.insert("0".into(), v);
        return Ok(Value::Record {
            name: "Some".into(),
            fields,
        });
    }
    if callee == "None" {
        return Ok(Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        });
    }
    if callee == "Ok" {
        let v = values.first().cloned().ok_or_else(|| Error::Runtime {
            message: "Ok expects 1 arg".into(),
        })?;
        let mut fields = HashMap::new();
        fields.insert("0".into(), v);
        return Ok(Value::Record {
            name: "Ok".into(),
            fields,
        });
    }
    if callee == "Err" {
        let v = values.first().cloned().ok_or_else(|| Error::Runtime {
            message: "Err expects 1 arg".into(),
        })?;
        let mut fields = HashMap::new();
        fields.insert("0".into(), v);
        return Ok(Value::Record {
            name: "Err".into(),
            fields,
        });
    }
    if callee == "assert" {
        return match values.first() {
            Some(Value::Bool(true)) => Ok(Value::Unit),
            Some(Value::Bool(false)) => Err(Error::Runtime {
                message: "assert failed".into(),
            }),
            _ => Err(Error::Runtime {
                message: "assert expects Bool".into(),
            }),
        };
    }

    if callee == "range" {
        let (Some(Value::Int(a)), Some(Value::Int(b))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "range expects (Int, Int)".into(),
            });
        };
        let mut xs = Vec::new();
        let mut i = *a;
        while i < *b {
            xs.push(Value::Int(i));
            i += 1;
        }
        return Ok(Value::List(xs));
    }
    if callee == "fork_world" {
        return Ok(Value::Int(crate::mem::fork_world()));
    }
    if callee == "commit_world" {
        crate::mem::commit_world()?;
        return Ok(Value::Unit);
    }
    if callee == "abort_world" {
        crate::mem::abort_world()?;
        return Ok(Value::Unit);
    }
    if callee == "world_depth" {
        return Ok(Value::Int(crate::mem::world_depth()));
    }
    if callee == "world_stash" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "world_stash expects Str".into(),
            });
        };
        crate::mem::world_stash(name)?;
        return Ok(Value::Unit);
    }
    if callee == "world_has_stash" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "world_has_stash expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::mem::world_has_stash(name)));
    }
    if callee == "world_drop_stash" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "world_drop_stash expects Str".into(),
            });
        };
        crate::mem::world_drop_stash(name)?;
        return Ok(Value::Unit);
    }
    if callee == "merge_world" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "merge_world expects Str".into(),
            });
        };
        crate::mem::merge_world(name)?;
        return Ok(Value::Unit);
    }
    if callee == "sandbox_active" {
        return Ok(Value::Bool(crate::sandbox::active()));
    }
    if callee == "sandbox_has" {
        let Some(Value::Str(cap)) = values.first() else {
            return Err(Error::Runtime {
                message: "sandbox_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::sandbox::has(cap)));
    }
    if callee == "sandbox_grant" {
        let Some(Value::Str(cap)) = values.first() else {
            return Err(Error::Runtime {
                message: "sandbox_grant expects Str".into(),
            });
        };
        crate::sandbox::grant(cap)?;
        return Ok(Value::Unit);
    }
    if callee == "sandbox_revoke" {
        let Some(Value::Str(cap)) = values.first() else {
            return Err(Error::Runtime {
                message: "sandbox_revoke expects Str".into(),
            });
        };
        crate::sandbox::revoke(cap)?;
        return Ok(Value::Unit);
    }
    if callee == "sandbox_enter" {
        crate::sandbox::enter();
        return Ok(Value::Unit);
    }
    if callee == "sandbox_leave" {
        crate::sandbox::leave()?;
        return Ok(Value::Unit);
    }
    if callee == "sandbox_depth" {
        return Ok(Value::Int(crate::sandbox::depth()));
    }
    if callee == "checkpoint" {
        return Ok(Value::Str(crate::checkpoint::checkpoint()));
    }
    if callee == "state_checkpoint" {
        let id = crate::checkpoint::checkpoint();
        crate::state_hist::push(id.clone())?;
        return Ok(Value::Str(id));
    }
    if callee == "state_cap" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "state_cap expects Int".into(),
            });
        };
        crate::state_hist::set_cap(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "state_len" {
        return Ok(Value::Int(crate::state_hist::len()));
    }
    if callee == "state_at" {
        let Some(Value::Int(k)) = values.first() else {
            return Err(Error::Runtime {
                message: "state_at expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::state_hist::at(*k)?));
    }
    if callee == "state_rewind" {
        let Some(Value::Int(k)) = values.first() else {
            return Err(Error::Runtime {
                message: "state_rewind expects Int".into(),
            });
        };
        crate::state_hist::rewind_at(*k)?;
        return Ok(Value::Unit);
    }
    if callee == "rep_record" {
        let (Some(Value::Str(dom)), Some(Value::Bool(ok)), Some(conf)) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "rep_record expects (Str, Bool, Float|Int)".into(),
            });
        };
        let confidence = match conf {
            Value::Float(f) => *f,
            Value::Int(i) => *i as f64,
            _ => {
                return Err(Error::Runtime {
                    message: "rep_record confidence must be Float/Int".into(),
                });
            }
        };
        crate::reputation::record(dom.clone(), *ok, confidence)?;
        return Ok(Value::Unit);
    }
    if callee == "rep_score" {
        let Some(Value::Str(dom)) = values.first() else {
            return Err(Error::Runtime {
                message: "rep_score expects Str".into(),
            });
        };
        return Ok(Value::Float(crate::reputation::score(dom)));
    }
    if callee == "rep_calibration" {
        let Some(Value::Str(dom)) = values.first() else {
            return Err(Error::Runtime {
                message: "rep_calibration expects Str".into(),
            });
        };
        return Ok(Value::Float(crate::reputation::calibration(dom)));
    }
    if callee == "rep_has" {
        let Some(Value::Str(dom)) = values.first() else {
            return Err(Error::Runtime {
                message: "rep_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::reputation::has(dom)));
    }
    if callee == "rep_len" {
        return Ok(Value::Int(crate::reputation::len()));
    }
    if callee == "degrade_set" {
        let (Some(Value::Str(p)), Some(Value::Str(f))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "degrade_set expects (Str, Str)".into(),
            });
        };
        crate::degrade::set_fallback(p.clone(), f.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "degrade_mode" {
        let Some(Value::Str(m)) = values.first() else {
            return Err(Error::Runtime {
                message: "degrade_mode expects Str".into(),
            });
        };
        crate::degrade::set_mode(m)?;
        return Ok(Value::Unit);
    }
    if callee == "degrade_mode_get" {
        return Ok(Value::Str(crate::degrade::mode()));
    }
    if callee == "degrade_route" {
        let Some(Value::Str(p)) = values.first() else {
            return Err(Error::Runtime {
                message: "degrade_route expects Str".into(),
            });
        };
        return Ok(crate::degrade::route_value(p));
    }
    if callee == "degrade_len" {
        return Ok(Value::Int(crate::degrade::len()));
    }
    if callee == "foreign" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "foreign expects 1 arg".into(),
            });
        };
        return Ok(crate::boundary::foreign(v.clone()));
    }
    if callee == "boundary_admit" {
        let (Some(Value::Str(kind)), Some(v)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "boundary_admit expects (Str, T)".into(),
            });
        };
        return crate::boundary::admit(kind, v.clone());
    }
    if callee == "is_foreign" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "is_foreign expects 1 arg".into(),
            });
        };
        return Ok(Value::Bool(crate::boundary::is_foreign(v)));
    }
    if callee == "intent_offer_lat" {
        let (Some(Value::Str(kind)), Some(conf), Some(Value::Int(fuel)), Some(Value::Int(lat))) =
            (
                values.first(),
                values.get(1),
                values.get(2),
                values.get(3),
            )
        else {
            return Err(Error::Runtime {
                message: "intent_offer_lat expects (Str, Float|Int, Int, Int)".into(),
            });
        };
        let confidence = match conf {
            Value::Float(f) => *f,
            Value::Int(i) => *i as f64,
            _ => {
                return Err(Error::Runtime {
                    message: "intent_offer_lat confidence must be Float/Int".into(),
                });
            }
        };
        crate::intent_auction::offer_lat(kind.clone(), confidence, *fuel, *lat)?;
        return Ok(Value::Unit);
    }
    if callee == "intent_route_fast" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "intent_route_fast expects Intent".into(),
            });
        };
        return crate::intent_auction::route_fast(v);
    }
    if callee == "checkpoint_has" {
        let Some(Value::Str(id)) = values.first() else {
            return Err(Error::Runtime {
                message: "checkpoint_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::checkpoint::has(id)));
    }
    if callee == "rewind" {
        let Some(Value::Str(id)) = values.first() else {
            return Err(Error::Runtime {
                message: "rewind expects Str".into(),
            });
        };
        crate::checkpoint::rewind(id)?;
        return Ok(Value::Unit);
    }
    if callee == "checkpoint_len" {
        return Ok(Value::Int(crate::checkpoint::len()));
    }
    if callee == "label" {
        let (Some(Value::Str(lab)), Some(payload)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "label expects (Str, T)".into(),
            });
        };
        return crate::label::make(lab.clone(), payload.clone());
    }
    if callee == "label_of" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "label_of expects Labeled".into(),
            });
        };
        return Ok(Value::Str(crate::label::of(v)?));
    }
    if callee == "label_unwrap" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "label_unwrap expects Labeled".into(),
            });
        };
        return crate::label::unwrap(v);
    }
    if callee == "label_ok" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "label_ok expects Labeled".into(),
            });
        };
        return Ok(Value::Bool(crate::label::ok(v)));
    }
    if callee == "label_flows" {
        let (Some(Value::Str(src)), Some(Value::Str(dst))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "label_flows expects (Str, Str)".into(),
            });
        };
        return Ok(Value::Bool(crate::label::flows(src, dst)?));
    }
    if callee == "audit_append" {
        let Some(Value::Str(ev)) = values.first() else {
            return Err(Error::Runtime {
                message: "audit_append expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::audit::append(ev.clone())?));
    }
    if callee == "audit_root" {
        return Ok(Value::Str(crate::audit::root()));
    }
    if callee == "audit_len" {
        return Ok(Value::Int(crate::audit::len()));
    }
    if callee == "audit_verify" {
        return Ok(Value::Bool(crate::audit::verify()));
    }
    if callee == "audit_reload" {
        // #467: load the durable JSONL back into the session view.
        return Ok(Value::Bool(crate::audit::reload()));
    }
    if callee == "cap_block_enter" {
        let Some(Value::Str(allowed)) = values.first() else {
            return Err(Error::Runtime {
                message: "cap_block_enter expects Str".into(),
            });
        };
        crate::sandbox::cap_block_enter(allowed)?;
        return Ok(Value::Unit);
    }
    if callee == "cap_block_leave" {
        crate::sandbox::cap_block_leave()?;
        return Ok(Value::Unit);
    }
    if callee == "introspect" {
        return Ok(crate::introspect::snapshot());
    }
    if callee == "lod_set" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "lod_set expects Int".into(),
            });
        };
        crate::lod::set(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "lod_get" {
        return Ok(Value::Int(crate::lod::get()));
    }
    if callee == "lod_pick" {
        let (Some(Value::Str(lo)), Some(Value::Str(mid)), Some(Value::Str(hi))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "lod_pick expects (Str, Str, Str)".into(),
            });
        };
        return Ok(Value::Str(crate::lod::pick(
            lo.clone(),
            mid.clone(),
            hi.clone(),
        )));
    }
    if callee == "skill_register" {
        let (Some(Value::Str(name)), Some(Value::Str(ver)), Some(Value::Str(caps))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "skill_register expects (Str, Str, Str)".into(),
            });
        };
        crate::skill::register(name.clone(), ver.clone(), caps.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "skill_has" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "skill_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::skill::has(name)));
    }
    if callee == "skill_version" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "skill_version expects Str".into(),
            });
        };
        return Ok(crate::skill::version(name));
    }
    if callee == "skill_caps" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "skill_caps expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::skill::caps(name)?));
    }
    if callee == "skill_len" {
        return Ok(Value::Int(crate::skill::len()));
    }
    if callee == "scar_record" {
        let (Some(Value::Str(path)), Some(Value::Str(reason))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "scar_record expects (Str, Str)".into(),
            });
        };
        crate::scar::record(path.clone(), reason.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "scar_has" {
        let Some(Value::Str(path)) = values.first() else {
            return Err(Error::Runtime {
                message: "scar_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::scar::has(path)));
    }
    if callee == "scar_why" {
        let Some(Value::Str(path)) = values.first() else {
            return Err(Error::Runtime {
                message: "scar_why expects Str".into(),
            });
        };
        return Ok(crate::scar::why(path));
    }
    if callee == "scar_clear" {
        let Some(Value::Str(path)) = values.first() else {
            return Err(Error::Runtime {
                message: "scar_clear expects Str".into(),
            });
        };
        crate::scar::clear(path)?;
        return Ok(Value::Unit);
    }
    if callee == "scar_len" {
        return Ok(Value::Int(crate::scar::len()));
    }
    if callee == "clock_now" {
        return Ok(Value::Int(crate::clock::now()));
    }
    if callee == "clock_tick" {
        return Ok(Value::Int(crate::clock::tick()));
    }
    if callee == "clock_merge" {
        let Some(Value::Int(remote)) = values.first() else {
            return Err(Error::Runtime {
                message: "clock_merge expects Int".into(),
            });
        };
        return Ok(Value::Int(crate::clock::merge(*remote)?));
    }
    if callee == "happens_before" {
        let (Some(Value::Int(a)), Some(Value::Int(b))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "happens_before expects (Int, Int)".into(),
            });
        };
        return Ok(Value::Bool(crate::clock::happens_before(*a, *b)));
    }
    if callee == "fuse_answers" {
        let (Some(Value::List(xs)), Some(Value::Str(mode))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "fuse_answers expects (List[Str], Str)".into(),
            });
        };
        return crate::fuse::fuse_answers(xs, mode);
    }
    if callee == "fuse_intents" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "fuse_intents expects List[Intent]".into(),
            });
        };
        return crate::fuse::fuse_intents(xs);
    }
    if callee == "mem_put" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "mem_put expects 1 arg".into(),
            });
        };
        let hash = crate::mem::put(v.clone(), crate::mem::MemAcl::Public);
        return Ok(Value::MemRef { hash });
    }
    if callee == "mem_put_acl" {
        let (Some(v), Some(Value::Str(acl))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "mem_put_acl expects (value, Str acl)".into(),
            });
        };
        let acl = crate::mem::MemAcl::parse(acl).ok_or_else(|| Error::Runtime {
            message: format!("mem_put_acl: unknown acl `{acl}` (public|private)"),
        })?;
        let hash = crate::mem::put(v.clone(), acl);
        return Ok(Value::MemRef { hash });
    }
    if callee == "mem_get" {
        let hash = match values.first() {
            Some(Value::MemRef { hash }) => hash.as_str(),
            _ => {
                return Err(Error::Runtime {
                    message: "mem_get expects MemRef".into(),
                });
            }
        };
        return crate::mem::get(hash);
    }
    if callee == "mem_hash" {
        let Some(Value::MemRef { hash }) = values.first() else {
            return Err(Error::Runtime {
                message: "mem_hash expects MemRef".into(),
            });
        };
        return Ok(Value::Str(hash.clone()));
    }
    if callee == "mem_acl" {
        let Some(Value::MemRef { hash }) = values.first() else {
            return Err(Error::Runtime {
                message: "mem_acl expects MemRef".into(),
            });
        };
        let acl = crate::mem::acl_of(hash)?;
        return Ok(Value::Str(acl.as_str().into()));
    }
    if callee == "mem_has" {
        let hash = match values.first() {
            Some(Value::MemRef { hash }) => hash.as_str(),
            Some(Value::Str(h)) => h.as_str(),
            _ => {
                return Err(Error::Runtime {
                    message: "mem_has expects MemRef or Str".into(),
                });
            }
        };
        return Ok(Value::Bool(crate::mem::has(hash)));
    }
    if callee == "mem_ref" {
        let Some(Value::Str(hash)) = values.first() else {
            return Err(Error::Runtime {
                message: "mem_ref expects Str hash".into(),
            });
        };
        return Ok(Value::MemRef {
            hash: hash.clone(),
        });
    }
    if callee == "quota_set" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "quota_set expects Int".into(),
            });
        };
        crate::quota::set(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "quota_clear" {
        crate::quota::clear();
        return Ok(Value::Unit);
    }
    if callee == "quota_left" {
        return Ok(Value::Int(crate::quota::left()));
    }
    if callee == "recursion_limit" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "recursion_limit expects Int".into(),
            });
        };
        crate::quota::recursion_limit_set(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "recursion_limit_clear" {
        crate::quota::recursion_limit_clear();
        return Ok(Value::Unit);
    }
    if callee == "recursion_depth" {
        return Ok(Value::Int(crate::quota::recursion_depth()));
    }
    if callee == "recursion_limit_get" {
        return Ok(Value::Int(crate::quota::recursion_limit_get()));
    }
    if callee == "provenance" {
        let (
            Some(Value::Str(source)),
            Some(Value::Str(agent)),
            Some(Value::Str(reason)),
            Some(Value::Str(parent)),
            Some(Value::Int(step)),
        ) = (
            values.first(),
            values.get(1),
            values.get(2),
            values.get(3),
            values.get(4),
        )
        else {
            return Err(Error::Runtime {
                message: "provenance expects (Str, Str, Str, Str, Int)".into(),
            });
        };
        return crate::provenance::create(
            source.clone(),
            agent.clone(),
            reason.clone(),
            parent.clone(),
            *step,
        );
    }
    if callee == "provenance_ok" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "provenance_ok expects Provenance".into(),
            });
        };
        return Ok(Value::Bool(crate::provenance::schema_ok(v)));
    }
    if callee == "provenance_hash" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "provenance_hash expects Provenance".into(),
            });
        };
        return Ok(Value::Str(crate::provenance::hash(v)?));
    }
    if callee == "provenance_wire" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "provenance_wire expects Provenance".into(),
            });
        };
        return Ok(Value::Str(crate::provenance::to_wire(v)?));
    }
    if callee == "provenance_parse" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "provenance_parse expects Str".into(),
            });
        };
        return crate::provenance::from_wire(s);
    }
    if callee == "provenance_extend" {
        let (
            Some(parent),
            Some(Value::Str(source)),
            Some(Value::Str(agent)),
            Some(Value::Str(reason)),
        ) = (
            values.first(),
            values.get(1),
            values.get(2),
            values.get(3),
        )
        else {
            return Err(Error::Runtime {
                message: "provenance_extend expects (Provenance, Str, Str, Str)".into(),
            });
        };
        return crate::provenance::extend(
            parent,
            source.clone(),
            agent.clone(),
            reason.clone(),
        );
    }
    if callee == "handshake_hello" {
        let (Some(Value::Str(from)), Some(Value::Str(caps))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "handshake_hello expects (Str, Str)".into(),
            });
        };
        return crate::handshake::hello(from.clone(), caps.clone());
    }
    if callee == "handshake_ack" {
        let (Some(h), Some(Value::Str(to))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "handshake_ack expects (Handshake, Str)".into(),
            });
        };
        return crate::handshake::ack(h, to.clone());
    }
    if callee == "handshake_nack" {
        let (Some(h), Some(Value::Str(reason))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "handshake_nack expects (Handshake, Str)".into(),
            });
        };
        return crate::handshake::nack(h, reason.clone());
    }
    if callee == "handshake_ok" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "handshake_ok expects Handshake".into(),
            });
        };
        return Ok(Value::Bool(crate::handshake::schema_ok(v)));
    }
    if callee == "handshake_done" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "handshake_done expects Handshake".into(),
            });
        };
        return Ok(Value::Bool(crate::handshake::done(v)));
    }
    if callee == "handshake_wire" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "handshake_wire expects Handshake".into(),
            });
        };
        return Ok(Value::Str(crate::handshake::to_wire(v)?));
    }
    if callee == "handshake_parse" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "handshake_parse expects Str".into(),
            });
        };
        return crate::handshake::from_wire(s);
    }
    if callee == "handshake_negotiate" {
        let (Some(a), Some(b)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "handshake_negotiate expects (Handshake, Handshake)".into(),
            });
        };
        return crate::handshake::negotiate(a, b);
    }
    if callee == "task_contract" {
        let (Some(Value::Str(goal)), Some(Value::Str(metric)), Some(Value::Int(budget)), Some(Value::Str(on_fail))) =
            (values.first(), values.get(1), values.get(2), values.get(3))
        else {
            return Err(Error::Runtime {
                message: "task_contract expects (Str, Str, Int, Str)".into(),
            });
        };
        return Ok(make_task_contract(
            goal.clone(),
            metric.clone(),
            *budget,
            on_fail.clone(),
        ));
    }
    if callee == "task_contract_ok" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "task_contract_ok expects TaskContract".into(),
            });
        };
        return Ok(Value::Bool(task_contract_schema_ok(v)));
    }
    if callee == "intent_from_task" {
        let (Some(c), Some(Value::Str(kind)), Some(conf), Some(Value::Str(reply)), Some(Value::Str(body))) =
            (
                values.first(),
                values.get(1),
                values.get(2),
                values.get(3),
                values.get(4),
            )
        else {
            return Err(Error::Runtime {
                message: "intent_from_task expects (TaskContract, Str, Float|Int, Str, Str)".into(),
            });
        };
        let Value::Record { name, fields } = c else {
            return Err(Error::Runtime {
                message: "intent_from_task expects TaskContract".into(),
            });
        };
        if name != "TaskContract" {
            return Err(Error::Runtime {
                message: "intent_from_task expects TaskContract".into(),
            });
        }
        let budget = match fields.get("budget") {
            Some(Value::Int(n)) => *n,
            _ => {
                return Err(Error::Runtime {
                    message: "TaskContract missing budget".into(),
                });
            }
        };
        let confidence = match conf {
            Value::Float(f) => *f,
            Value::Int(i) => *i as f64,
            _ => {
                return Err(Error::Runtime {
                    message: "intent_from_task confidence must be Float/Int".into(),
                });
            }
        };
        return Ok(make_intent(
            kind.clone(),
            confidence,
            reply.clone(),
            body.clone(),
            budget,
        ));
    }
    if callee == "run_task" || callee == "try_task" {
        let (Some(c), Some(f)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: format!("{callee} expects (TaskContract, Fn)"),
            });
        };
        return run_task_thunk(callee, c, f, fns, out);
    }
    if callee == "intent_offer" {
        let (Some(Value::Str(kind)), Some(conf), Some(Value::Int(fuel))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "intent_offer expects (Str, Float|Int, Int)".into(),
            });
        };
        let confidence = match conf {
            Value::Float(f) => *f,
            Value::Int(i) => *i as f64,
            _ => {
                return Err(Error::Runtime {
                    message: "intent_offer confidence must be Float/Int".into(),
                });
            }
        };
        crate::intent_auction::offer(kind.clone(), confidence, *fuel)?;
        return Ok(Value::Unit);
    }
    if callee == "intent_clear_offers" {
        crate::intent_auction::clear_offers();
        return Ok(Value::Unit);
    }
    if callee == "intent_offers_len" {
        return Ok(Value::Int(crate::intent_auction::offers_len()));
    }
    if callee == "intent_route" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "intent_route expects Intent".into(),
            });
        };
        return crate::intent_auction::route(v);
    }
    if callee == "intent" {
        let (Some(Value::Str(kind)), Some(conf), Some(Value::Str(reply)), Some(Value::Str(body)), Some(Value::Int(fuel))) =
            (
                values.first(),
                values.get(1),
                values.get(2),
                values.get(3),
                values.get(4),
            )
        else {
            return Err(Error::Runtime {
                message: "intent expects (Str, Float|Int, Str, Str, Int)".into(),
            });
        };
        let confidence = match conf {
            Value::Float(f) => *f,
            Value::Int(i) => *i as f64,
            _ => {
                return Err(Error::Runtime {
                    message: "intent confidence must be Float/Int".into(),
                });
            }
        };
        return Ok(make_intent(kind.clone(), confidence, reply.clone(), body.clone(), *fuel));
    }
    if callee == "intent_ok" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "intent_ok expects Intent".into(),
            });
        };
        return Ok(Value::Bool(intent_schema_ok(v)));
    }
    if callee == "intent_wire" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "intent_wire expects Intent".into(),
            });
        };
        return Ok(Value::Str(intent_to_wire(v)?));
    }
    if callee == "intent_parse" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "intent_parse expects Str".into(),
            });
        };
        return intent_from_wire(s);
    }
    if callee == "verified" || callee == "infer" || callee == "assume" || callee == "taint" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: format!("{callee} expects 1 arg"),
            });
        };
        let tag = match callee {
            "verified" => EpistemicTag::Verified,
            "infer" | "assume" => EpistemicTag::Inferred,
            "taint" => EpistemicTag::Tainted,
            _ => unreachable!(),
        };
        return Ok(Value::Epistemic {
            tag,
            value: Box::new(v.clone()),
        });
    }
    if callee == "epi_unwrap" {
        let Some(Value::Epistemic { value, .. }) = values.first() else {
            return Err(Error::Runtime {
                message: "epi_unwrap expects Verified/Inferred/Tainted value".into(),
            });
        };
        return Ok((**value).clone());
    }
    if callee == "verify_gate" {
        let Some(Value::Epistemic { value, .. }) = values.first() else {
            return Err(Error::Runtime {
                message: "verify_gate expects epistemic value".into(),
            });
        };
        return Ok(Value::Epistemic {
            tag: EpistemicTag::Verified,
            value: value.clone(),
        });
    }
    if callee == "jvp" {
        let (Some(f), Some(x), Some(v)) = (values.first(), values.get(1), values.get(2)) else {
            return Err(Error::Runtime {
                message: "jvp expects (fn, x, v)".into(),
            });
        };
        return jvp(f, x, v, fns, out);
    }
    if callee == "grad" {
        let (Some(f), Some(x)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "grad expects (fn, x)".into(),
            });
        };
        return grad(f, x, fns, out);
    }
    if callee == "tensor" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "tensor expects List".into(),
            });
        };
        let n = xs.len() as i64;
        return Ok(Value::Tensor {
            shape: vec![n],
            data: xs.clone(),
        });
    }
    if callee == "tensor_shape" {
        let Some(Value::Tensor { shape, .. }) = values.first() else {
            return Err(Error::Runtime {
                message: "tensor_shape expects Tensor".into(),
            });
        };
        return Ok(Value::List(
            shape.iter().copied().map(Value::Int).collect(),
        ));
    }
    if callee == "tensor_rank" {
        let Some(Value::Tensor { shape, .. }) = values.first() else {
            return Err(Error::Runtime {
                message: "tensor_rank expects Tensor".into(),
            });
        };
        return Ok(Value::Int(shape.len() as i64));
    }
    if callee == "tensor_numel" {
        let Some(Value::Tensor { data, .. }) = values.first() else {
            return Err(Error::Runtime {
                message: "tensor_numel expects Tensor".into(),
            });
        };
        return Ok(Value::Int(data.len() as i64));
    }
    if callee == "tensor_get" {
        let (Some(Value::Tensor { data, .. }), Some(Value::Int(i))) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tensor_get expects (Tensor, Int)".into(),
            });
        };
        if *i < 0 || *i as usize >= data.len() {
            return Err(Error::Runtime {
                message: format!("tensor_get index {i} out of bounds (len {})", data.len()),
            });
        }
        return Ok(data[*i as usize].clone());
    }
    if callee == "tensor_reshape" {
        let (Some(Value::Tensor { data, .. }), Some(Value::List(shape_vals))) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tensor_reshape expects (Tensor, List[Int])".into(),
            });
        };
        let mut shape = Vec::with_capacity(shape_vals.len());
        let mut prod: i64 = 1;
        for v in shape_vals {
            let Value::Int(d) = v else {
                return Err(Error::Runtime {
                    message: "tensor_reshape shape must be List[Int]".into(),
                });
            };
            if *d < 0 {
                return Err(Error::Runtime {
                    message: "tensor_reshape dims must be >= 0".into(),
                });
            }
            prod = prod.saturating_mul(*d);
            shape.push(*d);
        }
        if prod as usize != data.len() {
            return Err(Error::Runtime {
                message: format!(
                    "tensor_reshape numel mismatch: shape product {prod} vs data {}",
                    data.len()
                ),
            });
        }
        return Ok(Value::Tensor {
            shape,
            data: data.clone(),
        });
    }
    if callee == "tensor_add" {
        let (Some(Value::Tensor { shape: sa, data: da }), Some(Value::Tensor { shape: sb, data: db })) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tensor_add expects (Tensor, Tensor)".into(),
            });
        };
        if sa != sb {
            return Err(Error::Runtime {
                message: format!("tensor_add shape mismatch {sa:?} vs {sb:?}"),
            });
        }
        if da.len() != db.len() {
            return Err(Error::Runtime {
                message: "tensor_add data length mismatch".into(),
            });
        }
        let mut out = Vec::with_capacity(da.len());
        for (a, b) in da.iter().zip(db.iter()) {
            match (a, b) {
                (Value::Int(x), Value::Int(y)) => out.push(Value::Int(x.wrapping_add(*y))),
                (Value::Float(x), Value::Float(y)) => out.push(Value::Float(x + y)),
                (Value::Int(x), Value::Float(y)) => out.push(Value::Float(*x as f64 + y)),
                (Value::Float(x), Value::Int(y)) => out.push(Value::Float(x + *y as f64)),
                _ => {
                    return Err(Error::Runtime {
                        message: "tensor_add expects Int/Float elems".into(),
                    });
                }
            }
        }
        return Ok(Value::Tensor {
            shape: sa.clone(),
            data: out,
        });
    }
    if callee == "len" {
        return match values.first() {
            Some(Value::List(xs)) => Ok(Value::Int(xs.len() as i64)),
            Some(Value::Map(m)) => Ok(Value::Int(m.len() as i64)),
            Some(Value::Tensor { data, .. }) => Ok(Value::Int(data.len() as i64)),
            _ => Err(Error::Runtime {
                message: "len expects List, Map, or Tensor".into(),
            }),
        };
    }
    if callee == "map_new" {
        return Ok(Value::Map(HashMap::new()));
    }
    if callee == "map_set" {
        let (Some(Value::Map(m)), Some(Value::Str(k)), Some(v)) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "map_set expects (Map, Str, V)".into(),
            });
        };
        let mut next = m.clone();
        next.insert(k.clone(), v.clone());
        return Ok(Value::Map(next));
    }
    if callee == "map_get" {
        let (Some(Value::Map(m)), Some(Value::Str(k))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "map_get expects (Map, Str)".into(),
            });
        };
        return Ok(match m.get(k) {
            Some(v) => {
                let mut fields = HashMap::new();
                fields.insert("0".into(), v.clone());
                Value::Record {
                    name: "Some".into(),
                    fields,
                }
            }
            None => Value::Record {
                name: "None".into(),
                fields: HashMap::new(),
            },
        });
    }
    if callee == "map_has" {
        let (Some(Value::Map(m)), Some(Value::Str(k))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "map_has expects (Map, Str)".into(),
            });
        };
        return Ok(Value::Bool(m.contains_key(k)));
    }
    if callee == "map_keys" {
        let Some(Value::Map(m)) = values.first() else {
            return Err(Error::Runtime {
                message: "map_keys expects Map".into(),
            });
        };
        let mut keys: Vec<_> = m.keys().cloned().collect();
        keys.sort();
        return Ok(Value::List(keys.into_iter().map(Value::Str).collect()));
    }
    if callee == "abs" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "abs expects Int".into(),
            });
        };
        return Ok(Value::Int(n.saturating_abs()));
    }
    if callee == "min" {
        let (Some(Value::Int(a)), Some(Value::Int(b))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "min expects (Int, Int)".into(),
            });
        };
        return Ok(Value::Int(*a.min(b)));
    }
    if callee == "max" {
        let (Some(Value::Int(a)), Some(Value::Int(b))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "max expects (Int, Int)".into(),
            });
        };
        return Ok(Value::Int(*a.max(b)));
    }
    if callee == "clamp" {
        let (Some(Value::Int(x)), Some(Value::Int(lo)), Some(Value::Int(hi))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "clamp expects (Int, Int, Int)".into(),
            });
        };
        return Ok(Value::Int((*x).clamp(*lo, *hi)));
    }
    if callee == "list_sum" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "list_sum expects List".into(),
            });
        };
        let mut s = 0i64;
        for x in xs {
            let Value::Int(n) = x else {
                return Err(Error::Runtime {
                    message: "list_sum expects List[Int]".into(),
                });
            };
            s = s.wrapping_add(*n);
        }
        return Ok(Value::Int(s));
    }
    if callee == "list_rev" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "list_rev expects List".into(),
            });
        };
        let mut out = xs.clone();
        out.reverse();
        return Ok(Value::List(out));
    }
    if callee == "list_map" {
        let (Some(Value::List(xs)), Some(f)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "list_map expects (List, Fn)".into(),
            });
        };
        let mut mapped = Vec::with_capacity(xs.len());
        for x in xs {
            mapped.push(eval_callable(f, &[x.clone()], fns, out)?);
        }
        return Ok(Value::List(mapped));
    }
    if callee == "list_filter" {
        let (Some(Value::List(xs)), Some(f)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "list_filter expects (List, Fn)".into(),
            });
        };
        let mut kept = Vec::new();
        for x in xs {
            match eval_callable(f, &[x.clone()], fns, out)? {
                Value::Bool(true) => kept.push(x.clone()),
                Value::Bool(false) => {}
                other => {
                    return Err(Error::Runtime {
                        message: format!("list_filter predicate returned {other}"),
                    });
                }
            }
        }
        return Ok(Value::List(kept));
    }
    if callee == "json_parse" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "json_parse expects Str".into(),
            });
        };
        let v: serde_json::Value = serde_json::from_str(s).map_err(|e| Error::Runtime {
            message: format!("json_parse: {e}"),
        })?;
        return Ok(json_to_value(&v));
    }
    if callee == "json_stringify" {
        let Some(v) = values.first() else {
            return Err(Error::Runtime {
                message: "json_stringify expects 1 arg".into(),
            });
        };
        let j = value_to_json(v)?;
        let s = serde_json::to_string(&j).map_err(|e| Error::Runtime {
            message: format!("json_stringify: {e}"),
        })?;
        return Ok(Value::Str(s));
    }
    if callee == "join" {
        let Some(Value::Task(id)) = values.first() else {
            return Err(Error::Runtime {
                message: "join expects Task".into(),
            });
        };
        let (v, buf) = crate::task::await_task(*id)?;
        if !buf.is_empty() {
            out.write_all(&buf).map_err(|e| Error::Runtime {
                message: format!("io error: {e}"),
            })?;
        }
        return Ok(v);
    }
    if callee == "join_all" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "join_all expects List[Task]".into(),
            });
        };
        let mut ids = Vec::with_capacity(xs.len());
        for x in xs {
            let Value::Task(id) = x else {
                return Err(Error::Runtime {
                    message: "join_all expects List[Task]".into(),
                });
            };
            ids.push(*id);
        }
        let (vals, buf) = crate::task::join_all(&ids)?;
        if !buf.is_empty() {
            out.write_all(&buf).map_err(|e| Error::Runtime {
                message: format!("io error: {e}"),
            })?;
        }
        return Ok(Value::List(vals));
    }
    if callee == "timeout_ms" {
        let (Some(Value::Task(id)), Some(Value::Int(ms))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "timeout_ms expects (Task, Int)".into(),
            });
        };
        match crate::task::await_timeout(*id, (*ms).clamp(0, 60_000) as u64)? {
            Ok((v, buf)) => {
                if !buf.is_empty() {
                    out.write_all(&buf).map_err(|e| Error::Runtime {
                        message: format!("io error: {e}"),
                    })?;
                }
                let mut fields = HashMap::new();
                fields.insert("0".into(), v);
                return Ok(Value::Record {
                    name: "Ok".into(),
                    fields,
                });
            }
            Err(()) => {
                let mut fields = HashMap::new();
                fields.insert("0".into(), Value::Str("timeout".into()));
                return Ok(Value::Record {
                    name: "Err".into(),
                    fields,
                });
            }
        }
    }
    if callee == "chan_new" {
        return Ok(Value::Chan(crate::channel::chan_new()?));
    }
    if callee == "chan_send" {
        let (Some(Value::Chan(id)), Some(v)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "chan_send expects (Chan, T)".into(),
            });
        };
        crate::channel::chan_send(*id, v.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "chan_recv" {
        let Some(Value::Chan(id)) = values.first() else {
            return Err(Error::Runtime {
                message: "chan_recv expects Chan".into(),
            });
        };
        return Ok(crate::channel::chan_recv(*id)?);
    }
    if callee == "chan_try_recv" {
        let Some(Value::Chan(id)) = values.first() else {
            return Err(Error::Runtime {
                message: "chan_try_recv expects Chan".into(),
            });
        };
        return Ok(match crate::channel::chan_try_recv(*id)? {
            Some(v) => {
                let mut fields = HashMap::new();
                fields.insert("0".into(), v);
                Value::Record {
                    name: "Some".into(),
                    fields,
                }
            }
            None => Value::Record {
                name: "None".into(),
                fields: HashMap::new(),
            },
        });
    }
    if callee == "select_ms" {
        let (Some(Value::Int(ms)), Some(Value::Chan(id))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "select_ms expects (Int, Chan)".into(),
            });
        };
        return Ok(match crate::channel::select_ms(*id, (*ms).clamp(0, 60_000) as u64)? {
            Some(v) => {
                let mut fields = HashMap::new();
                fields.insert("0".into(), v);
                Value::Record {
                    name: "Some".into(),
                    fields,
                }
            }
            None => Value::Record {
                name: "None".into(),
                fields: HashMap::new(),
            },
        });
    }
    if callee == "select2_ms" {
        let (Some(Value::Int(ms)), Some(Value::Chan(a)), Some(Value::Chan(b))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "select2_ms expects (Int, Chan, Chan)".into(),
            });
        };
        return Ok(
            match crate::channel::select2_ms(*a, *b, (*ms).clamp(0, 60_000) as u64)? {
                Some((idx, v)) => {
                    let mut fields = HashMap::new();
                    fields.insert(
                        "0".into(),
                        Value::List(vec![Value::Int(idx as i64), v]),
                    );
                    Value::Record {
                        name: "Some".into(),
                        fields,
                    }
                }
                None => Value::Record {
                    name: "None".into(),
                    fields: HashMap::new(),
                },
            },
        );
    }
    if callee == "get" {
        let (Some(Value::List(xs)), Some(Value::Int(i))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "get expects (List, Int)".into(),
            });
        };
        if *i < 0 || *i as usize >= xs.len() {
            return Err(Error::Runtime {
                message: format!("get: index {i} out of bounds (len {})", xs.len()),
            });
        }
        return Ok(xs[*i as usize].clone());
    }
    if callee == "push" {
        let (Some(Value::List(xs)), Some(v)) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "push expects (List, T)".into(),
            });
        };
        let mut next = xs.clone();
        next.push(v.clone());
        return Ok(Value::List(next));
    }
    // #28 — persistent list middle ground (copy-on-write; `push` stays append).
    if callee == "list_set" {
        let (Some(Value::List(xs)), Some(Value::Int(i)), Some(v)) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "list_set expects (List, Int, T)".into(),
            });
        };
        if *i < 0 || *i as usize >= xs.len() {
            return Err(Error::Runtime {
                message: format!("list_set: index {i} out of bounds (len {})", xs.len()),
            });
        }
        let mut next = xs.clone();
        next[*i as usize] = v.clone();
        return Ok(Value::List(next));
    }
    if callee == "list_pop" {
        let Some(Value::List(xs)) = values.first() else {
            return Err(Error::Runtime {
                message: "list_pop expects List".into(),
            });
        };
        if xs.is_empty() {
            return Err(Error::Runtime {
                message: "list_pop: empty list".into(),
            });
        }
        let mut next = xs.clone();
        next.pop();
        return Ok(Value::List(next));
    }
    if callee == "list_slice" {
        let (Some(Value::List(xs)), Some(Value::Int(start)), Some(Value::Int(end))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "list_slice expects (List, Int, Int)".into(),
            });
        };
        let n = xs.len() as i64;
        let start = (*start).clamp(0, n) as usize;
        let end = (*end).clamp(0, n) as usize;
        if start > end {
            return Err(Error::Runtime {
                message: "list_slice: start > end".into(),
            });
        }
        return Ok(Value::List(xs[start..end].to_vec()));
    }
    if callee == "str_int" {
        return match values.first() {
            Some(Value::Int(n)) => Ok(Value::Str(n.to_string())),
            _ => Err(Error::Runtime {
                message: "str_int expects Int".into(),
            }),
        };
    }
    if callee == "str_float" {
        return match values.first() {
            Some(Value::Float(n)) => Ok(Value::Str(n.to_string())),
            Some(Value::Int(n)) => Ok(Value::Str((*n as f64).to_string())),
            _ => Err(Error::Runtime {
                message: "str_float expects Float (or Int)".into(),
            }),
        };
    }

    if callee == "qalloc" {
        return Ok(Value::Int(crate::quantum::qalloc()?));
    }
    if matches!(
        callee,
        "h" | "x" | "y" | "z" | "s" | "t" | "measure"
    ) {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects Qubit"),
                });
            }
        };
        return match callee {
            "h" => {
                crate::quantum::h(q)?;
                Ok(Value::Unit)
            }
            "x" => {
                crate::quantum::x(q)?;
                Ok(Value::Unit)
            }
            "y" => {
                crate::quantum::y(q)?;
                Ok(Value::Unit)
            }
            "z" => {
                crate::quantum::z(q)?;
                Ok(Value::Unit)
            }
            "s" => {
                crate::quantum::s(q)?;
                Ok(Value::Unit)
            }
            "t" => {
                crate::quantum::t(q)?;
                Ok(Value::Unit)
            }
            "measure" => Ok(Value::Int(crate::quantum::measure(q)?)),
            _ => unreachable!(),
        };
    }
    if callee == "rx" || callee == "ry" || callee == "rz" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects (Qubit, Float)"),
                });
            }
        };
        let theta = match values.get(1) {
            Some(Value::Float(f)) => *f,
            Some(Value::Int(n)) => *n as f64,
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects (Qubit, Float)"),
                });
            }
        };
        match callee {
            "rx" => crate::quantum::rx(q, theta)?,
            "ry" => crate::quantum::ry(q, theta)?,
            "rz" => crate::quantum::rz(q, theta)?,
            _ => unreachable!(),
        }
        return Ok(Value::Unit);
    }
    if callee == "cnot" || callee == "cx" || callee == "cz" || callee == "swap" {
        let (c, t) = match (values.first(), values.get(1)) {
            (Some(Value::Int(c)), Some(Value::Int(t))) => (*c, *t),
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects (Qubit, Qubit)"),
                });
            }
        };
        match callee {
            "cz" => crate::quantum::cz(c, t)?,
            "swap" => crate::quantum::swap(c, t)?,
            _ => crate::quantum::cnot(c, t)?,
        }
        return Ok(Value::Unit);
    }
    if callee == "toffoli" || callee == "ccx" {
        let (c1, c2, t) = match (values.first(), values.get(1), values.get(2)) {
            (Some(Value::Int(a)), Some(Value::Int(b)), Some(Value::Int(c))) => (*a, *b, *c),
            _ => {
                return Err(Error::Runtime {
                    message: format!("{callee} expects (Qubit, Qubit, Qubit)"),
                });
            }
        };
        crate::quantum::toffoli(c1, c2, t)?;
        return Ok(Value::Unit);
    }
    if callee == "measure_shots" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "measure_shots expects (Qubit, Int)".into(),
                });
            }
        };
        let shots = match values.get(1) {
            Some(Value::Int(n)) => *n,
            _ => {
                return Err(Error::Runtime {
                    message: "measure_shots expects (Qubit, Int)".into(),
                });
            }
        };
        let bits = crate::quantum::measure_shots(q, shots)?;
        return Ok(Value::List(bits.into_iter().map(Value::Int).collect()));
    }
    if callee == "quantum_gate_count" {
        return Ok(Value::Int(crate::quantum::quantum_gate_count()));
    }
    if callee == "quantum_depth" {
        return Ok(Value::Int(crate::quantum::quantum_depth()));
    }
    if callee == "quantum_fidelity" {
        return Ok(Value::Float(crate::quantum::quantum_fidelity()));
    }
    if callee == "quantum_dump" {
        return Ok(Value::Str(crate::quantum::dump_json()));
    }
    if callee == "quantum_bloch" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "quantum_bloch expects Qubit".into(),
                });
            }
        };
        return Ok(Value::Str(crate::quantum::bloch_json(q)?));
    }
    if callee == "measure_inferred" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "measure_inferred expects Qubit".into(),
                });
            }
        };
        let bit = crate::quantum::measure(q)?;
        return Ok(Value::Epistemic {
            tag: EpistemicTag::Inferred,
            value: Box::new(Value::Int(bit)),
        });
    }
    if callee == "quantum_reset" {
        crate::quantum::quantum_reset()?;
        return Ok(Value::Unit);
    }
    if callee == "quantum_barrier" {
        crate::quantum::quantum_barrier();
        return Ok(Value::Unit);
    }

    if callee == "read_file" {
        crate::sandbox::require("fs", "read_file")?;
        let path = match values.first() {
            Some(Value::Str(s)) => s,
            _ => {
                return Err(Error::Runtime {
                    message: "read_file expects Str".into(),
                });
            }
        };
        let data = std::fs::read_to_string(path).map_err(|e| Error::Runtime {
            message: format!("read_file: {e}"),
        })?;
        return Ok(Value::Str(data));
    }
    if callee == "write_file" {
        crate::sandbox::require("fs", "write_file")?;
        let (Some(Value::Str(path)), Some(Value::Str(content))) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "write_file expects (Str, Str)".into(),
            });
        };
        std::fs::write(path, content).map_err(|e| Error::Runtime {
            message: format!("write_file: {e}"),
        })?;
        return Ok(Value::Unit);
    }
    if callee == "http_get" {
        crate::sandbox::require("net", "http_get")?;
        let url = match values.first() {
            Some(Value::Str(s)) => s.as_str(),
            _ => {
                return Err(Error::Runtime {
                    message: "http_get expects Str".into(),
                });
            }
        };
        return Ok(crate::boundary::foreign(Value::Str(host::http_get(url)?)));
    }

    if callee == "str_len" {
        return match values.first() {
            Some(Value::Str(s)) => Ok(Value::Int(s.chars().count() as i64)),
            _ => Err(Error::Runtime {
                message: "str_len expects Str".into(),
            }),
        };
    }
    if callee == "str_concat" {
        let (Some(Value::Str(a)), Some(Value::Str(b))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "str_concat expects (Str, Str)".into(),
            });
        };
        return Ok(Value::Str(format!("{a}{b}")));
    }
    if callee == "str_slice" {
        let (Some(Value::Str(s)), Some(Value::Int(start)), Some(Value::Int(end))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "str_slice expects (Str, Int, Int)".into(),
            });
        };
        let chars: Vec<char> = s.chars().collect();
        let n = chars.len() as i64;
        let start = (*start).clamp(0, n) as usize;
        let end = (*end).clamp(0, n) as usize;
        if start > end {
            return Err(Error::Runtime {
                message: "str_slice: start > end".into(),
            });
        }
        return Ok(Value::Str(chars[start..end].iter().collect()));
    }
    if callee == "str_format" {
        let (Some(Value::Str(fmt)), Some(Value::Str(a))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "str_format expects (Str, Str)".into(),
            });
        };
        return Ok(Value::Str(fmt.replace("{0}", a)));
    }
    if callee == "sleep_ms" {
        let ms = match values.first() {
            Some(Value::Int(n)) => (*n).clamp(0, 60_000) as u64,
            _ => {
                return Err(Error::Runtime {
                    message: "sleep_ms expects Int".into(),
                });
            }
        };
        thread::sleep(Duration::from_millis(ms));
        return Ok(Value::Unit);
    }
    if callee == "tui_open" {
        let (Some(Value::Int(c)), Some(Value::Int(r))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "tui_open expects (Int, Int)".into(),
            });
        };
        crate::screen::open(*c, *r)?;
        return Ok(Value::Unit);
    }
    if callee == "tui_close" {
        crate::screen::close();
        return Ok(Value::Unit);
    }
    if callee == "tui_clear" {
        crate::screen::clear()?;
        return Ok(Value::Unit);
    }
    if callee == "tui_put" {
        let (Some(Value::Int(x)), Some(Value::Int(y)), Some(Value::Str(s))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "tui_put expects (Int, Int, Str)".into(),
            });
        };
        crate::screen::put(*x, *y, s)?;
        return Ok(Value::Unit);
    }
    if callee == "tui_cols" {
        return Ok(Value::Int(crate::screen::cols()?));
    }
    if callee == "tui_rows" {
        return Ok(Value::Int(crate::screen::rows()?));
    }
    if callee == "tui_present" {
        crate::screen::present(out)?;
        return Ok(Value::Unit);
    }
    if callee == "tui_push_key" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_push_key expects Str".into(),
            });
        };
        crate::screen::push_key(s.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "tui_live" {
        return Ok(Value::Int(if crate::screen::is_live() { 1 } else { 0 }));
    }
    if callee == "tui_theme" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_theme expects Str".into(),
            });
        };
        crate::tui::theme(name);
        return Ok(Value::Unit);
    }
    if callee == "tui_layout" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_layout expects Str".into(),
            });
        };
        crate::tui::layout(name);
        return Ok(Value::Unit);
    }
    if callee == "tui_masthead" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_masthead expects Str".into(),
            });
        };
        crate::tui::masthead(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_status" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_status expects Str".into(),
            });
        };
        crate::tui::status(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_title" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_title expects Str".into(),
            });
        };
        crate::tui::title(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_tabs" {
        let (Some(Value::Str(labels)), Some(Value::Int(active))) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tui_tabs expects (Str, Int)".into(),
            });
        };
        crate::tui::tabs(labels, *active);
        return Ok(Value::Unit);
    }
    if callee == "tui_pane" {
        let (Some(Value::Str(title)), Some(Value::Int(focused))) =
            (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tui_pane expects (Str, Int)".into(),
            });
        };
        crate::tui::pane(title, *focused);
        return Ok(Value::Unit);
    }
    if callee == "tui_focus" {
        let Some(Value::Int(p)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_focus expects Int".into(),
            });
        };
        crate::tui::focus(*p);
        return Ok(Value::Unit);
    }
    if callee == "tui_header_right" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_header_right expects Str".into(),
            });
        };
        crate::tui::header_right(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_spinner" {
        return Ok(Value::Str(crate::tui::spinner()));
    }
    if callee == "tui_scan" {
        return Ok(Value::Str(crate::tui::scan()));
    }
    if callee == "tui_scan_line" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_scan_line expects Str".into(),
            });
        };
        crate::tui::scan_line(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_scan_indented" {
        let (Some(Value::Int(ind)), Some(Value::Str(s))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "tui_scan_indented expects (Int, Str)".into(),
            });
        };
        crate::tui::scan_line_indent(*ind, s);
        return Ok(Value::Unit);
    }
    if callee == "tui_request_animate" {
        crate::tui::request_animate();
        return Ok(Value::Unit);
    }
    if callee == "tui_animating" {
        return Ok(Value::Int(if crate::tui::wants_animate() { 1 } else { 0 }));
    }
    if callee == "tui_studio_split" {
        let (Some(Value::Int(e)), Some(Value::Int(s)), Some(Value::Int(c))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "tui_studio_split expects (Int, Int, Int)".into(),
            });
        };
        crate::tui::studio_split(*e, *s, *c);
        return Ok(Value::Unit);
    }
    if callee == "tui_studio_top" {
        let Some(Value::Int(p)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_studio_top expects Int".into(),
            });
        };
        crate::tui::studio_top_pct(*p);
        return Ok(Value::Unit);
    }
    if callee == "tui_section" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_section expects Str".into(),
            });
        };
        crate::tui::section(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_list_row" {
        let (Some(Value::Int(sel)), Some(Value::Str(text))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tui_list_row expects (Int, Str)".into(),
            });
        };
        crate::tui::list_row(*sel, text);
        return Ok(Value::Unit);
    }
    if callee == "tui_line" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_line expects Str".into(),
            });
        };
        crate::tui::line(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_sql_line" {
        let (Some(Value::Str(s)), Some(Value::Int(sel)), Some(Value::Int(cur))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "tui_sql_line expects (Str, Int, Int)".into(),
            });
        };
        crate::tui::sql_line(s, *sel, *cur);
        return Ok(Value::Unit);
    }
    if callee == "tui_sql_edit_line" {
        let (
            Some(Value::Str(s)),
            Some(Value::Int(caret)),
            Some(Value::Int(sel_lo)),
            Some(Value::Int(sel_hi)),
        ) = (
            values.first(),
            values.get(1),
            values.get(2),
            values.get(3),
        )
        else {
            return Err(Error::Runtime {
                message: "tui_sql_edit_line expects (Str, Int, Int, Int)".into(),
            });
        };
        crate::tui::sql_edit_line(s, *caret, *sel_lo, *sel_hi);
        return Ok(Value::Unit);
    }
    if callee == "tui_aside" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_aside expects Str".into(),
            });
        };
        crate::tui::aside(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_footer_brand" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_footer_brand expects Str".into(),
            });
        };
        crate::tui::footer_brand(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_footer" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_footer expects Str".into(),
            });
        };
        crate::tui::footer(s);
        return Ok(Value::Unit);
    }
    if callee == "tui_modal" {
        let (Some(Value::Str(title)), Some(Value::Str(body))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "tui_modal expects (Str, Str)".into(),
            });
        };
        crate::tui::modal(title, body);
        return Ok(Value::Unit);
    }
    if callee == "tui_modal_clear" {
        crate::tui::modal_clear();
        return Ok(Value::Unit);
    }
    if callee == "tui_modal_open" {
        return Ok(Value::Int(if crate::tui::modal_open() { 1 } else { 0 }));
    }
    if callee == "tui_modal_results" {
        let Some(Value::Str(title)) = values.first() else {
            return Err(Error::Runtime {
                message: "tui_modal_results expects Str".into(),
            });
        };
        crate::tui::modal_results(title);
        return Ok(Value::Unit);
    }
    if callee == "tui_results_grid" {
        crate::tui::results_grid();
        return Ok(Value::Unit);
    }

    if callee == "tui_poll_key" {
        return Ok(match crate::screen::poll_key()? {
            Some(s) => {
                let mut fields = HashMap::new();
                fields.insert("0".into(), Value::Str(s));
                Value::Record {
                    name: "Some".into(),
                    fields,
                }
            }
            None => Value::Record {
                name: "None".into(),
                fields: HashMap::new(),
            },
        });
    }
    if callee == "now_ms" {
        return Ok(Value::Int(crate::screen::now_ms()));
    }
    if callee == "random_seed" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "random_seed expects Int".into(),
            });
        };
        crate::screen::random_seed(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "random_int" {
        let (Some(Value::Int(lo)), Some(Value::Int(hi))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "random_int expects (Int, Int)".into(),
            });
        };
        crate::resource::entropy_burn("random_int")?;
        return Ok(Value::Int(crate::screen::random_int(*lo, *hi)?));
    }
    if callee == "constitution_set" {
        let (Some(Value::Str(k)), Some(Value::Str(v))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "constitution_set expects (Str, Str)".into(),
            });
        };
        crate::constitution::set(k.clone(), v.clone())?;
        return Ok(Value::Unit);
    }
    if callee == "constitution_seal" {
        crate::constitution::seal();
        return Ok(Value::Unit);
    }
    if callee == "constitution_sealed" {
        return Ok(Value::Bool(crate::constitution::sealed()));
    }
    if callee == "constitution_has" {
        let Some(Value::Str(k)) = values.first() else {
            return Err(Error::Runtime {
                message: "constitution_has expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::constitution::has(k)));
    }
    if callee == "constitution_get" {
        let Some(Value::Str(k)) = values.first() else {
            return Err(Error::Runtime {
                message: "constitution_get expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::constitution::get(k)?));
    }
    if callee == "constitution_ok" {
        let (Some(Value::Str(k)), Some(Value::Str(v))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "constitution_ok expects (Str, Str)".into(),
            });
        };
        return Ok(Value::Bool(crate::constitution::ok(k, v)));
    }
    if callee == "constitution_len" {
        return Ok(Value::Int(crate::constitution::len()));
    }
    if callee == "resource_compute" {
        return Ok(Value::Int(crate::resource::compute()));
    }
    if callee == "resource_compute_clear" {
        crate::resource::compute_clear();
        return Ok(Value::Unit);
    }
    if callee == "entropy_set" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "entropy_set expects Int".into(),
            });
        };
        crate::resource::entropy_set(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "entropy_clear" {
        crate::resource::entropy_clear();
        return Ok(Value::Unit);
    }
    if callee == "entropy_left" {
        return Ok(Value::Int(crate::resource::entropy_left()));
    }
    if callee == "entropy_used" {
        return Ok(Value::Int(crate::resource::entropy_used()));
    }
    if callee == "stagnation_limit" {
        let Some(Value::Int(n)) = values.first() else {
            return Err(Error::Runtime {
                message: "stagnation_limit expects Int".into(),
            });
        };
        crate::stagnation::set_limit(*n)?;
        return Ok(Value::Unit);
    }
    if callee == "stagnation_observe" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "stagnation_observe expects Str".into(),
            });
        };
        return Ok(Value::Bool(crate::stagnation::observe(s)?));
    }
    if callee == "stagnation_streak" {
        return Ok(Value::Int(crate::stagnation::streak()));
    }
    if callee == "stagnation_clear" {
        crate::stagnation::clear();
        return Ok(Value::Unit);
    }
    if callee == "stagnation_limit_get" {
        return Ok(Value::Int(crate::stagnation::limit()));
    }
    if callee == "rea_available" {
        return Ok(Value::Bool(crate::rea::available()));
    }
    if callee == "rea_analyze" {
        let Some(Value::Str(path)) = values.first() else {
            return Err(Error::Runtime {
                message: "rea_analyze expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::rea::analyze(path)?));
    }
    if callee == "stats_available" {
        return Ok(Value::Bool(crate::stats_ml::stats_available()));
    }
    if callee == "ml_available" {
        return Ok(Value::Bool(crate::stats_ml::ml_available()));
    }

    if let Some(f) = fns.get(callee) {
        return eval_fn(f, values, fns, out);
    }
    if check::is_enum_variant(callee) {
        let mut fields = HashMap::new();
        for (i, v) in values.iter().enumerate() {
            fields.insert(i.to_string(), v.clone());
        }
        return Ok(Value::Record {
            name: callee.to_string(),
            fields,
        });
    }
    Err(Error::Runtime {
        message: format!("undefined function `{callee}`"),
    })
}

/// F-AG-07 inter-agent Intent wire schema version.
pub const INTENT_SCHEMA_VERSION: u32 = 1;

fn make_task_contract(goal: String, metric: String, budget: i64, on_fail: String) -> Value {
    let mut fields = HashMap::new();
    fields.insert("goal".into(), Value::Str(goal));
    fields.insert("metric".into(), Value::Str(metric));
    fields.insert("budget".into(), Value::Int(budget));
    fields.insert("on_fail".into(), Value::Str(on_fail));
    Value::Record {
        name: "TaskContract".into(),
        fields,
    }
}

fn task_contract_schema_ok(v: &Value) -> bool {
    let Value::Record { name, fields } = v else {
        return false;
    };
    if name != "TaskContract" {
        return false;
    }
    let Some(Value::Str(goal)) = fields.get("goal") else {
        return false;
    };
    if goal.is_empty() {
        return false;
    }
    let Some(Value::Str(metric)) = fields.get("metric") else {
        return false;
    };
    if metric.is_empty() {
        return false;
    }
    let Some(Value::Int(budget)) = fields.get("budget") else {
        return false;
    };
    if *budget < 0 {
        return false;
    }
    let Some(Value::Str(on_fail)) = fields.get("on_fail") else {
        return false;
    };
    matches!(on_fail.as_str(), "abort" | "none" | "retry")
}

fn run_task_thunk(
    mode: &str,
    contract: &Value,
    thunk: &Value,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    if !task_contract_schema_ok(contract) {
        return Err(Error::Runtime {
            message: format!("{mode}: TaskContract fails schema (goal/metric/budget/on_fail)"),
        });
    }
    let Value::Record { fields, .. } = contract else {
        unreachable!();
    };
    let budget = match fields.get("budget") {
        Some(Value::Int(n)) => *n,
        _ => unreachable!(),
    };
    let on_fail = match fields.get("on_fail") {
        Some(Value::Str(s)) => s.as_str(),
        _ => unreachable!(),
    };
    if mode == "run_task" && on_fail != "abort" {
        return Err(Error::Runtime {
            message: "run_task requires on_fail=\"abort\" (use try_task for none/retry)".into(),
        });
    }
    let prev = CONTRACT_FUEL.get();
    CONTRACT_FUEL.set(Some(budget));
    let res = eval_callable(thunk, &[], fns, out);
    CONTRACT_FUEL.set(prev);
    match res {
        Ok(v) => {
            if mode == "try_task" {
                let mut fields = HashMap::new();
                fields.insert("0".into(), v);
                Ok(Value::Record {
                    name: "Some".into(),
                    fields,
                })
            } else {
                Ok(v)
            }
        }
        Err(e) => {
            if mode == "run_task" || on_fail == "abort" {
                Err(e)
            } else {
                // none | retry → soft fail as None (retry is agent-level; runtime yields None)
                Ok(Value::Record {
                    name: "None".into(),
                    fields: HashMap::new(),
                })
            }
        }
    }
}

fn make_intent(kind: String, confidence: f64, reply: String, body: String, fuel: i64) -> Value {
    let mut fields = HashMap::new();
    fields.insert("kind".into(), Value::Str(kind));
    fields.insert("confidence".into(), Value::Float(confidence));
    fields.insert("reply".into(), Value::Str(reply));
    fields.insert("body".into(), Value::Str(body));
    fields.insert("fuel".into(), Value::Int(fuel));
    Value::Record {
        name: "Intent".into(),
        fields,
    }
}

fn intent_schema_ok(v: &Value) -> bool {
    let Value::Record { name, fields } = v else {
        return false;
    };
    if name != "Intent" {
        return false;
    }
    let Some(Value::Str(kind)) = fields.get("kind") else {
        return false;
    };
    if kind.is_empty() {
        return false;
    }
    let Some(Value::Str(reply)) = fields.get("reply") else {
        return false;
    };
    if reply.is_empty() {
        return false;
    }
    if !fields.contains_key("body") {
        return false;
    }
    let conf = match fields.get("confidence") {
        Some(Value::Float(f)) => *f,
        Some(Value::Int(i)) => *i as f64,
        _ => return false,
    };
    if !(0.0..=1.0).contains(&conf) {
        return false;
    }
    matches!(fields.get("fuel"), Some(Value::Int(_)))
}

fn intent_to_wire(v: &Value) -> Result<String> {
    let Value::Record { name, fields } = v else {
        return Err(Error::Runtime {
            message: "intent_wire expects Intent".into(),
        });
    };
    if name != "Intent" {
        return Err(Error::Runtime {
            message: "intent_wire expects Intent".into(),
        });
    }
    if !intent_schema_ok(v) {
        return Err(Error::Runtime {
            message: "intent_wire: Intent fails schema (kind/reply/confidence/fuel)".into(),
        });
    }
    let kind = match fields.get("kind") {
        Some(Value::Str(s)) => s.clone(),
        _ => unreachable!(),
    };
    let confidence = match fields.get("confidence") {
        Some(Value::Float(f)) => *f,
        Some(Value::Int(i)) => *i as f64,
        _ => unreachable!(),
    };
    let reply = match fields.get("reply") {
        Some(Value::Str(s)) => s.clone(),
        _ => unreachable!(),
    };
    let body = match fields.get("body") {
        Some(Value::Str(s)) => s.clone(),
        Some(other) => other.to_string(),
        None => String::new(),
    };
    let fuel = match fields.get("fuel") {
        Some(Value::Int(n)) => *n,
        _ => 0,
    };
    // Compact wire keys (li/k/c/r/b/f). Long keys still accepted by intent_parse.
    let obj = serde_json::json!({
        "li": INTENT_SCHEMA_VERSION,
        "k": kind,
        "c": confidence,
        "r": reply,
        "b": body,
        "f": fuel,
    });
    Ok(obj.to_string())
}

fn intent_json_str<'a>(obj: &'a serde_json::Map<String, serde_json::Value>, long: &str, short: &str) -> Option<&'a str> {
    obj.get(long)
        .and_then(|x| x.as_str())
        .or_else(|| obj.get(short).and_then(|x| x.as_str()))
}

fn intent_json_f64(obj: &serde_json::Map<String, serde_json::Value>, long: &str, short: &str) -> Option<f64> {
    obj.get(long)
        .and_then(|x| x.as_f64())
        .or_else(|| obj.get(short).and_then(|x| x.as_f64()))
}

fn intent_json_i64(obj: &serde_json::Map<String, serde_json::Value>, long: &str, short: &str) -> Option<i64> {
    obj.get(long)
        .and_then(|x| x.as_i64())
        .or_else(|| obj.get(short).and_then(|x| x.as_i64()))
}

fn intent_from_wire(s: &str) -> Result<Value> {
    let v: serde_json::Value = serde_json::from_str(s).map_err(|e| Error::Runtime {
        message: format!("intent_parse: invalid JSON: {e}"),
    })?;
    let obj = v.as_object().ok_or_else(|| Error::Runtime {
        message: "intent_parse: expected JSON object".into(),
    })?;
    let ver = obj
        .get("lyn_intent")
        .or_else(|| obj.get("li"))
        .and_then(|x| x.as_u64())
        .ok_or_else(|| Error::Runtime {
            message: "intent_parse: missing lyn_intent/li version".into(),
        })?;
    if ver != INTENT_SCHEMA_VERSION as u64 {
        return Err(Error::Runtime {
            message: format!(
                "intent_parse: unsupported lyn_intent={ver} (want {INTENT_SCHEMA_VERSION})"
            ),
        });
    }
    let kind = intent_json_str(obj, "kind", "k")
        .ok_or_else(|| Error::Runtime {
            message: "intent_parse: kind/k must be Str".into(),
        })?
        .to_string();
    let confidence = intent_json_f64(obj, "confidence", "c").ok_or_else(|| Error::Runtime {
        message: "intent_parse: confidence/c must be number".into(),
    })?;
    let reply = intent_json_str(obj, "reply", "r")
        .ok_or_else(|| Error::Runtime {
            message: "intent_parse: reply/r must be Str".into(),
        })?
        .to_string();
    let body = intent_json_str(obj, "body", "b").unwrap_or("").to_string();
    let fuel = intent_json_i64(obj, "fuel", "f").unwrap_or(0);
    let intent = make_intent(kind, confidence, reply, body, fuel);
    if !intent_schema_ok(&intent) {
        return Err(Error::Runtime {
            message: "intent_parse: schema check failed".into(),
        });
    }
    Ok(intent)
}

fn as_dual_parts(v: &Value) -> Option<(f64, f64)> {
    match v {
        Value::Dual { primal, tangent } => Some((*primal, *tangent)),
        Value::Float(p) => Some((*p, 0.0)),
        Value::Int(p) => Some((*p as f64, 0.0)),
        _ => None,
    }
}

fn dual_arith(op: BinOp, lp: f64, lt: f64, rp: f64, rt: f64) -> Result<(f64, f64)> {
    match op {
        BinOp::Add => Ok((lp + rp, lt + rt)),
        BinOp::Sub => Ok((lp - rp, lt - rt)),
        BinOp::Mul => Ok((lp * rp, lt * rp + lp * rt)),
        BinOp::Div => {
            if rp == 0.0 {
                return Err(Error::Runtime {
                    message: "division by zero".into(),
                });
            }
            Ok((lp / rp, (lt * rp - lp * rt) / (rp * rp)))
        }
        _ => unreachable!(),
    }
}

/// F-ML-03 — forward-mode JVP for scalar `Float→Float` callables; returns `[y, dy]`.
pub fn jvp(
    callee: &Value,
    x: &Value,
    v: &Value,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    let (xp, _) = as_dual_parts(x).ok_or_else(|| Error::Runtime {
        message: "jvp: x must be Float/Int".into(),
    })?;
    let (vp, _) = as_dual_parts(v).ok_or_else(|| Error::Runtime {
        message: "jvp: v must be Float/Int".into(),
    })?;
    let y = eval_callable(
        callee,
        &[Value::Dual {
            primal: xp,
            tangent: vp,
        }],
        fns,
        out,
    )?;
    let (yp, yt) = as_dual_parts(&y).ok_or_else(|| Error::Runtime {
        message: format!("jvp: function must return numeric, got {y}"),
    })?;
    Ok(Value::List(vec![Value::Float(yp), Value::Float(yt)]))
}

/// F-ML-03 — scalar gradient `∂f/∂x` via JVP with seed 1 (rev API; dual under the hood).
pub fn grad(
    callee: &Value,
    x: &Value,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Value> {
    let pair = jvp(callee, x, &Value::Float(1.0), fns, out)?;
    let Value::List(xs) = pair else {
        return Err(Error::Runtime {
            message: "grad: internal jvp shape".into(),
        });
    };
    xs.get(1).cloned().ok_or_else(|| Error::Runtime {
        message: "grad: missing tangent".into(),
    })
}

fn eval_binary(op: BinOp, left: Value, right: Value) -> Result<Value> {
    match op {
        BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div => {
            let dual_l = matches!(left, Value::Dual { .. });
            let dual_r = matches!(right, Value::Dual { .. });
            if dual_l || dual_r {
                let (lp, lt) = as_dual_parts(&left).ok_or_else(|| Error::Runtime {
                    message: "dual arithmetic on non-numeric".into(),
                })?;
                let (rp, rt) = as_dual_parts(&right).ok_or_else(|| Error::Runtime {
                    message: "dual arithmetic on non-numeric".into(),
                })?;
                let (p, t) = dual_arith(op, lp, lt, rp, rt)?;
                return Ok(Value::Dual {
                    primal: p,
                    tangent: t,
                });
            }
            match (&left, &right) {
                (Value::Int(a), Value::Int(b)) => {
                    // #31: checked i64 arithmetic — overflow is a clean E513,
                    // never a silent two's-complement wrap (see `wrapping_*`).
                    let n = match op {
                        BinOp::Add => a.checked_add(*b).ok_or_else(|| Error::Runtime {
                            message: "E513: integer overflow in `add`".into(),
                        })?,
                        BinOp::Sub => a.checked_sub(*b).ok_or_else(|| Error::Runtime {
                            message: "E513: integer overflow in `sub`".into(),
                        })?,
                        BinOp::Mul => a.checked_mul(*b).ok_or_else(|| Error::Runtime {
                            message: "E513: integer overflow in `mul`".into(),
                        })?,
                        BinOp::Div => {
                            if *b == 0 {
                                return Err(Error::Runtime {
                                    message: "division by zero".into(),
                                });
                            }
                            if *a == i64::MIN && *b == -1 {
                                return Err(Error::Runtime {
                                    message: "E513: integer overflow in `div`".into(),
                                });
                            }
                            a / b
                        }
                        _ => unreachable!(),
                    };
                    Ok(Value::Int(n))
                }
                (Value::Float(_), Value::Float(_))
                | (Value::Float(_), Value::Int(_))
                | (Value::Int(_), Value::Float(_)) => {
                    let (a, b) = match (&left, &right) {
                        (Value::Float(a), Value::Float(b)) => (*a, *b),
                        (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
                        (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
                        _ => unreachable!(),
                    };
                    let n = match op {
                        BinOp::Add => a + b,
                        BinOp::Sub => a - b,
                        BinOp::Mul => a * b,
                        BinOp::Div => {
                            if b == 0.0 {
                                return Err(Error::Runtime {
                                    message: "division by zero".into(),
                                });
                            }
                            a / b
                        }
                        _ => unreachable!(),
                    };
                    Ok(Value::Float(n))
                }
                _ => Err(Error::Runtime {
                    message: "arithmetic on non-numeric".into(),
                }),
            }
        }
        BinOp::Rem => match (&left, &right) {
            (Value::Int(a), Value::Int(b)) => {
                if *b == 0 {
                    return Err(Error::Runtime {
                        message: "modulo by zero".into(),
                    });
                }
                if *a == i64::MIN && *b == -1 {
                    return Err(Error::Runtime {
                        message: "E513: integer overflow in `rem`".into(),
                    });
                }
                Ok(Value::Int(a % b))
            }
            (Value::Float(_), Value::Float(_))
            | (Value::Float(_), Value::Int(_))
            | (Value::Int(_), Value::Float(_)) => {
                let (a, b) = match (&left, &right) {
                    (Value::Float(a), Value::Float(b)) => (*a, *b),
                    (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
                    (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
                    _ => unreachable!(),
                };
                if b == 0.0 {
                    return Err(Error::Runtime {
                        message: "modulo by zero".into(),
                    });
                }
                Ok(Value::Float(a % b))
            }
            _ => Err(Error::Runtime {
                message: "%% expects Int/Float".into(),
            }),
        },
        BinOp::And => match (&left, &right) {
            (Value::Bool(a), Value::Bool(b)) => Ok(Value::Bool(*a && *b)),
            _ => Err(Error::Runtime {
                message: "&& expects Bool".into(),
            }),
        },
        BinOp::Eq => {
            if let (Some((lp, _)), Some((rp, _))) = (as_dual_parts(&left), as_dual_parts(&right)) {
                if matches!(left, Value::Dual { .. }) || matches!(right, Value::Dual { .. }) {
                    return Ok(Value::Bool(lp == rp));
                }
            }
            Ok(Value::Bool(left == right))
        }
        BinOp::Ne => {
            if let (Some((lp, _)), Some((rp, _))) = (as_dual_parts(&left), as_dual_parts(&right)) {
                if matches!(left, Value::Dual { .. }) || matches!(right, Value::Dual { .. }) {
                    return Ok(Value::Bool(lp != rp));
                }
            }
            Ok(Value::Bool(left != right))
        }
        BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
            let (a, b) = match (&left, &right) {
                (Value::Int(a), Value::Int(b)) => (*a as f64, *b as f64),
                (Value::Float(a), Value::Float(b)) => (*a, *b),
                (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
                (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
                _ => {
                    if let (Some((lp, _)), Some((rp, _))) =
                        (as_dual_parts(&left), as_dual_parts(&right))
                    {
                        (lp, rp)
                    } else {
                        return Err(Error::Runtime {
                            message: "ordered compare on non-numeric".into(),
                        });
                    }
                }
            };
            Ok(Value::Bool(match op {
                BinOp::Lt => a < b,
                BinOp::Le => a <= b,
                BinOp::Gt => a > b,
                BinOp::Ge => a >= b,
                _ => unreachable!(),
            }))
        }
    }
}

pub fn json_to_value_pub(v: &serde_json::Value) -> Value {
    json_to_value(v)
}

pub fn value_to_json_pub(v: &Value) -> Result<serde_json::Value> {
    value_to_json(v)
}

fn json_to_value(v: &serde_json::Value) -> Value {
    match v {
        serde_json::Value::Null => Value::Unit,
        serde_json::Value::Bool(b) => Value::Bool(*b),
        serde_json::Value::Number(n) => {
            // #447: never silent-zero — ints that fit i64 stay exact,
            // floats and out-of-range integers become Float (f64 precision
            // loss is acceptable; corruption to 0 is not).
            if let Some(i) = n.as_i64() {
                Value::Int(i)
            } else {
                Value::Float(n.as_f64().unwrap_or(f64::NAN))
            }
        }
        serde_json::Value::String(s) => Value::Str(s.clone()),
        serde_json::Value::Array(xs) => {
            Value::List(xs.iter().map(json_to_value).collect())
        }
        serde_json::Value::Object(m) => {
            let mut map = HashMap::new();
            for (k, v) in m {
                map.insert(k.clone(), json_to_value(v));
            }
            Value::Map(map)
        }
    }
}

fn value_to_json(v: &Value) -> Result<serde_json::Value> {
    Ok(match v {
        Value::Unit => serde_json::Value::Null,
        Value::Bool(b) => serde_json::Value::Bool(*b),
        Value::Int(n) => serde_json::Value::Number((*n).into()),
        Value::Float(f) => {
            // #447: floats encode back to JSON; NaN/inf have no JSON form.
            serde_json::Number::from_f64(*f)
                .map(serde_json::Value::Number)
                .ok_or_else(|| Error::Runtime {
                    message: format!("json_stringify cannot encode float {f} (NaN/inf)"),
                })?
        }
        Value::Str(s) => serde_json::Value::String(s.clone()),
        Value::List(xs) => {
            let mut arr = Vec::new();
            for x in xs {
                arr.push(value_to_json(x)?);
            }
            serde_json::Value::Array(arr)
        }
        Value::Map(m) => {
            let mut obj = serde_json::Map::new();
            for (k, v) in m {
                obj.insert(k.clone(), value_to_json(v)?);
            }
            serde_json::Value::Object(obj)
        }
        other => {
            return Err(Error::Runtime {
                message: format!("json_stringify cannot encode {other}"),
            });
        }
    })
}

/// Convenience: run to a String (for tests).
pub fn run_to_string(source: &str) -> Result<(Value, String)> {
    let mut buf = Vec::new();
    let v = run_source(source, &mut buf)?;
    let s = String::from_utf8(buf).map_err(|e| Error::Runtime {
        message: format!("utf8: {e}"),
    })?;
    Ok((v, s))
}
