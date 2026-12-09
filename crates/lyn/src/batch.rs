//! Big-batch feature surface (F-AG-14/HF-06, HF-16, NS-09, PH-01, PH-07/HF-10,
//! TR-01, WD-04, HF-14/15/21/22, ML-08, XC-10/11/16/19) — one dispatch table.

use std::cell::{Cell, RefCell};
use std::collections::HashMap;
use std::hash::{Hash, Hasher};

use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    static DEDUP: RefCell<HashMap<String, Value>> = RefCell::new(HashMap::new());
    static LINEAGE: RefCell<HashMap<String, Vec<String>>> = RefCell::new(HashMap::new());
    static PRUNE: RefCell<HashMap<String, Value>> = RefCell::new(HashMap::new());
    static DICT: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static MACROS: RefCell<HashMap<String, (String, bool)>> = RefCell::new(HashMap::new());
    static KEYS: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static TX_DEPTH: Cell<i64> = const { Cell::new(0) };
    static TOTAL_LEFT: Cell<Option<i64>> = const { Cell::new(None) };
    static GC: RefCell<HashMap<String, i64>> = RefCell::new(HashMap::new());
    static REPLAY: RefCell<Vec<String>> = RefCell::new(Vec::new());
    static REPLAY_I: Cell<usize> = const { Cell::new(0) };
    static HALF: RefCell<HashMap<String, (f64, f64)>> = RefCell::new(HashMap::new());
    static PAIN: Cell<f64> = const { Cell::new(0.0) };
    static HUNT: Cell<f64> = const { Cell::new(0.0) };
    static SILENCE: Cell<i64> = const { Cell::new(0) };
    static SILENCE_LEFT: Cell<i64> = const { Cell::new(0) };
}

/// Host/kit access to the Lyn `dict_*` store (Zap result grid SSOT).
pub fn dict_get(key: &str) -> Option<String> {
    DICT.with(|d| d.borrow().get(key).cloned())
}

pub fn dict_set(key: &str, val: &str) {
    DICT.with(|d| {
        d.borrow_mut().insert(key.to_string(), val.to_string());
    });
}

pub fn dict_remove_prefix(prefix: &str) {
    DICT.with(|d| {
        d.borrow_mut().retain(|k, _| !k.starts_with(prefix));
    });
}

pub fn reset() {
    DEDUP.with(|x| x.borrow_mut().clear());
    LINEAGE.with(|x| x.borrow_mut().clear());
    PRUNE.with(|x| x.borrow_mut().clear());
    DICT.with(|x| x.borrow_mut().clear());
    MACROS.with(|x| x.borrow_mut().clear());
    KEYS.with(|x| x.borrow_mut().clear());
    TX_DEPTH.set(0);
    TOTAL_LEFT.set(None);
    GC.with(|x| x.borrow_mut().clear());
    REPLAY.with(|x| x.borrow_mut().clear());
    REPLAY_I.set(0);
    HALF.with(|x| x.borrow_mut().clear());
    PAIN.set(0.0);
    HUNT.set(0.0);
    SILENCE.set(0);
    SILENCE_LEFT.set(0);
    crate::batch_xc::reset();
}

fn digest(s: &str) -> String {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    s.hash(&mut h);
    format!("{:016x}", h.finish())
}

