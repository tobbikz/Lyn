//! F-NS-06 — multi-agent answer fuse + conflict resolve (subset).

use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

fn field_str(fields: &HashMap<String, Value>, key: &str) -> Result<String> {
    match fields.get(key) {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: format!("fuse: Intent missing Str `{key}`"),
        }),
    }
}

fn field_float(fields: &HashMap<String, Value>, key: &str) -> Result<f64> {
    match fields.get(key) {
        Some(Value::Float(f)) => Ok(*f),
        Some(Value::Int(i)) => Ok(*i as f64),
        _ => Err(Error::Runtime {
            message: format!("fuse: Intent missing Float `{key}`"),
        }),
    }
}

/// Fuse string answers. Modes: `majority` | `first` | `concat`.
pub fn fuse_answers(answers: &[Value], mode: &str) -> Result<Value> {
    let mut strs = Vec::new();
    for a in answers {
        match a {
            Value::Str(s) => strs.push(s.clone()),
            _ => {
                return Err(Error::Runtime {
                    message: "fuse_answers expects List[Str]".into(),
                });
            }
        }
    }
    if strs.is_empty() {
        return Err(Error::Runtime {
            message: "fuse_answers: empty list".into(),
        });
    }
    match mode {
        "first" => Ok(Value::Str(strs[0].clone())),
        "concat" => Ok(Value::Str(strs.join("|"))),
        "majority" => {
            let mut counts: HashMap<String, usize> = HashMap::new();
            for s in &strs {
                *counts.entry(s.clone()).or_insert(0) += 1;
            }
            let mut best = strs[0].clone();
            let mut best_n = 0usize;
            // Stable: first max wins (scan in encounter order).
            for s in &strs {
                let n = *counts.get(s).unwrap_or(&0);
                if n > best_n {
                    best_n = n;
                    best = s.clone();
                }
            }
            Ok(Value::Str(best))
        }
        _ => Err(Error::Runtime {
            message: format!("fuse_answers: unknown mode `{mode}` (majority|first|concat)"),
        }),
    }
}

/// Pick highest-confidence Intent among same `kind`; conflict (mixed kinds) → None.
pub fn fuse_intents(intents: &[Value]) -> Result<Value> {
    if intents.is_empty() {
        return Ok(Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        });
    }
    let mut kind: Option<String> = None;
    let mut best: Option<(f64, Value)> = None;
    for v in intents {
        let Value::Record { name, fields } = v else {
            return Err(Error::Runtime {
                message: "fuse_intents expects List[Intent]".into(),
            });
        };
        if name != "Intent" {
            return Err(Error::Runtime {
                message: "fuse_intents expects List[Intent]".into(),
            });
        }
        let k = field_str(fields, "kind")?;
        match &kind {
            None => kind = Some(k.clone()),
            Some(prev) if prev != &k => {
                return Ok(Value::Record {
                    name: "None".into(),
                    fields: HashMap::new(),
                });
            }
            _ => {}
        }
        let conf = field_float(fields, "confidence")?;
        match &best {
            None => best = Some((conf, v.clone())),
            Some((bc, _)) if conf > *bc => best = Some((conf, v.clone())),
            _ => {}
        }
    }
    let Some((_, win)) = best else {
        return Ok(Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        });
    };
    let mut some = HashMap::new();
    some.insert("0".into(), win);
    Ok(Value::Record {
        name: "Some".into(),
        fields: some,
    })
}
