//! Semantic analysis: resolution, types, effects, generics, tasks.

use std::collections::{HashMap, HashSet};

use std::cell::RefCell;

use crate::ast::{
    BinOp, Effect, EnumItem, EpistemicTag, Expr, FnItem, Item, Module, Pattern, RecordItem, Stmt,
    Type,
};
use crate::error::{Error, Result};
use crate::stdlib::{self, Builtin};

#[derive(Default)]
struct Wave4Ctx {
    /// enum name → owned decl
    enums: HashMap<String, EnumItem>,
    /// variant → (enum name, field tys)
    variants: HashMap<String, (String, Vec<Type>)>,
}

thread_local! {
    static WAVE4: RefCell<Wave4Ctx> = RefCell::new(Wave4Ctx::default());
}

/// Type-check a module (types + effects).
pub fn check(module: &Module) -> Result<()> {
    let builtins: HashMap<&str, Builtin> = stdlib::builtins()
        .into_iter()
        .map(|b| (b.name, b))
        .collect();
    let mut fns: HashMap<&str, &FnItem> = HashMap::new();
    let mut records: HashMap<&str, &RecordItem> = HashMap::new();
    let mut w4 = Wave4Ctx::default();

    for item in &module.items {
        match item {
            Item::Import { name } => {
                return Err(Error::Check {
                    message: format!(
                        "unresolved import `{name}` (use check_path / load_path to link imports)"
                    ),
                });
            }
            Item::Record(r) => {
                if records.insert(r.name.as_str(), r).is_some() {
                    return Err(Error::Check {
                        message: format!("duplicate record `{}`", r.name),
                    });
                }
            }
            Item::Enum(e) => {
                if w4.enums.contains_key(&e.name) || records.contains_key(e.name.as_str()) {
                    return Err(Error::Check {
                        message: format!("duplicate type `{}`", e.name),
                    });
                }
                for v in &e.variants {
                    if w4.variants.contains_key(&v.name) {
                        return Err(Error::Check {
                            message: format!("duplicate variant `{}`", v.name),
                        });
                    }
                    w4.variants
                        .insert(v.name.clone(), (e.name.clone(), v.fields.clone()));
                }
                w4.enums.insert(e.name.clone(), e.clone());
            }
            Item::Fn(f) => {
                if fns.insert(f.name.as_str(), f).is_some() {
                    return Err(Error::Check {
                        message: format!("duplicate function `{}`", f.name),
                    });
                }
            }
        }
    }

    WAVE4.with(|c| *c.borrow_mut() = w4);
    let result = (|| {
        for item in &module.items {
            match item {
                Item::Fn(f) => check_fn(f, &fns, &records, &builtins)?,
                Item::Record(r) => check_record_decl(r)?,
                Item::Enum(e) => check_enum_decl(e)?,
                Item::Import { .. } => {}
            }
        }
        Ok(())
    })();
    if result.is_err() {
        reset_wave4();
    }
    result
}

/// Install enum/variant registry for runtime (after `host::reset`).
pub fn install_wave4(module: &Module) {
    let enums: Vec<EnumItem> = module
        .items
        .iter()
        .filter_map(|i| match i {
            Item::Enum(e) => Some(e.clone()),
            _ => None,
        })
        .collect();
    install_wave4_enums(&enums);
}

pub fn install_wave4_enums(enums: &[EnumItem]) {
    let mut w4 = Wave4Ctx::default();
    for e in enums {
        for v in &e.variants {
            w4.variants
                .insert(v.name.clone(), (e.name.clone(), v.fields.clone()));
        }
        w4.enums.insert(e.name.clone(), e.clone());
    }
    WAVE4.with(|c| *c.borrow_mut() = w4);
}

/// Clear enum/variant registry (called from host::reset).
pub fn reset_wave4() {
    WAVE4.with(|c| *c.borrow_mut() = Wave4Ctx::default());
}

/// Enum type name for a variant (runtime method dispatch).
pub fn enum_of_variant(variant: &str) -> Option<String> {
    WAVE4.with(|c| c.borrow().variants.get(variant).map(|(e, _)| e.clone()))
}

/// True if `name` is a known enum variant constructor.
pub fn is_enum_variant(name: &str) -> bool {
    WAVE4.with(|c| c.borrow().variants.contains_key(name))
}

fn check_enum_decl(e: &EnumItem) -> Result<()> {
    let params: HashSet<&str> = e.type_params.iter().map(|s| s.as_str()).collect();
    for v in &e.variants {
        for t in &v.fields {
            validate_type_vars(t, &params)?;
        }
    }
    Ok(())
}

fn rewrite_self_ty(ty: &Type, owner: &str) -> Type {
    match ty {
        Type::Named { name, args } if name == "Self" && args.is_empty() => Type::Named {
            name: owner.into(),
            args: vec![],
        },
        Type::List { elem } => Type::List {
            elem: Box::new(rewrite_self_ty(elem, owner)),
        },
        Type::Tensor { elem, shape } => Type::Tensor {
            elem: Box::new(rewrite_self_ty(elem, owner)),
            shape: shape.clone(),
        },
        Type::Task { elem } => Type::Task {
            elem: Box::new(rewrite_self_ty(elem, owner)),
        },
        Type::Chan { elem } => Type::Chan {
            elem: Box::new(rewrite_self_ty(elem, owner)),
        },
        Type::Epistemic { tag, elem } => Type::Epistemic {
            tag: *tag,
            elem: Box::new(rewrite_self_ty(elem, owner)),
        },
        Type::Mem { elem } => Type::Mem {
            elem: Box::new(rewrite_self_ty(elem, owner)),
        },
        Type::Map { key, val } => Type::Map {
            key: Box::new(rewrite_self_ty(key, owner)),
            val: Box::new(rewrite_self_ty(val, owner)),
        },
        Type::Fn { params, ret } => Type::Fn {
            params: params.iter().map(|p| rewrite_self_ty(p, owner)).collect(),
            ret: Box::new(rewrite_self_ty(ret, owner)),
        },
        Type::Named { name, args } => Type::Named {
            name: name.clone(),
            args: args.iter().map(|a| rewrite_self_ty(a, owner)).collect(),
        },
        other => other.clone(),
    }
}

fn method_owner(fn_name: &str) -> Option<&str> {
    fn_name.rsplit_once('.').map(|(owner, _)| owner)
}

/// `math` / `std.str` from Name/Field chains (module paths).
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

fn check_record_decl(r: &RecordItem) -> Result<()> {
    let params: HashSet<&str> = r.type_params.iter().map(|s| s.as_str()).collect();
    for f in &r.fields {
        validate_type_vars(&f.ty, &params)?;
    }
    Ok(())
}

fn validate_type_vars(ty: &Type, params: &HashSet<&str>) -> Result<()> {
    match ty {
        Type::Unit
        | Type::Str
        | Type::Int
        | Type::Float
        | Type::Fp32
        | Type::Fp16
        | Type::Bf16
        | Type::Int8
        | Type::Int4
        | Type::Bool
        | Type::Qubit => Ok(()),
        Type::List { elem }
        | Type::Tensor { elem, .. }
        | Type::Task { elem }
        | Type::Chan { elem }
        | Type::Epistemic { elem, .. }
        | Type::Mem { elem } => validate_type_vars(elem, params),
        Type::Map { key, val } => {
            validate_type_vars(key, params)?;
            validate_type_vars(val, params)
        }
        Type::Fn { params: ps, ret } => {
            for p in ps {
                validate_type_vars(p, params)?;
            }
            validate_type_vars(ret, params)
        }
        Type::Var { name } => {
            if params.contains(name.as_str()) {
                Ok(())
            } else {
                Err(Error::Check {
                    message: format!("unknown type variable `{name}`"),
                })
            }
        }
        Type::Named { args, .. } => {
            for a in args {
                validate_type_vars(a, params)?;
            }
            Ok(())
        }
    }
}

fn allowed(effects: &[Effect]) -> HashSet<Effect> {
    effects.iter().copied().collect()
}

fn check_fn(
    f: &FnItem,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
) -> Result<()> {
    let owner = method_owner(&f.name).map(|s| s.to_string());
    let params: HashSet<&str> = f.type_params.iter().map(|s| s.as_str()).collect();
    let param_tys: Vec<Type> = f
        .params
        .iter()
        .map(|p| {
            if let Some(o) = &owner {
                rewrite_self_ty(&p.ty, o)
            } else {
                p.ty.clone()
            }
        })
        .collect();
    let ret_ty = if let Some(o) = &owner {
        rewrite_self_ty(&f.ret, o)
    } else {
        f.ret.clone()
    };
    for t in &param_tys {
        validate_type_vars(t, &params)?;
    }
    validate_type_vars(&ret_ty, &params)?;

    let mut locals: HashMap<String, Type> = HashMap::new();
    for (p, ty) in f.params.iter().zip(param_tys.iter()) {
        if locals.insert(p.name.clone(), ty.clone()).is_some() {
            return Err(Error::Check {
                message: format!("duplicate parameter `{}` in `{}`", p.name, f.name),
            });
        }
    }
    let scope = allowed(&f.effects);
    let type_params: HashSet<String> = f.type_params.iter().cloned().collect();

    // F-AG-04: @pre / @post must type as Bool; @post may use `ret`.
    if let Some(pre) = &f.contract.pre {
        let ty = type_of(
            pre, &locals, fns, records, builtins, &scope, &f.name, &type_params,
        )?;
        if ty != Type::Bool {
            return Err(Error::Check {
                message: format!("`{}` @pre must be Bool, got {ty:?}", f.name),
            });
        }
    }
    if let Some(post) = &f.contract.post {
        let mut post_locals = locals.clone();
        post_locals.insert("ret".into(), ret_ty.clone());
        let ty = type_of(
            post,
            &post_locals,
            fns,
            records,
            builtins,
            &scope,
            &f.name,
            &type_params,
        )?;
        if ty != Type::Bool {
            return Err(Error::Check {
                message: format!("`{}` @post must be Bool, got {ty:?}", f.name),
            });
        }
    }
    if let Some(fuel) = f.contract.fuel {
        if fuel < 0 {
            return Err(Error::Check {
                message: format!("`{}` @fuel must be >= 0", f.name),
            });
        }
    }

    check_block(
        &f.body,
        &mut locals,
        fns,
        records,
        builtins,
        &scope,
        &f.name,
        &type_params,
    )
}

fn check_block(
    body: &[Stmt],
    locals: &mut HashMap<String, Type>,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
    scope: &HashSet<Effect>,
    fn_name: &str,
    type_params: &HashSet<String>,
) -> Result<()> {
    for stmt in body {
        check_stmt(
            stmt,
            locals,
            fns,
            records,
            builtins,
            scope,
            fn_name,
            type_params,
        )?;
    }
    Ok(())
}