pub fn is_batch_builtin(name: &str) -> bool {
    matches!(
        name,
        "canon_hash"
            | "canon_eq"
            | "dedup_put"
            | "dedup_get"
            | "dedup_has"
            | "dedup_len"
            | "lineage_link"
            | "lineage_parents"
            | "lineage_has"
            | "prune_put"
            | "prune_get"
            | "prune_drop"
            | "prune_len"
            | "skill_synth"
            | "dict_set"
            | "dict_get"
            | "dict_has"
            | "dict_len"
            | "sign_key"
            | "sign"
            | "sign_verify"
            | "macro_register"
            | "macro_activate"
            | "macro_active"
            | "macro_body"
            | "tx_begin"
            | "tx_commit"
            | "tx_abort"
            | "tx_depth"
            | "total_set"
            | "total_left"
            | "total_clear"
            | "total_tick"
            | "gc_touch"
            | "gc_sweep"
            | "gc_len"
            | "replay_push"
            | "replay_next"
            | "replay_len"
            | "replay_reset"
            | "sample_bernoulli"
            | "sample_uniform"
            | "half_set"
            | "half_get"
            | "half_decay"
            | "pain_add"
            | "pain_get"
            | "pain_clear"
            | "hunt_add"
            | "hunt_get"
            | "hunt_clear"
            | "silence_arm"
            | "silence_tick"
            | "silence_left"
            | "silence_active"
            | "wrapping_add"
            | "wrapping_sub"
            | "wrapping_mul"
    ) || crate::batch_xc::is_builtin(name)
}

fn arg_str(values: &[Value], i: usize, who: &str) -> Result<String> {
    match values.get(i) {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: format!("{who}: expected Str arg{i}"),
        }),
    }
}

fn arg_int(values: &[Value], i: usize, who: &str) -> Result<i64> {
    match values.get(i) {
        Some(Value::Int(n)) => Ok(*n),
        _ => Err(Error::Runtime {
            message: format!("{who}: expected Int arg{i}"),
        }),
    }
}

fn arg_float(values: &[Value], i: usize, who: &str) -> Result<f64> {
    match values.get(i) {
        Some(Value::Float(f)) => Ok(*f),
        Some(Value::Int(n)) => Ok(*n as f64),
        _ => Err(Error::Runtime {
            message: format!("{who}: expected Float arg{i}"),
        }),
    }
}

fn arg_val(values: &[Value], i: usize, who: &str) -> Result<Value> {
    values.get(i).cloned().ok_or_else(|| Error::Runtime {
        message: format!("{who}: missing arg{i}"),
    })
}

fn some_str(s: String) -> Value {
    let mut f = HashMap::new();
    f.insert("0".into(), Value::Str(s));
    Value::Record {
        name: "Some".into(),
        fields: f,
    }
}

fn none() -> Value {
    Value::Record {
        name: "None".into(),
        fields: HashMap::new(),
    }
}

