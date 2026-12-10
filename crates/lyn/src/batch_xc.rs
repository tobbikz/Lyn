//! Wave-2 experimental / HF subsets (F-XC-01..09,12-15,17-18,20-28 + HF-12/13/17/18 + PH-11 + NS-07).

use std::cell::{Cell, RefCell};
use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    static FORGET: RefCell<HashMap<String, i64>> = RefCell::new(HashMap::new());
    static RESONANCE: RefCell<HashMap<String, f64>> = RefCell::new(HashMap::new());
    static INTERFERE: RefCell<Vec<(String, f64)>> = RefCell::new(Vec::new());
    static DREAM: Cell<i64> = const { Cell::new(0) };
    static MINDS: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static PARASITE: RefCell<HashMap<String, f64>> = RefCell::new(HashMap::new());
    static PROMISE: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static HALLUC: RefCell<HashMap<String, bool>> = RefCell::new(HashMap::new());
    static DILATION: Cell<f64> = const { Cell::new(1.0) };
    static ADVOCATE: RefCell<Option<String>> = RefCell::new(None);
    static CALCIFY: RefCell<HashMap<String, i64>> = RefCell::new(HashMap::new());
    static SHAPE: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static LENS: RefCell<Vec<String>> = RefCell::new(Vec::new());
    static REGRET: RefCell<Vec<String>> = RefCell::new(Vec::new());
    static PARADOX: RefCell<HashMap<String, Vec<String>>> = RefCell::new(HashMap::new());
    static ADRENALINE: Cell<f64> = const { Cell::new(0.0) };
    static FRACTAL: Cell<i64> = const { Cell::new(0) };
    static FASTING: Cell<bool> = const { Cell::new(false) };
    static REFLEX: RefCell<Option<String>> = RefCell::new(None);
    static DREAM_WALL: RefCell<HashMap<String, bool>> = RefCell::new(HashMap::new());
    static DISSENT: RefCell<Vec<String>> = RefCell::new(Vec::new());
    static METABOLIC: RefCell<String> = RefCell::new("normal".into());
    static INTERRUPT: RefCell<Vec<(i64, String)>> = RefCell::new(Vec::new());
    static PROPTEST: RefCell<HashMap<String, i64>> = RefCell::new(HashMap::new());
    static SCHEMA: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static LOCALITY: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static STREAM: RefCell<HashMap<String, Vec<Value>>> = RefCell::new(HashMap::new());
    static LATENT: RefCell<HashMap<String, Value>> = RefCell::new(HashMap::new());
    static GRAFT: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    FORGET.with(|x| x.borrow_mut().clear());
    RESONANCE.with(|x| x.borrow_mut().clear());
    INTERFERE.with(|x| x.borrow_mut().clear());
    DREAM.set(0);
    MINDS.with(|x| x.borrow_mut().clear());
    PARASITE.with(|x| x.borrow_mut().clear());
    PROMISE.with(|x| x.borrow_mut().clear());
    HALLUC.with(|x| x.borrow_mut().clear());
    DILATION.set(1.0);
    ADVOCATE.with(|x| *x.borrow_mut() = None);
    CALCIFY.with(|x| x.borrow_mut().clear());
    SHAPE.with(|x| x.borrow_mut().clear());
    LENS.with(|x| x.borrow_mut().clear());
    REGRET.with(|x| x.borrow_mut().clear());
    PARADOX.with(|x| x.borrow_mut().clear());
    ADRENALINE.set(0.0);
    FRACTAL.set(0);
    FASTING.set(false);
    REFLEX.with(|x| *x.borrow_mut() = None);
    DREAM_WALL.with(|x| x.borrow_mut().clear());
    DISSENT.with(|x| x.borrow_mut().clear());
    METABOLIC.with(|x| *x.borrow_mut() = "normal".into());
    INTERRUPT.with(|x| x.borrow_mut().clear());
    PROPTEST.with(|x| x.borrow_mut().clear());
    SCHEMA.with(|x| x.borrow_mut().clear());
    LOCALITY.with(|x| x.borrow_mut().clear());
    STREAM.with(|x| x.borrow_mut().clear());
    LATENT.with(|x| x.borrow_mut().clear());
    GRAFT.with(|x| x.borrow_mut().clear());
}

