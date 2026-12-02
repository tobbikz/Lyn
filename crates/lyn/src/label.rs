//! F-HF-23 — information-flow labels PUBLIC / INTERNAL / SECRET.

use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

pub const PUBLIC: &str = "public";
pub const INTERNAL: &str = "internal";
pub const SECRET: &str = "secret";

fn rank(label: &str) -> Option<u8> {
    match label {
        PUBLIC => Some(0),
        INTERNAL => Some(1),
        SECRET => Some(2),
        _ => None,
    }
}

pub fn make(label: String, payload: Value) -> Result<Value> {
    if rank(&label).is_none() {
        return Err(Error::Runtime {
            message: format!("label: unknown `{label}` (public|internal|secret)"),
        });
    }
    let mut fields = HashMap::new();
    fields.insert("label".into(), Value::Str(label));
    fields.insert("value".into(), payload);
    Ok(Value::Record {
        name: "Labeled".into(),
        fields,
    })
}

pub fn of(v: &Value) -> Result<String> {
    let Value::Record { name, fields } = v else {
        return Err(Error::Runtime {
            message: "label_of expects Labeled".into(),
        });
    };
    if name != "Labeled" {
        return Err(Error::Runtime {
            message: "label_of expects Labeled".into(),
        });
    }
    match fields.get("label") {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: "Labeled missing label".into(),
        }),
    }
}

pub fn unwrap(v: &Value) -> Result<Value> {
    let Value::Record { name, fields } = v else {
        return Err(Error::Runtime {
            message: "label_unwrap expects Labeled".into(),
        });
    };
    if name != "Labeled" {
        return Err(Error::Runtime {
            message: "label_unwrap expects Labeled".into(),
        });
    }
    fields.get("value").cloned().ok_or_else(|| Error::Runtime {
        message: "Labeled missing value".into(),
    })
}

/// Allow flow from `src` into `dst` slot iff src rank <= dst rank (no secret→public).
pub fn flows(src: &str, dst: &str) -> Result<bool> {
    let a = rank(src).ok_or_else(|| Error::Runtime {
        message: format!("label_flows: unknown src `{src}`"),
    })?;
    let b = rank(dst).ok_or_else(|| Error::Runtime {
        message: format!("label_flows: unknown dst `{dst}`"),
    })?;
    Ok(a <= b)
}

pub fn ok(v: &Value) -> bool {
    of(v).ok().and_then(|l| rank(&l)).is_some() && unwrap(v).is_ok()
}