fn check_stmt(
    stmt: &Stmt,
    locals: &mut HashMap<String, Type>,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
    scope: &HashSet<Effect>,
    fn_name: &str,
    type_params: &HashSet<String>,
) -> Result<()> {
    match stmt {
        Stmt::Let { name, value } => {
            let ty = type_of(
                value, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if locals.insert(name.clone(), ty).is_some() {
                return Err(Error::Check {
                    message: format!("duplicate binding `{name}`"),
                });
            }
            Ok(())
        }
        Stmt::Assign { name, value } => {
            let expected = locals.get(name).cloned().ok_or_else(|| Error::Check {
                message: format!("assign to undefined `{name}`"),
            })?;
            // #27: bare `xs=[]` infers element type from the assignment target.
            if let (Expr::List { elems }, Type::List { .. }) = (value, &expected) {
                if elems.is_empty() {
                    return Ok(());
                }
            }
            let got = type_of(
                value, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if !types_assignable(&expected, &got) {
                return Err(Error::Check {
                    message: format!("assign `{name}`: expected {expected:?}, got {got:?}"),
                });
            }
            Ok(())
        }
        Stmt::If { cond, then_body, else_body } => {
            let ty = type_of(
                cond, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if ty != Type::Bool {
                return Err(Error::Check {
                    message: format!("if condition must be Bool, got {ty:?}"),
                });
            }
            check_block(then_body, locals, fns, records, builtins, scope, fn_name, type_params)?;
            check_block(else_body, locals, fns, records, builtins, scope, fn_name, type_params)?;
            Ok(())
        }
        Stmt::While { cond, body } => {
            let ty = type_of(
                cond, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if ty != Type::Bool {
                return Err(Error::Check {
                    message: format!("while condition must be Bool, got {ty:?}"),
                });
            }
            check_block(body, locals, fns, records, builtins, scope, fn_name, type_params)?;
            Ok(())
        }
        Stmt::For { name, iter, body } => {
            let ity = type_of(
                iter, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let Type::List { elem } = ity else {
                return Err(Error::Check {
                    message: format!("for-in expects List[T], got {ity:?}"),
                });
            };
            let mut loop_locals = locals.clone();
            if loop_locals.insert(name.clone(), *elem).is_some() {
                return Err(Error::Check {
                    message: format!("duplicate binding `{name}` in for"),
                });
            }
            check_block(
                body,
                &mut loop_locals,
                fns,
                records,
                builtins,
                scope,
                fn_name,
                type_params,
            )?;
            Ok(())
        }
        Stmt::Return { value } => {
            let got = type_of(
                value, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let f = fns.get(fn_name).ok_or_else(|| Error::Check {
                message: format!("return outside known function `{fn_name}`"),
            })?;
            let expected = if let Some(o) = method_owner(fn_name) {
                rewrite_self_ty(&f.ret, o)
            } else {
                f.ret.clone()
            };
            if !types_assignable(&expected, &got) {
                return Err(Error::Check {
                    message: format!("return type {got:?} != fn ret {expected:?}"),
                });
            }
            Ok(())
        }
        Stmt::Match { scrutinee, arms } => {
            let ty = type_of(
                scrutinee, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if arms.is_empty() {
                return Err(Error::Check {
                    message: "match needs at least one arm".into(),
                });
            }
            for arm in arms {
                let pty = pattern_type(&arm.pattern)?;
                if let Some(pty) = pty {
                    if !pattern_compatible(&pty, &ty) {
                        return Err(Error::Check {
                            message: format!("match pattern type {pty:?} != scrutinee {ty:?}"),
                        });
                    }
                }
                let mut arm_locals = locals.clone();
                bind_pattern(&arm.pattern, &ty, &mut arm_locals)?;
                check_block(&arm.body, &mut arm_locals, fns, records, builtins, scope, fn_name, type_params)?;
            }
            Ok(())
        }
        Stmt::Expr { expr } => {
            let _ = type_of(
                expr, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            Ok(())
        }
    }
}

fn pattern_type(p: &Pattern) -> Result<Option<Type>> {
    Ok(match p {
        Pattern::Wild | Pattern::Bind { .. } => None,
        Pattern::Int { .. } => Some(Type::Int),
        Pattern::Bool { .. } => Some(Type::Bool),
        Pattern::Str { .. } => Some(Type::Str),
        Pattern::Ctor { name, args } => match name.as_str() {
            "None" if args.is_empty() => Some(Type::Named {
                name: "Option".into(),
                args: vec![Type::Unit], // refined by scrutinee
            }),
            "Some" if args.len() == 1 => None,
            "Ok" | "Err" if args.len() == 1 => None,
            other => WAVE4.with(|c| {
                let w = c.borrow();
                if let Some((enum_name, fields)) = w.variants.get(other) {
                    if fields.len() == args.len() {
                        Some(Type::Named {
                            name: enum_name.clone(),
                            args: vec![],
                        })
                    } else {
                        None
                    }
                } else if args.is_empty() {
                    Some(Type::Named {
                        name: name.clone(),
                        args: vec![],
                    })
                } else {
                    None
                }
            }),
        },
        Pattern::Record { name, .. } => Some(Type::Named {
            name: name.clone(),
            args: vec![],
        }),
    })
}

fn require_effects(
    callee: &str,
    needed: &[Effect],
    scope: &HashSet<Effect>,
    fn_name: &str,
) -> Result<()> {
    for e in needed {
        if !scope.contains(e) {
            return Err(Error::Check {
                message: format!(
                    "`{fn_name}` calls `{callee}` which needs effect `{}`, but `{fn_name}` does not declare it (add `/{0}` or `! {0}`)",
                    e.as_str()
                ),
            });
        }
    }
    Ok(())
}

fn shapes_eq(a: &Option<Vec<i64>>, b: &Option<Vec<i64>>) -> bool {
    a == b
}

/// Unify: dynamic (`None`) matches any static shape; two static shapes must equal.
fn shapes_compatible(a: &Option<Vec<i64>>, b: &Option<Vec<i64>>) -> bool {
    match (a, b) {
        (None, _) | (_, None) => true,
        (Some(x), Some(y)) => x == y,
    }
}

fn is_numeric_elem(ty: &Type) -> bool {
    matches!(
        ty,
        Type::Int
            | Type::Float
            | Type::Fp32
            | Type::Fp16
            | Type::Bf16
            | Type::Int8
            | Type::Int4
    )
}

/// F-ML-02: CPU literals are F64/I64; precision aliases are type-level casts.
fn precision_cast_ok(expected: &Type, got: &Type) -> bool {
    matches!(
        (expected, got),
        (
            Type::Fp32 | Type::Fp16 | Type::Bf16,
            Type::Float
        )
            | (Type::Float, Type::Fp32 | Type::Fp16 | Type::Bf16)
            | (Type::Int8 | Type::Int4, Type::Int)
            | (Type::Int, Type::Int8 | Type::Int4)
    )
}

fn elems_assignable(expected: &Type, got: &Type) -> bool {
    types_eq(expected, got) || precision_cast_ok(expected, got)
}

/// Expected←got: tensors allow dynamic↔static when elem matches; static dims must agree.
/// Epistemic: got may be cleaner than expected (Verified→Inferred/Tainted); never dirtier→Verified.
fn types_assignable(expected: &Type, got: &Type) -> bool {
    match (expected, got) {
        (
            Type::Tensor {
                elem: e,
                shape: es,
            },
            Type::Tensor {
                elem: g,
                shape: gs,
            },
        ) => elems_assignable(e, g) && shapes_compatible(es, gs),
        (
            Type::Epistemic {
                tag: et,
                elem: e,
            },
            Type::Epistemic {
                tag: gt,
                elem: g,
            },
        ) => elems_assignable(e, g) && gt.rank() <= et.rank(),
        (Type::Mem { elem: e }, Type::Mem { elem: g }) => {
            elems_assignable(e, g) || matches!(**g, Type::Unit)
        }
        _ => types_eq(expected, got) || precision_cast_ok(expected, got),
    }
}

fn types_eq(a: &Type, b: &Type) -> bool {
    match (a, b) {
        (Type::Unit, Type::Unit)
        | (Type::Str, Type::Str)
        | (Type::Int, Type::Int)
        | (Type::Float, Type::Float)
        | (Type::Fp32, Type::Fp32)
        | (Type::Fp16, Type::Fp16)
        | (Type::Bf16, Type::Bf16)
        | (Type::Int8, Type::Int8)
        | (Type::Int4, Type::Int4)
        | (Type::Bool, Type::Bool)
        | (Type::Qubit, Type::Qubit) => true,
        (Type::List { elem: x }, Type::List { elem: y })
        | (Type::Task { elem: x }, Type::Task { elem: y })
        | (Type::Chan { elem: x }, Type::Chan { elem: y })
        | (Type::Mem { elem: x }, Type::Mem { elem: y }) => types_eq(x, y),
        (
            Type::Epistemic { tag: tx, elem: x },
            Type::Epistemic { tag: ty, elem: y },
        ) => tx == ty && types_eq(x, y),
        (
            Type::Tensor {
                elem: x,
                shape: sx,
            },
            Type::Tensor {
                elem: y,
                shape: sy,
            },
        ) => types_eq(x, y) && shapes_eq(sx, sy),
        (Type::Map { key: k1, val: v1 }, Type::Map { key: k2, val: v2 }) => {
            types_eq(k1, k2) && types_eq(v1, v2)
        }
        (Type::Fn { params: p1, ret: r1 }, Type::Fn { params: p2, ret: r2 }) => {
            p1.len() == p2.len()
                && p1.iter().zip(p2).all(|(x, y)| types_eq(x, y))
                && types_eq(r1, r2)
        }
        (Type::Var { name: x }, Type::Var { name: y }) => x == y,
        (Type::Named { name: n1, args: a1 }, Type::Named { name: n2, args: a2 }) => {
            n1 == n2 && a1.len() == a2.len() && a1.iter().zip(a2).all(|(x, y)| types_eq(x, y))
        }
        _ => false,
    }
}

fn subst(ty: &Type, map: &HashMap<String, Type>) -> Type {
    match ty {
        Type::Unit
        | Type::Str
        | Type::Int
        | Type::Float
        | Type::Fp32
        | Type::Fp16
        | Type::Bf16
        | Type::Int8
        | Type::Int4
        | Type::Bool
        | Type::Qubit => ty.clone(),
        Type::List { elem } => Type::List {
            elem: Box::new(subst(elem, map)),
        },
        Type::Tensor { elem, shape } => Type::Tensor {
            elem: Box::new(subst(elem, map)),
            shape: shape.clone(),
        },
        Type::Task { elem } => Type::Task {
            elem: Box::new(subst(elem, map)),
        },
        Type::Chan { elem } => Type::Chan {
            elem: Box::new(subst(elem, map)),
        },
        Type::Epistemic { tag, elem } => Type::Epistemic {
            tag: *tag,
            elem: Box::new(subst(elem, map)),
        },
        Type::Mem { elem } => Type::Mem {
            elem: Box::new(subst(elem, map)),
        },
        Type::Map { key, val } => Type::Map {
            key: Box::new(subst(key, map)),
            val: Box::new(subst(val, map)),
        },
        Type::Fn { params, ret } => Type::Fn {
            params: params.iter().map(|p| subst(p, map)).collect(),
            ret: Box::new(subst(ret, map)),
        },
        Type::Var { name } => map.get(name).cloned().unwrap_or_else(|| ty.clone()),
        Type::Named { name, args } => Type::Named {
            name: name.clone(),
            args: args.iter().map(|a| subst(a, map)).collect(),
        },
    }
}

fn unify(pat: &Type, got: &Type, map: &mut HashMap<String, Type>) -> Result<()> {
    match (pat, got) {
        (Type::Var { name }, g) => {
            if let Some(prev) = map.get(name) {
                if !types_eq(prev, g) {
                    return Err(Error::Check {
                        message: format!(
                            "type var `{name}` constrained to both {prev:?} and {g:?}"
                        ),
                    });
                }
            } else {
                map.insert(name.clone(), g.clone());
            }
            Ok(())
        }
        (Type::Unit, Type::Unit)
        | (Type::Str, Type::Str)
        | (Type::Int, Type::Int)
        | (Type::Float, Type::Float)
        | (Type::Fp32, Type::Fp32)
        | (Type::Fp16, Type::Fp16)
        | (Type::Bf16, Type::Bf16)
        | (Type::Int8, Type::Int8)
        | (Type::Int4, Type::Int4)
        | (Type::Bool, Type::Bool)
        | (Type::Qubit, Type::Qubit) => Ok(()),
        (Type::List { elem: p }, Type::List { elem: g })
        | (Type::Task { elem: p }, Type::Task { elem: g })
        | (Type::Chan { elem: p }, Type::Chan { elem: g })
        | (Type::Mem { elem: p }, Type::Mem { elem: g }) => unify(p, g, map),
        (
            Type::Epistemic { tag: pt, elem: p },
            Type::Epistemic { tag: gt, elem: g },
        ) => {
            if pt != gt {
                return Err(Error::Check {
                    message: format!("epistemic tag mismatch {pt:?} vs {gt:?}"),
                });
            }
            unify(p, g, map)
        }
        (
            Type::Tensor {
                elem: p,
                shape: sp,
            },
            Type::Tensor {
                elem: g,
                shape: sg,
            },
        ) => {
            if !shapes_compatible(sp, sg) {
                return Err(Error::Check {
                    message: format!("tensor shape mismatch {sp:?} vs {sg:?}"),
                });
            }
            unify(p, g, map)
        }
        (Type::Named { name: n1, args: a1 }, Type::Named { name: n2, args: a2 })
            if n1 == n2 && a1.len() == a2.len() =>
        {
            for (p, g) in a1.iter().zip(a2) {
                unify(p, g, map)?;
            }
            Ok(())
        }
        _ if types_eq(pat, got) => Ok(()),
        _ => Err(Error::Check {
            message: format!("cannot unify {pat:?} with {got:?}"),
        }),
    }
}


fn pattern_compatible(pat_ty: &Type, scrut: &Type) -> bool {
    if types_eq(pat_ty, scrut) {
        return true;
    }
    match (pat_ty, scrut) {
        (Type::Named { name: a, .. }, Type::Named { name: b, .. }) if a == b => true,
        // None placeholder Option[Unit] vs Option[T]
        (Type::Named { name: a, .. }, Type::Named { name: b, .. })
            if a == "Option" && b == "Option" => true,
        _ => false,
    }
}

fn bind_pattern(p: &Pattern, scrut: &Type, locals: &mut HashMap<String, Type>) -> Result<()> {
    match p {
        Pattern::Wild | Pattern::Int { .. } | Pattern::Bool { .. } | Pattern::Str { .. } => Ok(()),
        Pattern::Bind { name } => {
            locals.insert(name.clone(), scrut.clone());
            Ok(())
        }
        Pattern::Ctor { name, args } => match (name.as_str(), args.as_slice(), scrut) {
            ("Some", [inner], Type::Named { name: n, args: ta }) if n == "Option" && ta.len() == 1 => {
                bind_pattern(inner, &ta[0], locals)
            }
            ("None", [], _) => Ok(()),
            ("Ok", [inner], Type::Named { name: n, args: ta }) if n == "Result" && !ta.is_empty() => {
                bind_pattern(inner, &ta[0], locals)
            }
            ("Err", [inner], Type::Named { name: n, args: ta }) if n == "Result" && ta.len() >= 2 => {
                bind_pattern(inner, &ta[1], locals)
            }
            (vname, args, Type::Named { .. }) => {
                let field_tys = WAVE4.with(|c| {
                    c.borrow()
                        .variants
                        .get(vname)
                        .map(|(_, fields)| fields.clone())
                });
                if let Some(fields) = field_tys {
                    if fields.len() != args.len() {
                        return Err(Error::Check {
                            message: format!(
                                "variant `{vname}` expects {} field(s), got {}",
                                fields.len(),
                                args.len()
                            ),
                        });
                    }
                    for (a, t) in args.iter().zip(fields.iter()) {
                        bind_pattern(a, t, locals)?;
                    }
                    Ok(())
                } else {
                    for a in args {
                        bind_pattern(a, &Type::Int, locals)?;
                    }
                    Ok(())
                }
            }
            _ => Ok(()),
        },
        Pattern::Record { name, fields } => {
            // Field types unknown without records map — bind as Int loosely; refined in type_of path
            let _ = name;
            for f in fields {
                bind_pattern(&f.pattern, &Type::Int, locals)?;
            }
            Ok(())
        }
    }
}

fn type_of(
    expr: &Expr,
    locals: &HashMap<String, Type>,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
    scope: &HashSet<Effect>,
    fn_name: &str,
    type_params: &HashSet<String>,
) -> Result<Type> {
    match expr {
        Expr::Str { .. } => Ok(Type::Str),
        Expr::Int { .. } => Ok(Type::Int),
        Expr::Bool { .. } => Ok(Type::Bool),
        Expr::Name { name } => {
            if let Some(t) = locals.get(name) {
                return Ok(t.clone());
            }
            // Unit enum variant as bare name: `Dot`
            let unit_variant = WAVE4.with(|c| {
                c.borrow().variants.get(name.as_str()).and_then(|(en, fields)| {
                    if fields.is_empty() {
                        Some(en.clone())
                    } else {
                        None
                    }
                })
            });
            if let Some(enum_name) = unit_variant {
                return Ok(Type::Named {
                    name: enum_name,
                    args: vec![],
                });
            }
            if let Some(f) = fns.get(name.as_str()) {
                return Ok(Type::Fn {
                    params: f.params.iter().map(|p| {
                        if let Some(o) = method_owner(name) {
                            rewrite_self_ty(&p.ty, o)
                        } else {
                            p.ty.clone()
                        }
                    }).collect(),
                    ret: Box::new(if let Some(o) = method_owner(name) {
                        rewrite_self_ty(&f.ret, o)
                    } else {
                        f.ret.clone()
                    }),
                });
            }
            Err(Error::Check {
                message: format!("undefined name `{name}`"),
            })
        }
        Expr::List { elems } => {
            if elems.is_empty() {
                return Err(Error::Check {
                    message: "empty list needs a type ascription, e.g. ([]: List[Int])".into(),
                });
            }
            let mut elem_ty = None;
            for e in elems {
                let t = type_of(e, locals, fns, records, builtins, scope, fn_name, type_params)?;
                match &elem_ty {
                    None => elem_ty = Some(t),
                    Some(prev) if !types_eq(prev, &t) => {
                        return Err(Error::Check {
                            message: format!(
                                "list elements must share a type, got {prev:?} and {t:?}"
                            ),
                        });
                    }
                    _ => {}
                }
            }
            Ok(Type::List {
                elem: Box::new(elem_ty.unwrap()),
            })
        }
        Expr::Ascribe { expr, ty } => {
            let params: HashSet<&str> = type_params.iter().map(|s| s.as_str()).collect();
            validate_type_vars(ty, &params)?;
            match (&**expr, ty) {
                (Expr::List { elems }, Type::List { elem }) if elems.is_empty() => {
                    Ok(Type::List {
                        elem: elem.clone(),
                    })
                }
                (Expr::MemLit { .. }, Type::Mem { elem }) => Ok(Type::Mem {
                    elem: elem.clone(),
                }),
                _ => {
                    let got =
                        type_of(expr, locals, fns, records, builtins, scope, fn_name, type_params)?;
                    if !types_assignable(ty, &got) {
                        return Err(Error::Check {
                            message: format!("ascription mismatch: value is {got:?}, expected {ty:?}"),
                        });
                    }
                    Ok(ty.clone())
                }
            }
        }
        Expr::MemLit { .. } => Err(Error::Check {
            message: "`@mem:hash` literal needs ascription, e.g. (@mem:abc:Mem[I])".into(),
        }),
        Expr::Float { .. } => Ok(Type::Float),
        Expr::RecordLit { name, type_args, fields } => {
            let rec = records.get(name.as_str()).ok_or_else(|| Error::Check {
                message: format!("unknown record `{name}`"),
            })?;
            let mut map = bind_type_args(&rec.type_params, type_args, "record", name)?;
            if fields.len() != rec.fields.len() {
                return Err(Error::Check {
                    message: format!(
                        "record `{name}` expects {} field(s), got {}",
                        rec.fields.len(),
                        fields.len()
                    ),
                });
            }
            for rf in &rec.fields {
                let init = fields.iter().find(|f| f.name == rf.name).ok_or_else(|| {
                    Error::Check {
                        message: format!("record `{name}` missing field `{}`", rf.name),
                    }
                })?;
                let got = type_of(
                    &init.value, locals, fns, records, builtins, scope, fn_name, type_params,
                )?;
                if type_contains_var(&rf.ty) {
                    unify(&rf.ty, &got, &mut map)?;
                } else {
                    let expected = subst(&rf.ty, &map);
                    if !types_eq(&expected, &got) {
                        return Err(Error::Check {
                            message: format!(
                                "record `{name}` field `{}`: expected {:?}, got {got:?}",
                                rf.name, expected
                            ),
                        });
                    }
                }
            }
            for f in fields {
                if !rec.fields.iter().any(|rf| rf.name == f.name) {
                    return Err(Error::Check {
                        message: format!("record `{name}` unknown field `{}`", f.name),
                    });
                }
            }
            let args: Vec<Type> = if rec.type_params.is_empty() {
                Vec::new()
            } else {
                rec.type_params
                    .iter()
                    .map(|p| {
                        map.get(p).cloned().ok_or_else(|| Error::Check {
                            message: format!("record `{name}`: cannot infer type param `{p}`"),
                        })
                    })
                    .collect::<Result<Vec<_>>>()?
            };
            Ok(Type::Named {
                name: name.clone(),
                args,
            })
        }
        Expr::Field { object, field } => {
            let ot = type_of(
                object, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let Type::Named { name, args } = ot else {
                return Err(Error::Check {
                    message: format!("field access on non-record {ot:?}"),
                });
            };
            // F-AG-07 — builtin Intent wire record (not a user `r Intent{…}`).
            if name == "Intent" && args.is_empty() {
                return match field.as_str() {
                    "kind" | "reply" | "body" => Ok(Type::Str),
                    "confidence" => Ok(Type::Float),
                    "fuel" => Ok(Type::Int),
                    _ => Err(Error::Check {
                        message: format!("Intent has no field `{field}`"),
                    }),
                };
            }
            // F-NS-05 — task contract record.
            if name == "TaskContract" && args.is_empty() {
                return match field.as_str() {
                    "goal" | "metric" | "on_fail" => Ok(Type::Str),
                    "budget" => Ok(Type::Int),
                    _ => Err(Error::Check {
                        message: format!("TaskContract has no field `{field}`"),
                    }),
                };
            }
            // F-AG-08 — handshake record.
            if name == "Handshake" && args.is_empty() {
                return match field.as_str() {
                    "phase" | "from" | "to" | "caps" | "nonce" | "note" => Ok(Type::Str),
                    _ => Err(Error::Check {
                        message: format!("Handshake has no field `{field}`"),
                    }),
                };
            }
            // F-AG-09 — provenance record.
            if name == "Provenance" && args.is_empty() {
                return match field.as_str() {
                    "source" | "agent" | "reason" | "parent" => Ok(Type::Str),
                    "step" => Ok(Type::Int),
                    _ => Err(Error::Check {
                        message: format!("Provenance has no field `{field}`"),
                    }),
                };
            }
            // F-NS-08 — introspect snapshot.
            if name == "Introspect" && args.is_empty() {
                return match field.as_str() {
                    "quota" | "recursion" | "recursion_limit" | "world" | "sandbox"
                    | "clock" | "fuel" | "lod" | "skills" | "scars" => Ok(Type::Int),
                    "sandbox_on" => Ok(Type::Bool),
                    _ => Err(Error::Check {
                        message: format!("Introspect has no field `{field}`"),
                    }),
                };
            }
            // F-HF-23 — information-flow label wrapper.
            if name == "Labeled" && args.len() == 1 {
                return match field.as_str() {
                    "label" => Ok(Type::Str),
                    "value" => Ok(args[0].clone()),
                    _ => Err(Error::Check {
                        message: format!("Labeled has no field `{field}`"),
                    }),
                };
            }
            let rec = records.get(name.as_str()).ok_or_else(|| Error::Check {
                message: format!("unknown record `{name}`"),
            })?;
            let map = bind_type_args(&rec.type_params, &args, "record", &name)?;
            rec.fields
                .iter()
                .find(|f| f.name == *field)
                .map(|f| subst(&f.ty, &map))
                .ok_or_else(|| Error::Check {
                    message: format!("record `{name}` has no field `{field}`"),
                })
        }
        Expr::Index { base, index } => {
            let bt = type_of(
                base, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let it = type_of(
                index, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if it != Type::Int {
                return Err(Error::Check {
                    message: format!("index must be Int, got {it:?}"),
                });
            }
            match bt {
                Type::List { elem } => Ok(*elem),
                other => Err(Error::Check {
                    message: format!("index on non-list {other:?}"),
                }),
            }
        }
        Expr::If {
            cond,
            then,
            else_,
        } => {
            let ct = type_of(
                cond, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if !types_eq(&ct, &Type::Bool) {
                return Err(Error::Check {
                    message: format!("ternary condition requires Bool, got {ct:?}"),
                });
            }
            let tt = type_of(
                then, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let et = type_of(
                else_, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            if !types_eq(&tt, &et) {
                return Err(Error::Check {
                    message: format!("ternary arms mismatched: {tt:?} vs {et:?}"),
                });
            }
            Ok(tt)
        }
        Expr::Binary { op, left, right } => {
            let lt = type_of(
                left, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let rt = type_of(
                right, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            match op {
                BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Rem => {
                    match (&lt, &rt) {
                        (Type::Int, Type::Int) => Ok(Type::Int),
                        (Type::Float, Type::Float)
                        | (Type::Float, Type::Int)
                        | (Type::Int, Type::Float) => Ok(Type::Float),
                        _ => Err(Error::Check {
                            message: format!(
                                "arithmetic requires Int/Float, got {lt:?} and {rt:?}"
                            ),
                        }),
                    }
                }
                BinOp::And => {
                    if !types_eq(&lt, &Type::Bool) || !types_eq(&rt, &Type::Bool) {
                        return Err(Error::Check {
                            message: format!("&& requires Bool, got {lt:?} and {rt:?}"),
                        });
                    }
                    Ok(Type::Bool)
                }
                BinOp::Eq | BinOp::Ne => {
                    if !types_eq(&lt, &rt)
                        && !matches!(
                            (&lt, &rt),
                            (Type::Float, Type::Int) | (Type::Int, Type::Float)
                        )
                    {
                        return Err(Error::Check {
                            message: format!("compare mismatched types {lt:?} vs {rt:?}"),
                        });
                    }
                    Ok(Type::Bool)
                }
                BinOp::Lt | BinOp::Le | BinOp::Gt | BinOp::Ge => {
                    match (&lt, &rt) {
                        (Type::Int, Type::Int)
                        | (Type::Float, Type::Float)
                        | (Type::Float, Type::Int)
                        | (Type::Int, Type::Float) => Ok(Type::Bool),
                        _ => Err(Error::Check {
                            message: format!(
                                "ordered compare requires Int/Float, got {lt:?} and {rt:?}"
                            ),
                        }),
                    }
                }
            }
        }
        Expr::Call { callee, type_args, args } => {
            if let Some(Type::Fn { params, ret }) = locals.get(callee) {
                if !type_args.is_empty() {
                    return Err(Error::Check {
                        message: "type args not supported on function values".into(),
                    });
                }
                if args.len() != params.len() {
                    return Err(Error::Check {
                        message: format!(
                            "`{callee}` expects {} arg(s), got {}",
                            params.len(),
                            args.len()
                        ),
                    });
                }
                for (a, p) in args.iter().zip(params.iter()) {
                    let at = type_of(
                        a, locals, fns, records, builtins, scope, fn_name, type_params,
                    )?;
                    if !types_eq(&at, p) {
                        return Err(Error::Check {
                            message: format!("arg type {at:?} != param {p:?}"),
                        });
                    }
                }
                return Ok(*ret.clone());
            }
            type_of_call(
                callee, type_args, args, locals, fns, records, builtins, scope, fn_name, type_params,
            )
        }
        Expr::MethodCall {
            object,
            method,
            args,
        } => {
            // Module-qualified call: `math.add` / `std.str.join3`
            if let Some(prefix) = expr_qual_path(object) {
                let callee = format!("{prefix}.{method}");
                if fns.contains_key(callee.as_str()) {
                    return type_of_call(
                        &callee,
                        &[],
                        args,
                        locals,
                        fns,
                        records,
                        builtins,
                        scope,
                        fn_name,
                        type_params,
                    );
                }
                // #465 — `prefix` is an imported module namespace (linked
                // fns are qualified `mod.member`): report the missing
                // member instead of falling through to "undefined name
                // <module>", which sent users hunting for a broken import.
                let mod_prefix = format!("{prefix}.");
                if fns.keys().any(|k| k.starts_with(&mod_prefix)) {
                    return Err(Error::Check {
                        message: format!(
                            "module `{prefix}` has no member `{method}` (check spelling, or add it to the module)"
                        ),
                    });
                }
            }
            let ot = type_of(
                object, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let Type::Named { name: ty_name, .. } = &ot else {
                return Err(Error::Check {
                    message: format!("method call on non-nominal type {ot:?}"),
                });
            };
            let callee = format!("{ty_name}.{method}");
            let f = fns.get(callee.as_str()).ok_or_else(|| Error::Check {
                message: format!("unknown method `{callee}`"),
            })?;
            if f.params.is_empty() {
                return Err(Error::Check {
                    message: format!("method `{callee}` needs a self parameter"),
                });
            }
            let self_ty = rewrite_self_ty(&f.params[0].ty, ty_name);
            if !types_eq(&self_ty, &ot) {
                return Err(Error::Check {
                    message: format!(
                        "method `{callee}` self type {self_ty:?} != receiver {ot:?}"
                    ),
                });
            }
            if args.len() + 1 != f.params.len() {
                return Err(Error::Check {
                    message: format!(
                        "`{callee}` expects {} arg(s) after self, got {}",
                        f.params.len().saturating_sub(1),
                        args.len()
                    ),
                });
            }
            for (a, p) in args.iter().zip(f.params.iter().skip(1)) {
                let at = type_of(
                    a, locals, fns, records, builtins, scope, fn_name, type_params,
                )?;
                let expected = rewrite_self_ty(&p.ty, ty_name);
                if !types_eq(&at, &expected) {
                    return Err(Error::Check {
                        message: format!("`{callee}` arg: expected {expected:?}, got {at:?}"),
                    });
                }
            }
            require_effects(&callee, &f.effects, scope, fn_name)?;
            Ok(rewrite_self_ty(&f.ret, ty_name))
        }
        Expr::CallValue { callee, args } => {
            let ct = type_of(
                callee, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let Type::Fn { params, ret } = ct else {
                return Err(Error::Check {
                    message: format!("call on non-function {ct:?}"),
                });
            };
            if args.len() != params.len() {
                return Err(Error::Check {
                    message: format!(
                        "function value expects {} arg(s), got {}",
                        params.len(),
                        args.len()
                    ),
                });
            }
            for (a, p) in args.iter().zip(params.iter()) {
                let at = type_of(
                    a, locals, fns, records, builtins, scope, fn_name, type_params,
                )?;
                if !types_eq(&at, p) {
                    return Err(Error::Check {
                        message: format!("arg type {at:?} != param {p:?}"),
                    });
                }
            }
            Ok(*ret)
        }
        Expr::Closure { params, body } => type_of_closure(
            params, body, locals, fns, records, builtins, scope, fn_name, type_params,
        ),
        Expr::Try { inner } => {
            let ity = type_of(
                inner, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            let ret = &fns.get(fn_name).ok_or_else(|| Error::Check {
                message: format!("`?` outside function `{fn_name}`"),
            })?.ret;
            match (&ity, ret) {
                (
                    Type::Named { name: n, args },
                    Type::Named { name: rn, args: rargs },
                ) if n == "Result" && rn == "Result" && args.len() >= 2 && rargs.len() >= 2 => {
                    if !types_eq(&args[1], &rargs[1]) {
                        return Err(Error::Check {
                            message: format!(
                                "`?` Err type {:?} != fn Result Err {:?}",
                                args[1], rargs[1]
                            ),
                        });
                    }
                    Ok(args[0].clone())
                }
                _ => Err(Error::Check {
                    message: format!(
                        "`?` expects Result in a Result-returning fn, got value {ity:?}, fn {ret:?}"
                    ),
                }),
            }
        }
        Expr::Spawn { callee, type_args, args } => {
            require_effects("spawn", &[Effect::Async], scope, fn_name)?;
            let inner = type_of_call(
                callee, type_args, args, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            Ok(Type::Task {
                elem: Box::new(inner),
            })
        }
        Expr::Await { inner } => {
            require_effects("await", &[Effect::Async], scope, fn_name)?;
            let ty = type_of(
                inner, locals, fns, records, builtins, scope, fn_name, type_params,
            )?;
            match ty {
                Type::Task { elem } => Ok(*elem),
                other => Err(Error::Check {
                    message: format!("await expects Task[T], got {other:?}"),
                }),
            }
        }
    }
}

fn type_of_closure(
    params: &[String],
    body: &Expr,
    locals: &HashMap<String, Type>,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
    scope: &HashSet<Effect>,
    fn_name: &str,
    type_params: &HashSet<String>,
) -> Result<Type> {
    let guesses: Vec<Vec<Type>> = vec![
        params.iter().map(|_| Type::Int).collect(),
        params.iter().map(|_| Type::Float).collect(),
        params.iter().map(|_| Type::Str).collect(),
        params.iter().map(|_| Type::Bool).collect(),
    ];
    let mut last_err = None;
    for guess in guesses {
        let mut cl = locals.clone();
        for (p, t) in params.iter().zip(guess.iter()) {
            cl.insert(p.clone(), t.clone());
        }
        match type_of(
            body, &cl, fns, records, builtins, scope, fn_name, type_params,
        ) {
            Ok(ret) => {
                return Ok(Type::Fn {
                    params: guess,
                    ret: Box::new(ret),
                });
            }
            Err(e) => last_err = Some(e),
        }
    }
    Err(last_err.unwrap_or_else(|| Error::Check {
        message: "cannot type closure".into(),
    }))
}

fn type_contains_var(ty: &Type) -> bool {
    match ty {
        Type::Var { .. } => true,
        Type::List { elem }
        | Type::Tensor { elem, .. }
        | Type::Task { elem }
        | Type::Chan { elem }
        | Type::Epistemic { elem, .. }
        | Type::Mem { elem } => type_contains_var(elem),
        Type::Map { key, val } => type_contains_var(key) || type_contains_var(val),
        Type::Fn { params, ret } => {
            params.iter().any(type_contains_var) || type_contains_var(ret)
        }
        Type::Named { args, .. } => args.iter().any(type_contains_var),
        _ => false,
    }
}

fn bind_type_args(
    params: &[String],
    args: &[Type],
    kind: &str,
    name: &str,
) -> Result<HashMap<String, Type>> {
    let mut map = HashMap::new();
    if args.is_empty() {
        return Ok(map);
    }
    if args.len() != params.len() {
        return Err(Error::Check {
            message: format!(
                "{kind} `{name}` expects {} type arg(s), got {}",
                params.len(),
                args.len()
            ),
        });
    }
    for (p, a) in params.iter().zip(args.iter()) {
        map.insert(p.clone(), a.clone());
    }
    Ok(map)
}

fn type_of_call(
    callee: &str,
    type_args: &[Type],
    args: &[Expr],
    locals: &HashMap<String, Type>,
    fns: &HashMap<&str, &FnItem>,
    records: &HashMap<&str, &RecordItem>,
    builtins: &HashMap<&str, Builtin>,
    scope: &HashSet<Effect>,
    fn_name: &str,
    type_params: &HashSet<String>,
) -> Result<Type> {
    let _ = type_params;
    let arg_tys: Result<Vec<Type>> = args
        .iter()
        .map(|a| type_of(a, locals, fns, records, builtins, scope, fn_name, type_params))
        .collect();
    let arg_tys = arg_tys?;


    match callee {
        "Some" => {
            if arg_tys.len() != 1 {
                return Err(Error::Check {
                    message: "`Some` expects 1 arg".into(),
                });
            }
            return Ok(Type::Named {
                name: "Option".into(),
                args: vec![arg_tys[0].clone()],
            });
        }
        "None" => {
            if !arg_tys.is_empty() {
                return Err(Error::Check {
                    message: "`None` expects 0 args".into(),
                });
            }
            let t = if type_args.len() == 1 {
                type_args[0].clone()
            } else {
                return Err(Error::Check {
                    message: "`None` needs a type arg: None[T]".into(),
                });
            };
            return Ok(Type::Named {
                name: "Option".into(),
                args: vec![t],
            });
        }
        "Ok" => {
            if arg_tys.len() != 1 {
                return Err(Error::Check {
                    message: "`Ok` expects 1 arg".into(),
                });
            }
            let e = if type_args.len() == 1 {
                type_args[0].clone()
            } else {
                Type::Str
            };
            return Ok(Type::Named {
                name: "Result".into(),
                args: vec![arg_tys[0].clone(), e],
            });
        }
        "Err" => {
            if arg_tys.len() != 1 {
                return Err(Error::Check {
                    message: "`Err` expects 1 arg".into(),
                });
            }
            let t = if type_args.len() == 1 {
                type_args[0].clone()
            } else {
                Type::Unit
            };
            return Ok(Type::Named {
                name: "Result".into(),
                args: vec![t, arg_tys[0].clone()],
            });
        }
        _ => {
            // User enum variant constructor: Circle(1) → Shape
            let variant = WAVE4.with(|c| {
                c.borrow()
                    .variants
                    .get(callee)
                    .map(|(en, fields)| (en.clone(), fields.clone()))
            });
            if let Some((enum_name, fields)) = variant {
                if arg_tys.len() != fields.len() {
                    return Err(Error::Check {
                        message: format!(
                            "`{callee}` expects {} arg(s), got {}",
                            fields.len(),
                            arg_tys.len()
                        ),
                    });
                }
                if !type_args.is_empty() {
                    return Err(Error::Check {
                        message: format!("`{callee}` does not take type arguments"),
                    });
                }
                for (i, (expected, got)) in fields.iter().zip(arg_tys.iter()).enumerate() {
                    if !types_eq(expected, got) {
                        return Err(Error::Check {
                            message: format!(
                                "`{callee}` arg {i}: expected {expected:?}, got {got:?}"
                            ),
                        });
                    }
                }
                return Ok(Type::Named {
                    name: enum_name,
                    args: vec![],
                });
            }
        }
    }
    // continue match for map_new — reopen
    match callee {
        "map_new" => {
            if !arg_tys.is_empty() {
                return Err(Error::Check {
                    message: "`map_new` expects 0 args".into(),
                });
            }
            let val = if type_args.len() == 1 {
                type_args[0].clone()
            } else if type_args.len() == 2 {
                type_args[1].clone()
            } else {
                return Err(Error::Check {
                    message: "`map_new` needs a value type: map_new[Int]()".into(),
                });
            };
            let key = if type_args.len() == 2 {
                type_args[0].clone()
            } else {
                Type::Str
            };
            if !types_eq(&key, &Type::Str) {
                return Err(Error::Check {
                    message: "Map keys must be Str in Wave 2".into(),
                });
            }
            return Ok(Type::Map {
                key: Box::new(key),
                val: Box::new(val),
            });
        }
        "chan_new" => {
            if !arg_tys.is_empty() {
                return Err(Error::Check {
                    message: "`chan_new` expects 0 args".into(),
                });
            }
            let Some(elem) = type_args.first() else {
                return Err(Error::Check {
                    message: "`chan_new` needs an element type: chan_new[Int]()".into(),
                });
            };
            if type_args.len() != 1 {
                return Err(Error::Check {
                    message: "`chan_new` expects one type arg".into(),
                });
            }
            require_effects("chan_new", &[Effect::Async], scope, fn_name)?;
            return Ok(Type::Chan {
                elem: Box::new(elem.clone()),
            });
        }
        _ => {}
    }

    if let Some(ty) = type_poly_builtin(callee, &arg_tys)? {
        if !type_args.is_empty() {
            return Err(Error::Check {
                message: format!("`{callee}` does not take type arguments"),
            });
        }
        if matches!(
            callee,
            "join"
                | "join_all"
                | "timeout_ms"
                | "chan_send"
                | "chan_recv"
                | "chan_try_recv"
                | "select_ms"
                | "select2_ms"
        ) {
            require_effects(callee, &[Effect::Async], scope, fn_name)?;
        }
        // #466 — XC batch mutators write hidden global state; require the
        // `xc` effect so pure `>U` really is pure.
        if crate::batch_xc::is_mutator(callee) {
            require_effects(callee, &[Effect::Xc], scope, fn_name)?;
        }
        return Ok(ty);
    }

    let builtin_key = stdlib::canonicalize(callee);
    if let Some(b) = builtins.get(builtin_key.as_str()) {
        if !type_args.is_empty() {
            return Err(Error::Check {
                message: format!("`{callee}` does not take type arguments"),
            });
        }
        check_arity_and_args(callee, b.params, &arg_tys)?;
        require_effects(callee, b.effects, scope, fn_name)?;
        return Ok(b.ret.clone());
    }

    if let Some(f) = fns.get(callee) {
        if f.params.len() != arg_tys.len() {
            return Err(Error::Check {
                message: format!(
                    "`{callee}` expects {} arg(s), got {}",
                    f.params.len(),
                    arg_tys.len()
                ),
            });
        }
        let owner = method_owner(callee).map(|s| s.to_string());
        let mut map = bind_type_args(&f.type_params, type_args, "fn", callee)?;
        if map.len() < f.type_params.len() {
            for (p, a) in f.params.iter().zip(arg_tys.iter()) {
                let pty = if let Some(o) = &owner {
                    rewrite_self_ty(&p.ty, o)
                } else {
                    p.ty.clone()
                };
                unify(&pty, a, &mut map)?;
            }
        } else {
            for (i, (p, a)) in f.params.iter().zip(arg_tys.iter()).enumerate() {
                let expected = if let Some(o) = &owner {
                    rewrite_self_ty(&subst(&p.ty, &map), o)
                } else {
                    subst(&p.ty, &map)
                };
                if !types_assignable(&expected, a) {
                    return Err(Error::Check {
                        message: format!(
                            "`{callee}` arg {i}: expected {expected:?}, got {a:?}"
                        ),
                    });
                }
            }
        }
        for tp in &f.type_params {
            if !map.contains_key(tp) {
                return Err(Error::Check {
                    message: format!("`{callee}`: cannot infer type param `{tp}`"),
                });
            }
        }
        require_effects(callee, &f.effects, scope, fn_name)?;
        let ret = subst(&f.ret, &map);
        return Ok(if let Some(o) = &owner {
            rewrite_self_ty(&ret, o)
        } else {
            ret
        });
    }

    Err(Error::Check {
        message: format!("undefined function `{callee}`"),
    })
}

fn is_floatish(ty: &Type) -> bool {
    matches!(
        ty,
        Type::Float | Type::Fp32 | Type::Fp16 | Type::Bf16 | Type::Int
    )
}

fn intent_ty() -> Type {
    Type::Named {
        name: "Intent".into(),
        args: vec![],
    }
}

fn task_contract_ty() -> Type {
    Type::Named {
        name: "TaskContract".into(),
        args: vec![],
    }
}

fn handshake_ty() -> Type {
    Type::Named {
        name: "Handshake".into(),
        args: vec![],
    }
}

fn provenance_ty() -> Type {
    Type::Named {
        name: "Provenance".into(),
        args: vec![],
    }
}

fn type_poly_builtin(callee: &str, args: &[Type]) -> Result<Option<Type>> {
    if let Some(ty) = crate::tool_stream::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::tensor_dsl::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::kernel_fuse::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::ftp::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::neuro_sym::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::par_nodes::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::device::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::vendor::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    if let Some(ty) = crate::batch::check_ty(callee, args)? {
        return Ok(Some(ty));
    }
    match callee {
        "mem_put" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`mem_put` expects 1 arg(s), got {}", args.len()),
                });
            }
            Ok(Some(Type::Mem {
                elem: Box::new(args[0].clone()),
            }))
        }
        "mem_put_acl" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`mem_put_acl` expects 2 arg(s), got {}", args.len()),
                });
            }
            if args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`mem_put_acl` acl must be Str, got {:?}", args[1]),
                });
            }
            Ok(Some(Type::Mem {
                elem: Box::new(args[0].clone()),
            }))
        }
        "mem_get" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`mem_get` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Mem { elem } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`mem_get` expects Mem[T], got {other:?}"),
                }),
            }
        }
        "mem_hash" | "mem_acl" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Mem { .. } => Ok(Some(Type::Str)),
                other => Err(Error::Check {
                    message: format!("`{callee}` expects Mem[T], got {other:?}"),
                }),
            }
        }
        "mem_has" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`mem_has` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Mem { .. } | Type::Str => Ok(Some(Type::Bool)),
                other => Err(Error::Check {
                    message: format!("`mem_has` expects Mem[T] or Str hash, got {other:?}"),
                }),
            }
        }
        "mem_ref" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`mem_ref` expects 1 arg(s), got {}", args.len()),
                });
            }
            if args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`mem_ref` expects Str hash, got {:?}", args[0]),
                });
            }
            // Untyped until ascribed: Mem[Unit] placeholder — prefer (@mem:h:Mem[T]) / ascription.
            Ok(Some(Type::Mem {
                elem: Box::new(Type::Unit),
            }))
        }
        "intent" => {
            if args.len() != 5 {
                return Err(Error::Check {
                    message: format!(
                        "`intent` expects 5 args (kind, confidence, reply, body, fuel), got {}",
                        args.len()
                    ),
                });
            }
            if args[0] != Type::Str
                || !is_floatish(&args[1])
                || args[2] != Type::Str
                || args[3] != Type::Str
                || args[4] != Type::Int
            {
                return Err(Error::Check {
                    message: format!(
                        "`intent` expects (Str, Float, Str, Str, Int), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(intent_ty()))
        }
        "intent_offer" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: format!(
                        "`intent_offer` expects 3 args (kind, confidence, fuel), got {}",
                        args.len()
                    ),
                });
            }
            if args[0] != Type::Str || !is_floatish(&args[1]) || args[2] != Type::Int {
                return Err(Error::Check {
                    message: format!(
                        "`intent_offer` expects (Str, Float, Int), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(Type::Unit))
        }
        "intent_clear_offers" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`intent_clear_offers` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Unit))
        }
        "intent_offers_len" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`intent_offers_len` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "intent_route" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`intent_route` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &intent_ty()) {
                return Err(Error::Check {
                    message: format!("`intent_route` expects Intent, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![intent_ty()],
            }))
        }
        "handshake_hello" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!(
                        "`handshake_hello` expects 2 args (from, caps), got {}",
                        args.len()
                    ),
                });
            }
            if args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`handshake_hello` expects (Str, Str), got {:?}", args),
                });
            }
            Ok(Some(handshake_ty()))
        }
        "handshake_ack" | "handshake_nack" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 2 args (Handshake, Str), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &handshake_ty()) || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects (Handshake, Str), got {:?}", args),
                });
            }
            Ok(Some(handshake_ty()))
        }
        "handshake_ok" | "handshake_done" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &handshake_ty()) {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Handshake, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Bool))
        }
        "handshake_wire" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`handshake_wire` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &handshake_ty()) {
                return Err(Error::Check {
                    message: format!("`handshake_wire` expects Handshake, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Str))
        }
        "handshake_parse" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`handshake_parse` expects 1 arg(s), got {}", args.len()),
                });
            }
            if args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`handshake_parse` expects Str, got {:?}", args[0]),
                });
            }
            Ok(Some(handshake_ty()))
        }
        "handshake_negotiate" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!(
                        "`handshake_negotiate` expects 2 Handshakes, got {}",
                        args.len()
                    ),
                });
            }
            if !types_eq(&args[0], &handshake_ty()) || !types_eq(&args[1], &handshake_ty()) {
                return Err(Error::Check {
                    message: format!(
                        "`handshake_negotiate` expects (Handshake, Handshake), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![handshake_ty()],
            }))
        }
        "world_stash" | "world_drop_stash" | "merge_world" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 Str, got {}", args.len()),
                });
            }
            if args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Str, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Unit))
        }
        "world_has_stash" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`world_has_stash` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "sandbox_active" | "sandbox_enter" | "sandbox_leave" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(if callee == "sandbox_active" {
                Type::Bool
            } else {
                Type::Unit
            }))
        }
        "sandbox_depth" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`sandbox_depth` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "sandbox_has" | "sandbox_grant" | "sandbox_revoke" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Str, got {:?}", args),
                });
            }
            Ok(Some(if callee == "sandbox_has" {
                Type::Bool
            } else {
                Type::Unit
            }))
        }
        "checkpoint" | "state_checkpoint" | "checkpoint_len" | "audit_len" | "audit_root"
        | "state_len" | "rep_len" | "degrade_len" | "degrade_mode_get" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(
                if matches!(
                    callee,
                    "checkpoint_len" | "audit_len" | "state_len" | "rep_len" | "degrade_len"
                ) {
                    Type::Int
                } else if callee == "degrade_mode_get" {
                    Type::Str
                } else {
                    Type::Str
                },
            ))
        }
        "state_cap" | "state_at" | "state_rewind" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Int, got {:?}", args),
                });
            }
            Ok(Some(if callee == "state_at" {
                Type::Str
            } else {
                Type::Unit
            }))
        }
        "rep_record" => {
            if args.len() != 3
                || args[0] != Type::Str
                || args[1] != Type::Bool
                || !is_floatish(&args[2])
            {
                return Err(Error::Check {
                    message: format!(
                        "`rep_record` expects (Str, Bool, Float), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(Type::Unit))
        }
        "rep_score" | "rep_calibration" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Float))
        }
        "rep_has" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`rep_has` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "degrade_set" => {
            if args.len() != 2 || args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`degrade_set` expects (Str, Str), got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "degrade_mode" | "degrade_route" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Str, got {:?}", args),
                });
            }
            Ok(Some(if callee == "degrade_route" {
                Type::Str
            } else {
                Type::Unit
            }))
        }
        "foreign" | "is_foreign" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg, got {}", args.len()),
                });
            }
            if callee == "is_foreign" {
                Ok(Some(Type::Bool))
            } else {
                Ok(Some(Type::Epistemic {
                    tag: crate::ast::EpistemicTag::Tainted,
                    elem: Box::new(args[0].clone()),
                }))
            }
        }
        "boundary_admit" => {
            if args.len() != 2 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`boundary_admit` expects (Str, T), got {:?}", args),
                });
            }
            Ok(Some(Type::Epistemic {
                tag: crate::ast::EpistemicTag::Tainted,
                elem: Box::new(args[1].clone()),
            }))
        }
        "intent_offer_lat" => {
            if args.len() != 4
                || args[0] != Type::Str
                || !is_floatish(&args[1])
                || args[2] != Type::Int
                || args[3] != Type::Int
            {
                return Err(Error::Check {
                    message: format!(
                        "`intent_offer_lat` expects (Str, Float, Int, Int), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(Type::Unit))
        }
        "intent_route_fast" => {
            if args.len() != 1 || !types_eq(&args[0], &intent_ty()) {
                return Err(Error::Check {
                    message: format!("`intent_route_fast` expects Intent, got {:?}", args),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![intent_ty()],
            }))
        }
        "checkpoint_has" | "rewind" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Str, got {:?}", args),
                });
            }
            Ok(Some(if callee == "checkpoint_has" {
                Type::Bool
            } else {
                Type::Unit
            }))
        }
        "label" => {
            if args.len() != 2 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`label` expects (Str, T), got {:?}", args),
                });
            }
            Ok(Some(Type::Named {
                name: "Labeled".into(),
                args: vec![args[1].clone()],
            }))
        }
        "label_of" | "label_ok" | "label_unwrap" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg, got {}", args.len()),
                });
            }
            let Type::Named { name, args: ta } = &args[0] else {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Labeled[T], got {:?}", args[0]),
                });
            };
            if name != "Labeled" || ta.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Labeled[T], got {:?}", args[0]),
                });
            }
            Ok(Some(match callee {
                "label_of" => Type::Str,
                "label_ok" => Type::Bool,
                _ => ta[0].clone(),
            }))
        }
        "label_flows" => {
            if args.len() != 2 || args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`label_flows` expects (Str, Str), got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "audit_append" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`audit_append` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Str))
        }
        "audit_verify" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`audit_verify` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Bool))
        }
        "audit_reload" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`audit_reload` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Bool))
        }
        "cap_block_enter" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`cap_block_enter` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "cap_block_leave" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`cap_block_leave` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Unit))
        }
        "introspect" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`introspect` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Named {
                name: "Introspect".into(),
                args: vec![],
            }))
        }
        "lod_set" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`lod_set` expects Int, got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "lod_get" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`lod_get` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "lod_pick" => {
            if args.len() != 3 || args.iter().any(|t| *t != Type::Str) {
                return Err(Error::Check {
                    message: format!("`lod_pick` expects (Str, Str, Str), got {:?}", args),
                });
            }
            Ok(Some(Type::Str))
        }
        "skill_register" => {
            if args.len() != 3 || args.iter().any(|t| *t != Type::Str) {
                return Err(Error::Check {
                    message: format!(
                        "`skill_register` expects (Str, Str, Str), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(Type::Unit))
        }
        "skill_has" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`skill_has` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "skill_version" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`skill_version` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![Type::Str],
            }))
        }
        "skill_caps" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`skill_caps` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Str))
        }
        "skill_len" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`skill_len` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "scar_record" => {
            if args.len() != 2 || args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`scar_record` expects (Str, Str), got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "scar_has" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`scar_has` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "scar_why" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`scar_why` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![Type::Str],
            }))
        }
        "scar_clear" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`scar_clear` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "scar_len" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`scar_len` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "constitution_set" | "constitution_ok" => {
            if args.len() != 2 || args[0] != Type::Str || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`{callee}` expects (Str, Str), got {:?}", args),
                });
            }
            Ok(Some(if callee == "constitution_ok" {
                Type::Bool
            } else {
                Type::Unit
            }))
        }
        "constitution_seal" | "resource_compute_clear" | "entropy_clear" | "stagnation_clear" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Unit))
        }
        "constitution_sealed" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`constitution_sealed` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Bool))
        }
        "constitution_has" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`constitution_has` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "constitution_get" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`constitution_get` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Str))
        }
        "constitution_len" | "resource_compute" | "entropy_left" | "entropy_used"
        | "stagnation_streak" | "stagnation_limit_get" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "entropy_set" | "stagnation_limit" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Int, got {:?}", args),
                });
            }
            Ok(Some(Type::Unit))
        }
        "stagnation_observe" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`stagnation_observe` expects Str, got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "clock_now" | "clock_tick" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "clock_merge" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`clock_merge` expects Int, got {:?}", args),
                });
            }
            Ok(Some(Type::Int))
        }
        "happens_before" => {
            if args.len() != 2 || args[0] != Type::Int || args[1] != Type::Int {
                return Err(Error::Check {
                    message: format!("`happens_before` expects (Int, Int), got {:?}", args),
                });
            }
            Ok(Some(Type::Bool))
        }
        "fuse_answers" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`fuse_answers` expects 2 args, got {}", args.len()),
                });
            }
            let Type::List { elem } = &args[0] else {
                return Err(Error::Check {
                    message: format!("`fuse_answers` expects List[Str], got {:?}", args[0]),
                });
            };
            if !types_eq(elem, &Type::Str) || args[1] != Type::Str {
                return Err(Error::Check {
                    message: format!("`fuse_answers` expects (List[Str], Str), got {:?}", args),
                });
            }
            Ok(Some(Type::Str))
        }
        "fuse_intents" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`fuse_intents` expects 1 arg, got {}", args.len()),
                });
            }
            let Type::List { elem } = &args[0] else {
                return Err(Error::Check {
                    message: format!("`fuse_intents` expects List[Intent], got {:?}", args[0]),
                });
            };
            if !types_eq(elem, &intent_ty()) {
                return Err(Error::Check {
                    message: format!("`fuse_intents` expects List[Intent], got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![intent_ty()],
            }))
        }
        "quota_set" | "recursion_limit" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 Int, got {}", args.len()),
                });
            }
            if args[0] != Type::Int {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Int, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Unit))
        }
        "quota_clear" | "recursion_limit_clear" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Unit))
        }
        "quota_left" | "recursion_depth" | "recursion_limit_get" => {
            if !args.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 0 args, got {}", args.len()),
                });
            }
            Ok(Some(Type::Int))
        }
        "provenance" => {
            if args.len() != 5 {
                return Err(Error::Check {
                    message: format!(
                        "`provenance` expects 5 args (source, agent, reason, parent, step), got {}",
                        args.len()
                    ),
                });
            }
            if args[0] != Type::Str
                || args[1] != Type::Str
                || args[2] != Type::Str
                || args[3] != Type::Str
                || args[4] != Type::Int
            {
                return Err(Error::Check {
                    message: format!(
                        "`provenance` expects (Str, Str, Str, Str, Int), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(provenance_ty()))
        }
        "provenance_ok" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`provenance_ok` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &provenance_ty()) {
                return Err(Error::Check {
                    message: format!("`provenance_ok` expects Provenance, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Bool))
        }
        "provenance_hash" | "provenance_wire" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &provenance_ty()) {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Provenance, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Str))
        }
        "provenance_parse" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`provenance_parse` expects 1 arg(s), got {}", args.len()),
                });
            }
            if args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`provenance_parse` expects Str, got {:?}", args[0]),
                });
            }
            Ok(Some(provenance_ty()))
        }
        "provenance_extend" => {
            if args.len() != 4 {
                return Err(Error::Check {
                    message: format!(
                        "`provenance_extend` expects 4 args (parent, source, agent, reason), got {}",
                        args.len()
                    ),
                });
            }
            if !types_eq(&args[0], &provenance_ty())
                || args[1] != Type::Str
                || args[2] != Type::Str
                || args[3] != Type::Str
            {
                return Err(Error::Check {
                    message: format!(
                        "`provenance_extend` expects (Provenance, Str, Str, Str), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(provenance_ty()))
        }
        "task_contract" => {
            if args.len() != 4 {
                return Err(Error::Check {
                    message: format!(
                        "`task_contract` expects 4 args (goal, metric, budget, on_fail), got {}",
                        args.len()
                    ),
                });
            }
            if args[0] != Type::Str
                || args[1] != Type::Str
                || args[2] != Type::Int
                || args[3] != Type::Str
            {
                return Err(Error::Check {
                    message: format!(
                        "`task_contract` expects (Str, Str, Int, Str), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(task_contract_ty()))
        }
        "task_contract_ok" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`task_contract_ok` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &task_contract_ty()) {
                return Err(Error::Check {
                    message: format!("`task_contract_ok` expects TaskContract, got {:?}", args[0]),
                });
            }
            Ok(Some(Type::Bool))
        }
        "intent_from_task" => {
            if args.len() != 5 {
                return Err(Error::Check {
                    message: format!(
                        "`intent_from_task` expects 5 args (TaskContract, kind, conf, reply, body), got {}",
                        args.len()
                    ),
                });
            }
            if !types_eq(&args[0], &task_contract_ty())
                || args[1] != Type::Str
                || !is_floatish(&args[2])
                || args[3] != Type::Str
                || args[4] != Type::Str
            {
                return Err(Error::Check {
                    message: format!(
                        "`intent_from_task` expects (TaskContract, Str, Float, Str, Str), got {:?}",
                        args
                    ),
                });
            }
            Ok(Some(intent_ty()))
        }
        "run_task" | "try_task" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 2 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &task_contract_ty()) {
                return Err(Error::Check {
                    message: format!("`{callee}` expects TaskContract as arg0, got {:?}", args[0]),
                });
            }
            let Type::Fn { params, ret } = &args[1] else {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Fn as arg1, got {:?}", args[1]),
                });
            };
            if !params.is_empty() {
                return Err(Error::Check {
                    message: format!("`{callee}` thunk must be nullary Fn, got {:?}", args[1]),
                });
            }
            if callee == "try_task" {
                Ok(Some(Type::Named {
                    name: "Option".into(),
                    args: vec![(**ret).clone()],
                }))
            } else {
                Ok(Some((**ret).clone()))
            }
        }
        "intent_ok" | "intent_wire" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            if !types_eq(&args[0], &intent_ty()) {
                return Err(Error::Check {
                    message: format!("`{callee}` expects Intent, got {:?}", args[0]),
                });
            }
            Ok(Some(if callee == "intent_ok" {
                Type::Bool
            } else {
                Type::Str
            }))
        }
        "intent_parse" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`intent_parse` expects 1 arg(s), got {}", args.len()),
                });
            }
            if args[0] != Type::Str {
                return Err(Error::Check {
                    message: format!("`intent_parse` expects Str, got {:?}", args[0]),
                });
            }
            Ok(Some(intent_ty()))
        }
        "verified" | "infer" | "assume" | "taint" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            let tag = match callee {
                "verified" => EpistemicTag::Verified,
                "infer" | "assume" => EpistemicTag::Inferred,
                "taint" => EpistemicTag::Tainted,
                _ => unreachable!(),
            };
            Ok(Some(Type::Epistemic {
                tag,
                elem: Box::new(args[0].clone()),
            }))
        }
        "epi_unwrap" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`epi_unwrap` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Epistemic { elem, .. } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`epi_unwrap` expects Verified/Inferred/Tainted[T], got {other:?}"),
                }),
            }
        }
        "verify_gate" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`verify_gate` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Epistemic {
                    tag: EpistemicTag::Tainted | EpistemicTag::Inferred,
                    elem,
                } => Ok(Some(Type::Epistemic {
                    tag: EpistemicTag::Verified,
                    elem: elem.clone(),
                })),
                Type::Epistemic {
                    tag: EpistemicTag::Verified,
                    elem,
                } => Ok(Some(Type::Epistemic {
                    tag: EpistemicTag::Verified,
                    elem: elem.clone(),
                })),
                other => Err(Error::Check {
                    message: format!(
                        "`verify_gate` expects Inferred/Tainted[T] (or Verified), got {other:?}"
                    ),
                }),
            }
        }
        "jvp" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: format!("`jvp` expects 3 arg(s), got {}", args.len()),
                });
            }
            let Type::Fn { params, ret } = &args[0] else {
                return Err(Error::Check {
                    message: format!("`jvp` expects Fn[F,F], got {:?}", args[0]),
                });
            };
            if params.len() != 1 || !is_floatish(&params[0]) || !is_floatish(ret) {
                return Err(Error::Check {
                    message: format!("`jvp` expects Fn[F,F]-like, got {:?}", args[0]),
                });
            }
            if !is_floatish(&args[1]) || !is_floatish(&args[2]) {
                return Err(Error::Check {
                    message: format!(
                        "`jvp` x/v must be Float-like, got {:?}, {:?}",
                        args[1], args[2]
                    ),
                });
            }
            Ok(Some(Type::List {
                elem: Box::new(Type::Float),
            }))
        }
        "grad" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`grad` expects 2 arg(s), got {}", args.len()),
                });
            }
            let Type::Fn { params, ret } = &args[0] else {
                return Err(Error::Check {
                    message: format!("`grad` expects Fn[F,F], got {:?}", args[0]),
                });
            };
            if params.len() != 1 || !is_floatish(&params[0]) || !is_floatish(ret) {
                return Err(Error::Check {
                    message: format!("`grad` expects Fn[F,F]-like, got {:?}", args[0]),
                });
            }
            if !is_floatish(&args[1]) {
                return Err(Error::Check {
                    message: format!("`grad` x must be Float-like, got {:?}", args[1]),
                });
            }
            Ok(Some(Type::Float))
        }
        "tensor" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`tensor` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::List { elem } => Ok(Some(Type::Tensor {
                    elem: elem.clone(),
                    shape: None,
                })),
                other => Err(Error::Check {
                    message: format!("`tensor` expects List[T], got {other:?}"),
                }),
            }
        }
        "tensor_shape" | "tensor_rank" | "tensor_numel" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`{callee}` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::Tensor { .. } => Ok(Some(if callee == "tensor_shape" {
                    Type::List {
                        elem: Box::new(Type::Int),
                    }
                } else {
                    Type::Int
                })),
                other => Err(Error::Check {
                    message: format!("`{callee}` expects Tensor[T], got {other:?}"),
                }),
            }
        }
        "tensor_get" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`tensor_get` expects 2 arg(s), got {}", args.len()),
                });
            }
            if args[1] != Type::Int {
                return Err(Error::Check {
                    message: format!("`tensor_get` index must be Int, got {:?}", args[1]),
                });
            }
            match &args[0] {
                Type::Tensor { elem, .. } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`tensor_get` expects Tensor, got {other:?}"),
                }),
            }
        }
        "tensor_reshape" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`tensor_reshape` expects 2 arg(s), got {}", args.len()),
                });
            }
            let Type::List { elem } = &args[1] else {
                return Err(Error::Check {
                    message: format!("`tensor_reshape` shape must be List[Int], got {:?}", args[1]),
                });
            };
            if !types_eq(elem, &Type::Int) {
                return Err(Error::Check {
                    message: format!("`tensor_reshape` shape must be List[Int], got {:?}", args[1]),
                });
            }
            match &args[0] {
                Type::Tensor { elem, .. } => Ok(Some(Type::Tensor {
                    elem: elem.clone(),
                    shape: None,
                })),
                other => Err(Error::Check {
                    message: format!("`tensor_reshape` expects Tensor, got {other:?}"),
                }),
            }
        }
        "tensor_add" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`tensor_add` expects 2 arg(s), got {}", args.len()),
                });
            }
            match (&args[0], &args[1]) {
                (
                    Type::Tensor {
                        elem: a,
                        shape: sa,
                    },
                    Type::Tensor {
                        elem: b,
                        shape: sb,
                    },
                ) if types_eq(a, b) => {
                    if !is_numeric_elem(a) {
                        return Err(Error::Check {
                            message: "`tensor_add` elem must be numeric (I/F/F32/F16/BF16/I8/I4)"
                                .into(),
                        });
                    }
                    if !shapes_compatible(sa, sb) {
                        return Err(Error::Check {
                            message: format!("`tensor_add` shape mismatch {sa:?} vs {sb:?}"),
                        });
                    }
                    let shape = match (sa, sb) {
                        (Some(x), Some(y)) if x == y => Some(x.clone()),
                        (Some(x), None) | (None, Some(x)) => Some(x.clone()),
                        _ => None,
                    };
                    Ok(Some(Type::Tensor {
                        elem: a.clone(),
                        shape,
                    }))
                }
                _ => Err(Error::Check {
                    message: format!(
                        "`tensor_add` expects (Tensor[T], Tensor[T]), got {:?}, {:?}",
                        args[0], args[1]
                    ),
                }),
            }
        }
        "len" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`len` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::List { .. } | Type::Map { .. } | Type::Tensor { .. } => Ok(Some(Type::Int)),
                Type::Named { name, .. } if name == "Json" => Ok(Some(Type::Int)),
                other => Err(Error::Check {
                    message: format!("`len` expects List/Map/Tensor, got {other:?}"),
                }),
            }
        }
        "get" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`get` expects 2 arg(s), got {}", args.len()),
                });
            }
            if args[1] != Type::Int {
                return Err(Error::Check {
                    message: format!("`get` index must be Int, got {:?}", args[1]),
                });
            }
            match &args[0] {
                Type::List { elem } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`get` expects List, got {other:?}"),
                }),
            }
        }
        "push" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: format!("`push` expects 2 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::List { elem } if types_eq(elem, &args[1]) => Ok(Some(Type::List {
                    elem: elem.clone(),
                })),
                Type::List { elem } => Err(Error::Check {
                    message: format!("`push` elem expected {elem:?}, got {:?}", args[1]),
                }),
                other => Err(Error::Check {
                    message: format!("`push` expects List, got {other:?}"),
                }),
            }
        }
        // #28 — persistent list mutators (copy-on-write).
        "list_set" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: format!("`list_set` expects 3 arg(s), got {}", args.len()),
                });
            }
            if args[1] != Type::Int {
                return Err(Error::Check {
                    message: format!("`list_set` index must be Int, got {:?}", args[1]),
                });
            }
            match &args[0] {
                Type::List { elem } if types_eq(elem, &args[2]) => Ok(Some(Type::List {
                    elem: elem.clone(),
                })),
                Type::List { elem } => Err(Error::Check {
                    message: format!("`list_set` elem expected {elem:?}, got {:?}", args[2]),
                }),
                other => Err(Error::Check {
                    message: format!("`list_set` expects List, got {other:?}"),
                }),
            }
        }
        "list_pop" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: format!("`list_pop` expects 1 arg(s), got {}", args.len()),
                });
            }
            match &args[0] {
                Type::List { .. } => Ok(Some(args[0].clone())),
                other => Err(Error::Check {
                    message: format!("`list_pop` expects List, got {other:?}"),
                }),
            }
        }
        "list_slice" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: format!("`list_slice` expects 3 arg(s), got {}", args.len()),
                });
            }
            if args[1] != Type::Int || args[2] != Type::Int {
                return Err(Error::Check {
                    message: "`list_slice` bounds must be Int".into(),
                });
            }
            match &args[0] {
                Type::List { .. } => Ok(Some(args[0].clone())),
                other => Err(Error::Check {
                    message: format!("`list_slice` expects List, got {other:?}"),
                }),
            }
        }
        "str_int" => {
            if args.len() != 1 || args[0] != Type::Int {
                return Err(Error::Check {
                    message: "`str_int` expects (Int)".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        "str_float" => {
            if args.len() != 1 || !matches!(args[0], Type::Float | Type::Int) {
                return Err(Error::Check {
                    message: "`str_float` expects (Float|Int)".into(),
                });
            }
            Ok(Some(Type::Str))
        }
        "map_set" => {
            if args.len() != 3 {
                return Err(Error::Check {
                    message: "`map_set` expects (Map, K, V)".into(),
                });
            }
            match &args[0] {
                Type::Map { key, val }
                    if types_eq(key, &args[1]) && types_eq(val, &args[2]) =>
                {
                    Ok(Some(args[0].clone()))
                }
                Type::Map { key, val } => Err(Error::Check {
                    message: format!("`map_set` expected key {key:?} val {val:?}"),
                }),
                other => Err(Error::Check {
                    message: format!("`map_set` expects Map, got {other:?}"),
                }),
            }
        }
        "map_get" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`map_get` expects (Map, K)".into(),
                });
            }
            match &args[0] {
                Type::Map { key, val } if types_eq(key, &args[1]) => Ok(Some(Type::Named {
                    name: "Option".into(),
                    args: vec![(**val).clone()],
                })),
                Type::Map { key, .. } => Err(Error::Check {
                    message: format!("`map_get` key expected {key:?}"),
                }),
                // #448: json_parse yields a runtime Map — allow field reads.
                Type::Named { name, .. } if name == "Json" => {
                    if args[1] != Type::Str {
                        return Err(Error::Check {
                            message: "`map_get` on Json expects Str key".into(),
                        });
                    }
                    Ok(Some(Type::Named {
                        name: "Option".into(),
                        args: vec![Type::Named {
                            name: "Json".into(),
                            args: vec![],
                        }],
                    }))
                }
                other => Err(Error::Check {
                    message: format!("`map_get` expects Map, got {other:?}"),
                }),
            }
        }
        "map_has" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`map_has` expects (Map, K)".into(),
                });
            }
            match &args[0] {
                Type::Map { key, .. } if types_eq(key, &args[1]) => Ok(Some(Type::Bool)),
                Type::Map { .. } => Err(Error::Check {
                    message: "`map_has` key type mismatch".into(),
                }),
                // #448: Json is a runtime Map — key test allowed.
                Type::Named { name, .. } if name == "Json" => {
                    if args[1] != Type::Str {
                        return Err(Error::Check {
                            message: "`map_has` on Json expects Str key".into(),
                        });
                    }
                    Ok(Some(Type::Bool))
                }
                other => Err(Error::Check {
                    message: format!("`map_has` expects Map, got {other:?}"),
                }),
            }
        }
        "map_keys" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`map_keys` expects (Map)".into(),
                });
            }
            match &args[0] {
                Type::Map { key, .. } => Ok(Some(Type::List { elem: key.clone() })),
                // #448: Json object keys are Str at runtime.
                Type::Named { name, .. } if name == "Json" => {
                    Ok(Some(Type::List {
                        elem: Box::new(Type::Str),
                    }))
                }
                other => Err(Error::Check {
                    message: format!("`map_keys` expects Map, got {other:?}"),
                }),
            }
        }
        "list_sum" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`list_sum` expects (List[Int])".into(),
                });
            }
            match &args[0] {
                Type::List { elem } if types_eq(elem, &Type::Int) => Ok(Some(Type::Int)),
                other => Err(Error::Check {
                    message: format!("`list_sum` expects List[Int], got {other:?}"),
                }),
            }
        }
        "list_rev" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`list_rev` expects (List)".into(),
                });
            }
            match &args[0] {
                Type::List { .. } => Ok(Some(args[0].clone())),
                other => Err(Error::Check {
                    message: format!("`list_rev` expects List, got {other:?}"),
                }),
            }
        }
        "json_parse" => {
            if args.len() != 1 || args[0] != Type::Str {
                return Err(Error::Check {
                    message: "`json_parse` expects (Str)".into(),
                });
            }
            Ok(Some(Type::Named {
                name: "Json".into(),
                args: vec![],
            }))
        }
        "list_map" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`list_map` expects (List[T], Fn[T]->U)".into(),
                });
            }
            match (&args[0], &args[1]) {
                (Type::List { elem }, Type::Fn { params, ret })
                    if params.len() == 1 && types_eq(&params[0], elem) =>
                {
                    Ok(Some(Type::List { elem: ret.clone() }))
                }
                _ => Err(Error::Check {
                    message: "`list_map` type mismatch".into(),
                }),
            }
        }
        "list_filter" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`list_filter` expects (List[T], Fn[T]->Bool)".into(),
                });
            }
            match (&args[0], &args[1]) {
                (Type::List { elem }, Type::Fn { params, ret })
                    if params.len() == 1
                        && types_eq(&params[0], elem)
                        && types_eq(ret, &Type::Bool) =>
                {
                    Ok(Some(args[0].clone()))
                }
                _ => Err(Error::Check {
                    message: "`list_filter` type mismatch".into(),
                }),
            }
        }
        "json_stringify" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`json_stringify` expects 1 arg".into(),
                });
            }
            if is_jsonish(&args[0]) {
                Ok(Some(Type::Str))
            } else {
                Err(Error::Check {
                    message: format!("`json_stringify` got {:?}", args[0]),
                })
            }
        }
        "join" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`join` expects (Task[T])".into(),
                });
            }
            match &args[0] {
                Type::Task { elem } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`join` expects Task, got {other:?}"),
                }),
            }
        }
        "join_all" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`join_all` expects (List[Task[T]])".into(),
                });
            }
            match &args[0] {
                Type::List { elem } => match &**elem {
                    Type::Task { elem: inner } => Ok(Some(Type::List {
                        elem: inner.clone(),
                    })),
                    other => Err(Error::Check {
                        message: format!("`join_all` expects List[Task], got List of {other:?}"),
                    }),
                },
                other => Err(Error::Check {
                    message: format!("`join_all` expects List, got {other:?}"),
                }),
            }
        }
        "timeout_ms" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`timeout_ms` expects (Task[T], Int)".into(),
                });
            }
            if args[1] != Type::Int {
                return Err(Error::Check {
                    message: "`timeout_ms` ms must be Int".into(),
                });
            }
            match &args[0] {
                Type::Task { elem } => Ok(Some(Type::Named {
                    name: "Result".into(),
                    args: vec![(**elem).clone(), Type::Str],
                })),
                other => Err(Error::Check {
                    message: format!("`timeout_ms` expects Task, got {other:?}"),
                }),
            }
        }
        "chan_send" => {
            if args.len() != 2 {
                return Err(Error::Check {
                    message: "`chan_send` expects (Chan[T], T)".into(),
                });
            }
            match &args[0] {
                Type::Chan { elem } if types_eq(elem, &args[1]) => Ok(Some(Type::Unit)),
                Type::Chan { elem } => Err(Error::Check {
                    message: format!("`chan_send` expected {elem:?}"),
                }),
                other => Err(Error::Check {
                    message: format!("`chan_send` expects Chan, got {other:?}"),
                }),
            }
        }
        "chan_recv" => {
            if args.len() != 1 {
                return Err(Error::Check {
                    message: "`chan_recv` expects (Chan[T])".into(),
                });
            }
            match &args[0] {
                Type::Chan { elem } => Ok(Some((**elem).clone())),
                other => Err(Error::Check {
                    message: format!("`chan_recv` expects Chan, got {other:?}"),
                }),
            }
        }
        "chan_try_recv" | "select_ms" => {
            let ch_ty = if callee == "select_ms" {
                if args.len() != 2 || args[0] != Type::Int {
                    return Err(Error::Check {
                        message: "`select_ms` expects (Int, Chan[T])".into(),
                    });
                }
                &args[1]
            } else {
                if args.len() != 1 {
                    return Err(Error::Check {
                        message: "`chan_try_recv` expects (Chan[T])".into(),
                    });
                }
                &args[0]
            };
            match ch_ty {
                Type::Chan { elem } => Ok(Some(Type::Named {
                    name: "Option".into(),
                    args: vec![(**elem).clone()],
                })),
                other => Err(Error::Check {
                    message: format!("`{callee}` expects Chan, got {other:?}"),
                }),
            }
        }
        "select2_ms" => {
            if args.len() != 3
                || args[0] != Type::Int
                || !matches!(args[1], Type::Chan { .. })
                || !matches!(args[2], Type::Chan { .. })
            {
                return Err(Error::Check {
                    message: "`select2_ms` expects (Int, Chan, Chan)".into(),
                });
            }
            Ok(Some(Type::Named {
                name: "Option".into(),
                args: vec![Type::List {
                    elem: Box::new(Type::Named {
                        name: "Json".into(),
                        args: vec![],
                    }),
                }],
            }))
        }
        _ => Ok(None),
    }
}

fn is_jsonish(ty: &Type) -> bool {
    match ty {
        Type::Named { name, .. } if name == "Json" => true,
        Type::Int | Type::Float | Type::Str | Type::Bool | Type::Unit => true,
        Type::List { elem } => is_jsonish(elem),
        Type::Map { key, val } => types_eq(key, &Type::Str) && is_jsonish(val),
        _ => false,
    }
}

fn check_arity_and_args(callee: &str, params: &[Type], args: &[Type]) -> Result<()> {
    if params.len() != args.len() {
        return Err(Error::Check {
            message: format!(
                "`{callee}` expects {} arg(s), got {}",
                params.len(),
                args.len()
            ),
        });
    }
    for (i, (expected, got)) in params.iter().zip(args.iter()).enumerate() {
        if !types_assignable(expected, got) {
            return Err(Error::Check {
                message: format!("`{callee}` arg {i}: expected {expected:?}, got {got:?}"),
            });
        }
    }
    Ok(())
}

/// Parse then type-check (single file; no unresolved imports).
pub fn check_source(source: &str) -> Result<Module> {
    crate::process_cli::ensure_os_kit();
    let module = crate::parse(source)?;
    check(&module)?;
    Ok(module)
}