/// #466 — names in this family that mutate hidden global XC state
/// (thread-local kernel world). The checker requires effect `xc` for them,
/// so a pure `>U` fn genuinely cannot mutate the XC world. Derived from
/// `dispatch`: every arm that writes a thread-local static.
pub fn is_mutator(name: &str) -> bool {
    matches!(
        name,
        "graft_set"
            | "forget_after"
            | "forget_tick"
            | "resonate_set"
            | "resonate_couple"
            | "interfere_push"
            | "idle_dream"
            | "merge_mind"
            | "parasite_set"
            | "future_promise"
            | "future_claim"
            | "hallucinate_branch"
            | "hallucinate_verify"
            | "time_dilation_set"
            | "devil_advocate"
            | "calcify_hit"
            | "shape_cast"
            | "lens_push"
            | "lens_pop"
            | "regret_push"
            | "paradox_set"
            | "paradox_collapse"
            | "adrenaline_set"
            | "fractal_set"
            | "attention_fast"
            | "reflex_arm"
            | "reflex_clear"
            | "dream_wall"
            | "dissent_push"
            | "metabolic_set"
            | "interrupt_push"
            | "interrupt_pop"
            | "proptest_seed"
            | "schema_put"
            | "locality_set"
            | "stream_push"
            | "stream_take"
            | "latent_put"
    )
}