fn some_val(v: Value) -> Value {
    let mut f = HashMap::new();
    f.insert("0".into(), v);
    Value::Record {
        name: "Some".into(),
        fields: f,
    }
}

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    if crate::batch_xc::is_builtin(name) {
        return crate::batch_xc::dispatch(name, values);
    }
    match name {
        // F-AG-14 / F-HF-06
        "canon_hash" => {
            let v = arg_val(values, 0, name)?;
            Ok(Value::Str(crate::mem::content_hash(&v)))
        }
        // #31: explicit two's-complement wrap for performance code (opt-in
        // counterpart to the default checked E513 arithmetic).
        "wrapping_add" | "wrapping_sub" | "wrapping_mul" => {
            let a = arg_val(values, 0, name)?;
            let b = arg_val(values, 1, name)?;
            let (Value::Int(x), Value::Int(y)) = (a, b) else {
                return Err(Error::Runtime {
                    message: format!("{name}: expected (Int, Int)"),
                });
            };
            Ok(Value::Int(match name {
                "wrapping_add" => x.wrapping_add(y),
                "wrapping_sub" => x.wrapping_sub(y),
                _ => x.wrapping_mul(y),
            }))
        }
        "canon_eq" => {
            let a = arg_val(values, 0, name)?;
            let b = arg_val(values, 1, name)?;
            Ok(Value::Bool(
                crate::mem::content_hash(&a) == crate::mem::content_hash(&b),
            ))
        }
        "dedup_put" => {
            let v = arg_val(values, 0, name)?;
            let h = crate::mem::content_hash(&v);
            DEDUP.with(|d| {
                d.borrow_mut().entry(h.clone()).or_insert(v);
            });
            Ok(Value::Str(h))
        }
        "dedup_get" => {
            let h = arg_str(values, 0, name)?;
            Ok(DEDUP.with(|d| match d.borrow().get(&h) {
                Some(v) => some_val(v.clone()),
                None => none(),
            }))
        }
        "dedup_has" => {
            let h = arg_str(values, 0, name)?;
            Ok(Value::Bool(DEDUP.with(|d| d.borrow().contains_key(&h))))
        }
        "dedup_len" => Ok(Value::Int(DEDUP.with(|d| d.borrow().len() as i64))),

        // F-HF-16
        "lineage_link" => {
            let child = arg_str(values, 0, name)?;
            let parent = arg_str(values, 1, name)?;
            LINEAGE.with(|l| {
                l.borrow_mut()
                    .entry(child)
                    .or_default()
                    .push(parent);
            });
            Ok(Value::Unit)
        }
        "lineage_parents" => {
            let child = arg_str(values, 0, name)?;
            let parents = LINEAGE.with(|l| {
                l.borrow()
                    .get(&child)
                    .cloned()
                    .unwrap_or_default()
                    .into_iter()
                    .map(Value::Str)
                    .collect::<Vec<_>>()
            });
            Ok(Value::List(parents))
        }
        "lineage_has" => {
            let child = arg_str(values, 0, name)?;
            Ok(Value::Bool(LINEAGE.with(|l| l.borrow().contains_key(&child))))
        }

        // F-NS-09
        "prune_put" => {
            let k = arg_str(values, 0, name)?;
            let v = arg_val(values, 1, name)?;
            PRUNE.with(|p| {
                p.borrow_mut().insert(k, v);
            });
            Ok(Value::Unit)
        }
        "prune_get" => {
            let k = arg_str(values, 0, name)?;
            Ok(PRUNE.with(|p| match p.borrow().get(&k) {
                Some(v) => some_val(v.clone()),
                None => none(),
            }))
        }
        "prune_drop" => {
            let k = arg_str(values, 0, name)?;
            PRUNE.with(|p| {
                p.borrow_mut().remove(&k);
            });
            Ok(Value::Unit)
        }
        "prune_len" => Ok(Value::Int(PRUNE.with(|p| p.borrow().len() as i64))),

        // F-PH-01
        "skill_synth" => {
            let name_s = arg_str(values, 0, name)?;
            let body = arg_str(values, 1, name)?;
            let ver = format!("synth-{}", &digest(&body)[..8]);
            crate::skill::register(name_s, ver.clone(), "synth".into())?;
            Ok(Value::Str(ver))
        }

        // F-PH-07 / F-HF-10
        "dict_set" => {
            let k = arg_str(values, 0, name)?;
            let v = arg_str(values, 1, name)?;
            DICT.with(|d| {
                d.borrow_mut().insert(k, v);
            });
            Ok(Value::Unit)
        }
        "dict_get" => {
            let k = arg_str(values, 0, name)?;
            Ok(DICT.with(|d| match d.borrow().get(&k) {
                Some(v) => some_str(v.clone()),
                None => none(),
            }))
        }
        "dict_has" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Bool(DICT.with(|d| d.borrow().contains_key(&k))))
        }
        "dict_len" => Ok(Value::Int(DICT.with(|d| d.borrow().len() as i64))),

        // F-TR-01
        "sign_key" => {
            let id = arg_str(values, 0, name)?;
            let secret = arg_str(values, 1, name)?;
            KEYS.with(|k| {
                k.borrow_mut().insert(id, secret);
            });
            Ok(Value::Unit)
        }
        "sign" => {
            let id = arg_str(values, 0, name)?;
            let msg = arg_str(values, 1, name)?;
            let secret = KEYS.with(|k| {
                k.borrow().get(&id).cloned().ok_or_else(|| Error::Runtime {
                    message: format!("sign: unknown key `{id}`"),
                })
            })?;
            Ok(Value::Str(digest(&format!("{secret}|{msg}"))))
        }
        "sign_verify" => {
            let id = arg_str(values, 0, name)?;
            let msg = arg_str(values, 1, name)?;
            let sig = arg_str(values, 2, name)?;
            let secret = KEYS.with(|k| k.borrow().get(&id).cloned());
            let ok = match secret {
                Some(secret) => digest(&format!("{secret}|{msg}")) == sig,
                None => false,
            };
            Ok(Value::Bool(ok))
        }

        // F-WD-04
        "macro_register" => {
            let n = arg_str(values, 0, name)?;
            let body = arg_str(values, 1, name)?;
            MACROS.with(|m| {
                m.borrow_mut().insert(n, (body, false));
            });
            Ok(Value::Unit)
        }
        "macro_activate" => {
            let n = arg_str(values, 0, name)?;
            MACROS.with(|m| {
                let mut m = m.borrow_mut();
                let Some(e) = m.get_mut(&n) else {
                    return Err(Error::Runtime {
                        message: format!("macro_activate: unknown `{n}`"),
                    });
                };
                e.1 = true;
                Ok(Value::Unit)
            })
        }
        "macro_active" => {
            let n = arg_str(values, 0, name)?;
            Ok(Value::Bool(MACROS.with(|m| {
                m.borrow().get(&n).map(|e| e.1).unwrap_or(false)
            })))
        }
        "macro_body" => {
            let n = arg_str(values, 0, name)?;
            Ok(MACROS.with(|m| match m.borrow().get(&n) {
                Some((b, _)) => some_str(b.clone()),
                None => none(),
            }))
        }

        // F-HF-14
        "tx_begin" => {
            crate::mem::fork_world();
            TX_DEPTH.set(TX_DEPTH.get() + 1);
            Ok(Value::Int(TX_DEPTH.get()))
        }
        "tx_commit" => {
            if TX_DEPTH.get() <= 0 {
                return Err(Error::Runtime {
                    message: "tx_commit: no open tx".into(),
                });
            }
            crate::mem::commit_world()?;
            TX_DEPTH.set(TX_DEPTH.get() - 1);
            Ok(Value::Unit)
        }
        "tx_abort" => {
            if TX_DEPTH.get() <= 0 {
                return Err(Error::Runtime {
                    message: "tx_abort: no open tx".into(),
                });
            }
            crate::mem::abort_world()?;
            TX_DEPTH.set(TX_DEPTH.get() - 1);
            Ok(Value::Unit)
        }
        "tx_depth" => Ok(Value::Int(TX_DEPTH.get())),

        // F-HF-15
        "total_set" => {
            let n = arg_int(values, 0, name)?;
            if n < 0 {
                return Err(Error::Runtime {
                    message: "total_set: n >= 0".into(),
                });
            }
            TOTAL_LEFT.set(Some(n));
            Ok(Value::Unit)
        }
        "total_left" => Ok(Value::Int(TOTAL_LEFT.get().unwrap_or(-1))),
        "total_clear" => {
            TOTAL_LEFT.set(None);
            Ok(Value::Unit)
        }
        "total_tick" => {
            if let Some(left) = TOTAL_LEFT.get() {
                if left <= 0 {
                    return Err(Error::Runtime {
                        message: "E512: TOTAL block exhausted".into(),
                    });
                }
                TOTAL_LEFT.set(Some(left - 1));
            }
            Ok(Value::Unit)
        }

        // F-HF-21
        "gc_touch" => {
            let k = arg_str(values, 0, name)?;
            let util = arg_int(values, 1, name)?;
            GC.with(|g| {
                g.borrow_mut().insert(k, util);
            });
            Ok(Value::Unit)
        }
        "gc_sweep" => {
            let thr = arg_int(values, 0, name)?;
            let removed = GC.with(|g| {
                let mut g = g.borrow_mut();
                let before = g.len();
                g.retain(|_, u| *u >= thr);
                (before - g.len()) as i64
            });
            Ok(Value::Int(removed))
        }
        "gc_len" => Ok(Value::Int(GC.with(|g| g.borrow().len() as i64))),

        // F-HF-22
        "replay_push" => {
            let s = arg_str(values, 0, name)?;
            REPLAY.with(|r| r.borrow_mut().push(s));
            Ok(Value::Unit)
        }
        "replay_next" => Ok(REPLAY.with(|r| {
            let r = r.borrow();
            let i = REPLAY_I.get();
            if i >= r.len() {
                none()
            } else {
                REPLAY_I.set(i + 1);
                some_str(r[i].clone())
            }
        })),
        "replay_len" => Ok(Value::Int(REPLAY.with(|r| r.borrow().len() as i64))),
        "replay_reset" => {
            REPLAY_I.set(0);
            Ok(Value::Unit)
        }

        // F-ML-08
        "sample_bernoulli" => {
            let p = arg_float(values, 0, name)?;
            if !(0.0..=1.0).contains(&p) {
                return Err(Error::Runtime {
                    message: "sample_bernoulli: p in [0,1]".into(),
                });
            }
            crate::resource::entropy_burn("sample_bernoulli")?;
            let u = (crate::screen::random_int(0, 10_000)? as f64) / 10_000.0;
            Ok(Value::Bool(u < p))
        }
        "sample_uniform" => {
            let lo = arg_int(values, 0, name)?;
            let hi = arg_int(values, 1, name)?;
            crate::resource::entropy_burn("sample_uniform")?;
            Ok(Value::Int(crate::screen::random_int(lo, hi)?))
        }

        // F-XC-10
        "half_set" => {
            let k = arg_str(values, 0, name)?;
            let v = arg_float(values, 1, name)?;
            let hl = arg_float(values, 2, name)?;
            HALF.with(|h| {
                h.borrow_mut().insert(k, (v, hl));
            });
            Ok(Value::Unit)
        }
        "half_get" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Float(HALF.with(|h| {
                h.borrow().get(&k).map(|(v, _)| *v).unwrap_or(0.0)
            })))
        }
        "half_decay" => {
            let steps = arg_float(values, 0, name)?;
            HALF.with(|h| {
                for (v, hl) in h.borrow_mut().values_mut() {
                    if *hl > 0.0 {
                        *v *= 0.5_f64.powf(steps / *hl);
                    }
                }
            });
            Ok(Value::Unit)
        }

        // F-XC-11
        "pain_add" => {
            let x = arg_float(values, 0, name)?;
            PAIN.set(PAIN.get() + x);
            Ok(Value::Float(PAIN.get()))
        }
        "pain_get" => Ok(Value::Float(PAIN.get())),
        "pain_clear" => {
            PAIN.set(0.0);
            Ok(Value::Unit)
        }

        // F-XC-16
        "hunt_add" => {
            let x = arg_float(values, 0, name)?;
            HUNT.set(HUNT.get() + x);
            Ok(Value::Float(HUNT.get()))
        }
        "hunt_get" => Ok(Value::Float(HUNT.get())),
        "hunt_clear" => {
            HUNT.set(0.0);
            Ok(Value::Unit)
        }

        // F-XC-19
        "silence_arm" => {
            let n = arg_int(values, 0, name)?;
            SILENCE.set(n);
            SILENCE_LEFT.set(n);
            Ok(Value::Unit)
        }
        "silence_tick" => {
            let left = SILENCE_LEFT.get();
            if left > 0 {
                SILENCE_LEFT.set(left - 1);
            }
            Ok(Value::Int(SILENCE_LEFT.get()))
        }
        "silence_left" => Ok(Value::Int(SILENCE_LEFT.get())),
        "silence_active" => Ok(Value::Bool(SILENCE_LEFT.get() > 0)),

        _ => Err(Error::Runtime {
            message: format!("batch: unknown builtin `{name}`"),
        }),
    }
}

