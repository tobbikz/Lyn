//! Tree-walk interpreter (prototipo). Validar semántica antes de codegen nativo.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{BinOp, Expr, FnItem, Item, Module, Pattern, Stmt};
use std::thread;
use std::time::Duration;
use crate::check;
use crate::error::{Error, Result};
use crate::host;

#[derive(Debug, Clone, PartialEq)]
pub enum Value {
    Unit,
    Str(String),
    Int(i64),
    Float(f64),
    Bool(bool),
    List(Vec<Value>),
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
pub fn run_module(module: &Module, out: &mut dyn Write) -> Result<Value> {
    check::check(module)?;
    host::reset();
    crate::task::reset();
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

    eval_fn(main, &[], &fns, out)
}

pub fn run_source(source: &str, out: &mut dyn Write) -> Result<Value> {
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

    let mut env: HashMap<String, Value> = HashMap::new();
    for (p, v) in f.params.iter().zip(args.iter()) {
        env.insert(p.name.clone(), v.clone());
    }

    eval_block(&f.body, &mut env, fns, out)?.value()
}

fn eval_block(
    body: &[Stmt],
    env: &mut HashMap<String, Value>,
    fns: &HashMap<&str, &FnItem>,
    out: &mut dyn Write,
) -> Result<Flow> {
    let mut last = Flow::Value(Value::Unit);
    for stmt in body {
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
        Expr::Binary { op, left, right } => {
            let l = match eval_expr(left, env, fns, out)? {
                Flow::Return(r) => return Ok(Flow::Return(r)),
                Flow::Value(v) => v,
            };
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
    if callee == "len" {
        return match values.first() {
            Some(Value::List(xs)) => Ok(Value::Int(xs.len() as i64)),
            Some(Value::Map(m)) => Ok(Value::Int(m.len() as i64)),
            _ => Err(Error::Runtime {
                message: "len expects List or Map".into(),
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
        return Ok(Value::Chan(crate::channel::chan_new()));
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
    if callee == "h" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "h expects Qubit".into(),
                });
            }
        };
        crate::quantum::h(q)?;
        return Ok(Value::Unit);
    }
    if callee == "x" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "x expects Qubit".into(),
                });
            }
        };
        crate::quantum::x(q)?;
        return Ok(Value::Unit);
    }
    if callee == "measure" {
        let q = match values.first() {
            Some(Value::Int(q)) => *q,
            _ => {
                return Err(Error::Runtime {
                    message: "measure expects Qubit".into(),
                });
            }
        };
        return Ok(Value::Int(crate::quantum::measure(q)?));
    }

    if callee == "read_file" {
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
        let url = match values.first() {
            Some(Value::Str(s)) => s.as_str(),
            _ => {
                return Err(Error::Runtime {
                    message: "http_get expects Str".into(),
                });
            }
        };
        return Ok(Value::Str(host::http_get(url)?));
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
        return Ok(Value::Int(crate::screen::random_int(*lo, *hi)?));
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

fn eval_binary(op: BinOp, left: Value, right: Value) -> Result<Value> {
    match op {
        BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div => match (&left, &right) {
            (Value::Int(a), Value::Int(b)) => {
                let n = match op {
                    BinOp::Add => a + b,
                    BinOp::Sub => a - b,
                    BinOp::Mul => a * b,
                    BinOp::Div => {
                        if *b == 0 {
                            return Err(Error::Runtime {
                                message: "division by zero".into(),
                            });
                        }
                        if *a == i64::MIN && *b == -1 {
                            return Err(Error::Runtime {
                                message: "integer overflow in division".into(),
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
        },
        BinOp::Eq => Ok(Value::Bool(left == right)),
        BinOp::Ne => Ok(Value::Bool(left != right)),
        BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
            let (a, b) = match (&left, &right) {
                (Value::Int(a), Value::Int(b)) => (*a as f64, *b as f64),
                (Value::Float(a), Value::Float(b)) => (*a, *b),
                (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
                (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
                _ => {
                    return Err(Error::Runtime {
                        message: "ordered compare on non-numeric".into(),
                    });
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
        serde_json::Value::Number(n) => Value::Int(n.as_i64().unwrap_or(0)),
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