pub fn is_builtin(name: &str) -> bool {
    matches!(
        name,
        "graft_set"
            | "graft_get"
            | "forget_after"
            | "forget_tick"
            | "forget_has"
            | "resonate_set"
            | "resonate_get"
            | "resonate_couple"
            | "interfere_push"
            | "interfere_resolve"
            | "interfere_len"
            | "idle_dream"
            | "idle_dream_get"
            | "merge_mind"
            | "merge_minds_get"
            | "merge_minds_has"
            | "parasite_set"
            | "parasite_trip"
            | "future_promise"
            | "future_claim"
            | "future_has"
            | "hallucinate_branch"
            | "hallucinate_verify"
            | "hallucinate_ok"
            | "time_dilation_set"
            | "time_dilation_get"
            | "devil_advocate"
            | "devil_advocate_get"
            | "calcify_hit"
            | "calcify_count"
            | "calcify_ready"
            | "shape_cast"
            | "shape_of"
            | "lens_push"
            | "lens_pop"
            | "lens_current"
            | "regret_push"
            | "regret_last"
            | "regret_len"
            | "paradox_set"
            | "paradox_collapse"
            | "paradox_has"
            | "adrenaline_set"
            | "adrenaline_get"
            | "fractal_set"
            | "fractal_get"
            | "attention_fast"
            | "attention_fast_get"
            | "reflex_arm"
            | "reflex_fire"
            | "reflex_clear"
            | "scar_share"
            | "dream_wall"
            | "dream_ok"
            | "dissent_push"
            | "dissent_quorum"
            | "dissent_len"
            | "metabolic_set"
            | "metabolic_get"
            | "interrupt_push"
            | "interrupt_pop"
            | "interrupt_len"
            | "proptest_seed"
            | "proptest_count"
            | "schema_put"
            | "schema_get"
            | "schema_has"
            | "locality_set"
            | "locality_get"
            | "stream_push"
            | "stream_len"
            | "stream_take"
            | "latent_put"
            | "latent_get"
            | "latent_has"
    )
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

fn some_val(v: Value) -> Value {
    let mut f = HashMap::new();
    f.insert("0".into(), v);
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

pub fn dispatch(name: &str, values: &[Value]) -> Result<Value> {
    match name {
        // F-XC-01
        "graft_set" => {
            let id = arg_str(values, 0, name)?;
            let adapter = arg_str(values, 1, name)?;
            GRAFT.with(|g| {
                g.borrow_mut().insert(id, adapter);
            });
            Ok(Value::Unit)
        }
        "graft_get" => {
            let id = arg_str(values, 0, name)?;
            Ok(GRAFT.with(|g| match g.borrow().get(&id) {
                Some(a) => some_str(a.clone()),
                None => none(),
            }))
        }

        // F-XC-02
        "forget_after" => {
            let k = arg_str(values, 0, name)?;
            let n = arg_int(values, 1, name)?;
            FORGET.with(|f| {
                f.borrow_mut().insert(k, n);
            });
            Ok(Value::Unit)
        }
        "forget_tick" => {
            FORGET.with(|f| {
                let mut f = f.borrow_mut();
                let keys: Vec<_> = f.keys().cloned().collect();
                for k in keys {
                    if let Some(left) = f.get_mut(&k) {
                        *left -= 1;
                        if *left <= 0 {
                            f.remove(&k);
                        }
                    }
                }
            });
            Ok(Value::Unit)
        }
        "forget_has" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Bool(FORGET.with(|f| f.borrow().contains_key(&k))))
        }

        // F-XC-03
        "resonate_set" => {
            let k = arg_str(values, 0, name)?;
            let v = arg_float(values, 1, name)?;
            RESONANCE.with(|r| {
                r.borrow_mut().insert(k, v);
            });
            Ok(Value::Unit)
        }
        "resonate_get" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Float(RESONANCE.with(|r| {
                r.borrow().get(&k).copied().unwrap_or(0.0)
            })))
        }
        "resonate_couple" => {
            let a = arg_str(values, 0, name)?;
            let b = arg_str(values, 1, name)?;
            RESONANCE.with(|r| {
                let mut r = r.borrow_mut();
                let va = r.get(&a).copied().unwrap_or(0.0);
                let vb = r.get(&b).copied().unwrap_or(0.0);
                let mid = (va + vb) / 2.0;
                r.insert(a, mid);
                r.insert(b, mid);
            });
            Ok(Value::Unit)
        }

        // F-XC-04
        "interfere_push" => {
            let id = arg_str(values, 0, name)?;
            let amp = arg_float(values, 1, name)?;
            INTERFERE.with(|i| i.borrow_mut().push((id, amp)));
            Ok(Value::Unit)
        }
        "interfere_resolve" => {
            let winner = INTERFERE.with(|i| {
                let i = i.borrow();
                i.iter()
                    .max_by(|a, b| a.1.partial_cmp(&b.1).unwrap_or(std::cmp::Ordering::Equal))
                    .map(|(id, _)| id.clone())
            });
            Ok(match winner {
                Some(id) => some_str(id),
                None => none(),
            })
        }
        "interfere_len" => Ok(Value::Int(INTERFERE.with(|i| i.borrow().len() as i64))),

        // F-XC-05
        "idle_dream" => {
            let n = arg_int(values, 0, name)?;
            DREAM.set(DREAM.get() + n);
            Ok(Value::Int(DREAM.get()))
        }
        "idle_dream_get" => Ok(Value::Int(DREAM.get())),

        // F-XC-06
        "merge_mind" => {
            let id = arg_str(values, 0, name)?;
            let skill = arg_str(values, 1, name)?;
            MINDS.with(|m| {
                m.borrow_mut().insert(id, skill);
            });
            Ok(Value::Unit)
        }
        "merge_minds_get" => {
            let id = arg_str(values, 0, name)?;
            Ok(MINDS.with(|m| match m.borrow().get(&id) {
                Some(s) => some_str(s.clone()),
                None => none(),
            }))
        }
        "merge_minds_has" => {
            let id = arg_str(values, 0, name)?;
            Ok(Value::Bool(MINDS.with(|m| m.borrow().contains_key(&id))))
        }

        // F-XC-07
        "parasite_set" => {
            let id = arg_str(values, 0, name)?;
            let thr = arg_float(values, 1, name)?;
            PARASITE.with(|p| {
                p.borrow_mut().insert(id, thr);
            });
            Ok(Value::Unit)
        }
        "parasite_trip" => {
            let id = arg_str(values, 0, name)?;
            let conf = arg_float(values, 1, name)?;
            let thr = PARASITE.with(|p| p.borrow().get(&id).copied());
            Ok(Value::Bool(match thr {
                Some(t) => conf >= t,
                None => false,
            }))
        }

        // F-XC-08
        "future_promise" => {
            let id = arg_str(values, 0, name)?;
            let body = arg_str(values, 1, name)?;
            PROMISE.with(|p| {
                p.borrow_mut().insert(id, body);
            });
            Ok(Value::Unit)
        }
        "future_claim" => {
            let id = arg_str(values, 0, name)?;
            Ok(PROMISE.with(|p| match p.borrow_mut().remove(&id) {
                Some(b) => some_str(b),
                None => none(),
            }))
        }
        "future_has" => {
            let id = arg_str(values, 0, name)?;
            Ok(Value::Bool(PROMISE.with(|p| p.borrow().contains_key(&id))))
        }

        // F-XC-09
        "hallucinate_branch" => {
            let id = arg_str(values, 0, name)?;
            HALLUC.with(|h| {
                h.borrow_mut().insert(id, false);
            });
            Ok(Value::Unit)
        }
        "hallucinate_verify" => {
            let id = arg_str(values, 0, name)?;
            let ok = matches!(values.get(1), Some(Value::Bool(true)));
            HALLUC.with(|h| {
                if let Some(e) = h.borrow_mut().get_mut(&id) {
                    *e = ok;
                }
            });
            Ok(Value::Unit)
        }
        "hallucinate_ok" => {
            let id = arg_str(values, 0, name)?;
            Ok(Value::Bool(HALLUC.with(|h| {
                h.borrow().get(&id).copied().unwrap_or(false)
            })))
        }

        // F-XC-12
        "time_dilation_set" => {
            let x = arg_float(values, 0, name)?;
            if x <= 0.0 {
                return Err(Error::Runtime {
                    message: "time_dilation_set: factor > 0".into(),
                });
            }
            DILATION.set(x);
            Ok(Value::Unit)
        }
        "time_dilation_get" => Ok(Value::Float(DILATION.get())),

        // F-XC-13
        "devil_advocate" => {
            let s = arg_str(values, 0, name)?;
            ADVOCATE.with(|a| *a.borrow_mut() = Some(s));
            Ok(Value::Unit)
        }
        "devil_advocate_get" => Ok(ADVOCATE.with(|a| match a.borrow().as_ref() {
            Some(s) => some_str(s.clone()),
            None => none(),
        })),

        // F-XC-14
        "calcify_hit" => {
            let k = arg_str(values, 0, name)?;
            CALCIFY.with(|c| {
                *c.borrow_mut().entry(k).or_insert(0) += 1;
            });
            Ok(Value::Unit)
        }
        "calcify_count" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Int(CALCIFY.with(|c| {
                c.borrow().get(&k).copied().unwrap_or(0)
            })))
        }
        "calcify_ready" => {
            let k = arg_str(values, 0, name)?;
            let thr = arg_int(values, 1, name)?;
            Ok(Value::Bool(CALCIFY.with(|c| {
                c.borrow().get(&k).copied().unwrap_or(0) >= thr
            })))
        }

        // F-XC-15
        "shape_cast" => {
            let id = arg_str(values, 0, name)?;
            let shape = arg_str(values, 1, name)?;
            SHAPE.with(|s| {
                s.borrow_mut().insert(id, shape);
            });
            Ok(Value::Unit)
        }
        "shape_of" => {
            let id = arg_str(values, 0, name)?;
            Ok(SHAPE.with(|s| match s.borrow().get(&id) {
                Some(sh) => some_str(sh.clone()),
                None => none(),
            }))
        }

        // F-XC-17
        "lens_push" => {
            let l = arg_str(values, 0, name)?;
            LENS.with(|x| x.borrow_mut().push(l));
            Ok(Value::Unit)
        }
        "lens_pop" => Ok(LENS.with(|x| match x.borrow_mut().pop() {
            Some(l) => some_str(l),
            None => none(),
        })),
        "lens_current" => Ok(LENS.with(|x| match x.borrow().last() {
            Some(l) => some_str(l.clone()),
            None => none(),
        })),

        // F-XC-18
        "regret_push" => {
            let s = arg_str(values, 0, name)?;
            REGRET.with(|r| r.borrow_mut().push(s));
            Ok(Value::Unit)
        }
        "regret_last" => Ok(REGRET.with(|r| match r.borrow().last() {
            Some(s) => some_str(s.clone()),
            None => none(),
        })),
        "regret_len" => Ok(Value::Int(REGRET.with(|r| r.borrow().len() as i64))),

        // F-XC-20
        "paradox_set" => {
            let id = arg_str(values, 0, name)?;
            let a = arg_str(values, 1, name)?;
            let b = arg_str(values, 2, name)?;
            PARADOX.with(|p| {
                p.borrow_mut().insert(id, vec![a, b]);
            });
            Ok(Value::Unit)
        }
        "paradox_collapse" => {
            let id = arg_str(values, 0, name)?;
            let pick = arg_int(values, 1, name)?;
            Ok(PARADOX.with(|p| match p.borrow_mut().remove(&id) {
                Some(vs) if pick >= 0 && (pick as usize) < vs.len() => {
                    some_str(vs[pick as usize].clone())
                }
                _ => none(),
            }))
        }
        "paradox_has" => {
            let id = arg_str(values, 0, name)?;
            Ok(Value::Bool(PARADOX.with(|p| p.borrow().contains_key(&id))))
        }

        // F-XC-21
        "adrenaline_set" => {
            ADRENALINE.set(arg_float(values, 0, name)?);
            Ok(Value::Unit)
        }
        "adrenaline_get" => Ok(Value::Float(ADRENALINE.get())),

        // F-XC-22
        "fractal_set" => {
            FRACTAL.set(arg_int(values, 0, name)?);
            Ok(Value::Unit)
        }
        "fractal_get" => Ok(Value::Int(FRACTAL.get())),

        // F-XC-23
        "attention_fast" => {
            let on = matches!(values.first(), Some(Value::Bool(true)));
            FASTING.set(on);
            Ok(Value::Unit)
        }
        "attention_fast_get" => Ok(Value::Bool(FASTING.get())),

        // F-XC-24
        "reflex_arm" => {
            let s = arg_str(values, 0, name)?;
            REFLEX.with(|r| *r.borrow_mut() = Some(s));
            Ok(Value::Unit)
        }
        "reflex_fire" => Ok(REFLEX.with(|r| match r.borrow().as_ref() {
            Some(s) => some_str(s.clone()),
            None => none(),
        })),
        "reflex_clear" => {
            REFLEX.with(|r| *r.borrow_mut() = None);
            Ok(Value::Unit)
        }

        // F-XC-25
        "scar_share" => {
            let path = arg_str(values, 0, name)?;
            let reason = arg_str(values, 1, name)?;
            crate::scar::record(path.clone(), reason.clone())?;
            Ok(Value::Str(format!("{path}|{reason}")))
        }

        // F-XC-26
        "dream_wall" => {
            let id = arg_str(values, 0, name)?;
            let hard = matches!(values.get(1), Some(Value::Bool(true)));
            DREAM_WALL.with(|d| {
                d.borrow_mut().insert(id, hard);
            });
            Ok(Value::Unit)
        }
        "dream_ok" => {
            let id = arg_str(values, 0, name)?;
            // hard wall → reject; soft/missing → ok
            Ok(Value::Bool(DREAM_WALL.with(|d| {
                !d.borrow().get(&id).copied().unwrap_or(false)
            })))
        }

        // F-XC-27
        "dissent_push" => {
            let s = arg_str(values, 0, name)?;
            DISSENT.with(|d| d.borrow_mut().push(s));
            Ok(Value::Unit)
        }
        "dissent_quorum" => {
            // need ≥2 distinct alts to pass
            let ok = DISSENT.with(|d| {
                let d = d.borrow();
                let mut u = d.clone();
                u.sort();
                u.dedup();
                u.len() >= 2
            });
            Ok(Value::Bool(ok))
        }
        "dissent_len" => Ok(Value::Int(DISSENT.with(|d| d.borrow().len() as i64))),

        // F-XC-28
        "metabolic_set" => {
            let m = arg_str(values, 0, name)?;
            METABOLIC.with(|x| *x.borrow_mut() = m);
            Ok(Value::Unit)
        }
        "metabolic_get" => Ok(Value::Str(METABOLIC.with(|x| x.borrow().clone()))),

        // F-HF-12
        "interrupt_push" => {
            let prio = arg_int(values, 0, name)?;
            let msg = arg_str(values, 1, name)?;
            INTERRUPT.with(|i| i.borrow_mut().push((prio, msg)));
            Ok(Value::Unit)
        }
        "interrupt_pop" => Ok(INTERRUPT.with(|i| {
            let mut i = i.borrow_mut();
            if i.is_empty() {
                return none();
            }
            let best = i
                .iter()
                .enumerate()
                .max_by_key(|(_, (p, _))| *p)
                .map(|(idx, _)| idx)
                .unwrap();
            let (_, msg) = i.remove(best);
            some_str(msg)
        })),
        "interrupt_len" => Ok(Value::Int(INTERRUPT.with(|i| i.borrow().len() as i64))),

        // F-HF-13
        "proptest_seed" => {
            let skill = arg_str(values, 0, name)?;
            let n = arg_int(values, 1, name)?;
            PROPTEST.with(|p| {
                p.borrow_mut().insert(skill, n);
            });
            Ok(Value::Unit)
        }
        "proptest_count" => {
            let skill = arg_str(values, 0, name)?;
            Ok(Value::Int(PROPTEST.with(|p| {
                p.borrow().get(&skill).copied().unwrap_or(0)
            })))
        }

        // F-HF-17
        "schema_put" => {
            let ver = arg_str(values, 0, name)?;
            let proj = arg_str(values, 1, name)?;
            SCHEMA.with(|s| {
                s.borrow_mut().insert(ver, proj);
            });
            Ok(Value::Unit)
        }
        "schema_get" => {
            let ver = arg_str(values, 0, name)?;
            Ok(SCHEMA.with(|s| match s.borrow().get(&ver) {
                Some(p) => some_str(p.clone()),
                None => none(),
            }))
        }
        "schema_has" => {
            let ver = arg_str(values, 0, name)?;
            Ok(Value::Bool(SCHEMA.with(|s| s.borrow().contains_key(&ver))))
        }

        // F-HF-18
        "locality_set" => {
            let agent = arg_str(values, 0, name)?;
            let node = arg_str(values, 1, name)?;
            LOCALITY.with(|l| {
                l.borrow_mut().insert(agent, node);
            });
            Ok(Value::Unit)
        }
        "locality_get" => {
            let agent = arg_str(values, 0, name)?;
            Ok(LOCALITY.with(|l| match l.borrow().get(&agent) {
                Some(n) => some_str(n.clone()),
                None => none(),
            }))
        }

        // F-PH-11
        "stream_push" => {
            let id = arg_str(values, 0, name)?;
            let v = arg_val(values, 1, name)?;
            STREAM.with(|s| {
                s.borrow_mut().entry(id).or_default().push(v);
            });
            Ok(Value::Unit)
        }
        "stream_len" => {
            let id = arg_str(values, 0, name)?;
            Ok(Value::Int(STREAM.with(|s| {
                s.borrow().get(&id).map(|v| v.len() as i64).unwrap_or(0)
            })))
        }
        "stream_take" => {
            let id = arg_str(values, 0, name)?;
            Ok(STREAM.with(|s| match s.borrow_mut().get_mut(&id) {
                Some(v) if !v.is_empty() => some_val(v.remove(0)),
                _ => none(),
            }))
        }

        // F-NS-07
        "latent_put" => {
            let k = arg_str(values, 0, name)?;
            let v = arg_val(values, 1, name)?;
            LATENT.with(|l| {
                l.borrow_mut().insert(k, v);
            });
            Ok(Value::Unit)
        }
        "latent_get" => {
            let k = arg_str(values, 0, name)?;
            Ok(LATENT.with(|l| match l.borrow().get(&k) {
                Some(v) => some_val(v.clone()),
                None => none(),
            }))
        }
        "latent_has" => {
            let k = arg_str(values, 0, name)?;
            Ok(Value::Bool(LATENT.with(|l| l.borrow().contains_key(&k))))
        }

        _ => Err(Error::Runtime {
            message: format!("batch_xc: unknown `{name}`"),
        }),
    }
}