/// Arity + return type for the checker. Arg types are intentionally loose.
pub fn check_ty(name: &str, args: &[crate::ast::Type]) -> Result<Option<crate::ast::Type>> {
    if let Some(ty) = crate::batch_xc::check_ty(name, args)? {
        return Ok(Some(ty));
    }
    use crate::ast::Type;
    if !matches!(
        name,
        "canon_hash"
            | "canon_eq"
            | "dedup_put"
            | "dedup_get"
            | "dedup_has"
            | "dedup_len"
            | "lineage_link"
            | "lineage_parents"
            | "lineage_has"
            | "prune_put"
            | "prune_get"
            | "prune_drop"
            | "prune_len"
            | "skill_synth"
            | "dict_set"
            | "dict_get"
            | "dict_has"
            | "dict_len"
            | "sign_key"
            | "sign"
            | "sign_verify"
            | "macro_register"
            | "macro_activate"
            | "macro_active"
            | "macro_body"
            | "tx_begin"
            | "tx_commit"
            | "tx_abort"
            | "tx_depth"
            | "total_set"
            | "total_left"
            | "total_clear"
            | "total_tick"
            | "gc_touch"
            | "gc_sweep"
            | "gc_len"
            | "replay_push"
            | "replay_next"
            | "replay_len"
            | "replay_reset"
            | "sample_bernoulli"
            | "sample_uniform"
            | "half_set"
            | "half_get"
            | "half_decay"
            | "pain_add"
            | "pain_get"
            | "pain_clear"
            | "hunt_add"
            | "hunt_get"
            | "hunt_clear"
            | "silence_arm"
            | "silence_tick"
            | "silence_left"
            | "silence_active"
            | "wrapping_add"
            | "wrapping_sub"
            | "wrapping_mul"
    ) {
        return Ok(None);
    }
    let opt_int = Type::Named {
        name: "Option".into(),
        args: vec![Type::Int],
    };
    let opt_str = Type::Named {
        name: "Option".into(),
        args: vec![Type::Str],
    };
    let (arity, ret) = match name {
        "canon_hash" | "dedup_put" => (1, Type::Str),
        "canon_eq" => (2, Type::Bool),
        "wrapping_add" | "wrapping_sub" | "wrapping_mul" => (2, Type::Int),
        "dedup_get" | "prune_get" => (1, opt_int),
        "dedup_has" | "lineage_has" | "dict_has" | "macro_active" => (1, Type::Bool),
        "silence_active" => (0, Type::Bool),
        "dedup_len" | "prune_len" | "dict_len" | "tx_depth" | "tx_begin" | "total_left"
        | "gc_len" | "replay_len" | "silence_left" | "silence_tick" => (0, Type::Int),
        "lineage_link" | "prune_put" | "dict_set" | "sign_key" | "macro_register"
        | "gc_touch" => (2, Type::Unit),
        "sign" | "skill_synth" => (2, Type::Str),
        "sample_uniform" => (2, Type::Int),
        "lineage_parents" => (
            1,
            Type::List {
                elem: Box::new(Type::Str),
            },
        ),
        "prune_drop" | "macro_activate" | "total_set" | "replay_push" | "silence_arm"
        | "half_decay" => (1, Type::Unit),
        "gc_sweep" => (1, Type::Int),
        "sample_bernoulli" => (1, Type::Bool),
        "half_get" | "pain_add" | "hunt_add" => (1, Type::Float),
        "dict_get" | "macro_body" => (1, opt_str.clone()),
        "sign_verify" => (3, Type::Bool),
        "half_set" => (3, Type::Unit),
        "tx_commit" | "tx_abort" | "total_clear" | "total_tick" | "replay_reset"
        | "pain_clear" | "hunt_clear" => (0, Type::Unit),
        "pain_get" | "hunt_get" => (0, Type::Float),
        "replay_next" => (0, opt_str),
        _ => return Ok(None),
    };
    if args.len() != arity {
        return Err(Error::Check {
            message: format!("`{name}` expects {arity} arg(s), got {}", args.len()),
        });
    }
    Ok(Some(ret))
}