pub fn check_ty(name: &str, args: &[crate::ast::Type]) -> Result<Option<crate::ast::Type>> {
    use crate::ast::Type;
    if !is_builtin(name) {
        return Ok(None);
    }
    let opt_str = || Type::Named {
        name: "Option".into(),
        args: vec![Type::Str],
    };
    let opt_int = || Type::Named {
        name: "Option".into(),
        args: vec![Type::Int],
    };
    let (arity, ret) = match name {
        "graft_set" | "forget_after" | "resonate_set" | "resonate_couple" | "interfere_push"
        | "merge_mind" | "parasite_set" | "future_promise" | "hallucinate_verify"
        | "calcify_ready" | "shape_cast" | "scar_share" | "dream_wall" | "interrupt_push"
        | "proptest_seed" | "schema_put" | "locality_set" | "stream_push" | "latent_put"
        | "parasite_trip" => (
            2,
            if name == "parasite_trip" || name == "calcify_ready" {
                Type::Bool
            } else if name == "scar_share" {
                Type::Str
            } else {
                Type::Unit
            },
        ),
        "paradox_collapse" => (2, opt_str()),
        "paradox_set" => (3, Type::Unit),
        "graft_get" | "merge_minds_get" | "future_claim" | "shape_of" | "schema_get"
        | "locality_get" | "forget_has" | "merge_minds_has" | "future_has" | "hallucinate_ok"
        | "paradox_has" | "schema_has" | "latent_has" | "dream_ok" | "resonate_get"
        | "idle_dream" | "time_dilation_set" | "devil_advocate" | "lens_push" | "regret_push"
        | "adrenaline_set" | "fractal_set" | "attention_fast" | "reflex_arm" | "dissent_push"
        | "metabolic_set" | "hallucinate_branch" | "calcify_hit" | "calcify_count"
        | "stream_len" | "stream_take" | "latent_get" | "proptest_count" => {
            let ret = match name {
                "graft_get" | "merge_minds_get" | "future_claim" | "shape_of" | "schema_get"
                | "locality_get" => opt_str(),
                "forget_has" | "merge_minds_has" | "future_has" | "hallucinate_ok"
                | "paradox_has" | "schema_has" | "latent_has" | "dream_ok" => Type::Bool,
                "resonate_get" => Type::Float,
                "idle_dream" | "calcify_count" | "stream_len" | "proptest_count" => Type::Int,
                "stream_take" | "latent_get" => opt_int(),
                _ => Type::Unit,
            };
            (1, ret)
        }
        "devil_advocate_get" | "lens_current" | "regret_last" | "reflex_fire"
        | "interfere_resolve" | "lens_pop" | "interrupt_pop" => (0, opt_str()),
        "forget_tick" | "reflex_clear" => (0, Type::Unit),
        "time_dilation_get" | "adrenaline_get" => (0, Type::Float),
        "interfere_len" | "idle_dream_get" | "regret_len" | "dissent_len" | "interrupt_len"
        | "fractal_get" => (0, Type::Int),
        "attention_fast_get" | "dissent_quorum" => (0, Type::Bool),
        "metabolic_get" => (0, Type::Str),
        _ => return Ok(None),
    };
    if args.len() != arity {
        return Err(Error::Check {
            message: format!("`{name}` expects {arity} arg(s), got {}", args.len()),
        });
    }
    Ok(Some(ret))
}
