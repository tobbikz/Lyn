//! F-AG-09 — provenance on data / decisions.

use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

pub const PROVENANCE_SCHEMA_VERSION: u32 = 1;

fn field_str(fields: &HashMap<String, Value>, key: &str) -> Result<String> {
    match fields.get(key) {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: format!("Provenance missing Str `{key}`"),
        }),
    }
}

fn field_int(fields: &HashMap<String, Value>, key: &str) -> Result<i64> {
    match fields.get(key) {
        Some(Value::Int(n)) => Ok(*n),
        _ => Err(Error::Runtime {
            message: format!("Provenance missing Int `{key}`"),
        }),
    }
}

pub fn make(source: String, agent: String, reason: String, parent: String, step: i64) -> Value {
    let mut fields = HashMap::new();
    fields.insert("source".into(), Value::Str(source));
    fields.insert("agent".into(), Value::Str(agent));
    fields.insert("reason".into(), Value::Str(reason));
    fields.insert("parent".into(), Value::Str(parent));
    fields.insert("step".into(), Value::Int(step));
    Value::Record {
        name: "Provenance".into(),
        fields,
    }
}

pub fn schema_ok(v: &Value) -> bool {
    let Value::Record { name, fields } = v else {
        return false;
    };
    if name != "Provenance" {
        return false;
    }
    let Ok(source) = field_str(fields, "source") else {
        return false;
    };
    if source.is_empty() {
        return false;
    }
    let Ok(agent) = field_str(fields, "agent") else {
        return false;
    };
    if agent.is_empty() {
        return false;
    }
    field_str(fields, "reason").is_ok()
        && field_str(fields, "parent").is_ok()
        && matches!(field_int(fields, "step"), Ok(n) if n >= 0)
}

/// Build a stamp; invalid shapes still construct so `provenance_ok` can reject.
pub fn create(source: String, agent: String, reason: String, parent: String, step: i64) -> Result<Value> {
    Ok(make(source, agent, reason, parent, step))
}

pub fn hash(v: &Value) -> Result<String> {
    if !schema_ok(v) {
        return Err(Error::Runtime {
            message: "provenance_hash: schema check failed".into(),
        });
    }
    Ok(crate::mem::content_hash(v))
}

/// Child stamp: parent hash + step+1.
pub fn extend(parent: &Value, source: String, agent: String, reason: String) -> Result<Value> {
    if !schema_ok(parent) {
        return Err(Error::Runtime {
            message: "provenance_extend: parent fails schema".into(),
        });
    }
    let Value::Record { fields, .. } = parent else {
        unreachable!();
    };
    let step = field_int(fields, "step")? + 1;
    let parent_hash = hash(parent)?;
    create(source, agent, reason, parent_hash, step)
}

pub fn to_wire(v: &Value) -> Result<String> {
    if !schema_ok(v) {
        return Err(Error::Runtime {
            message: "provenance_wire: schema check failed".into(),
        });
    }
    let Value::Record { fields, .. } = v else {
        unreachable!();
    };
    let obj = serde_json::json!({
        "lyn_provenance": PROVENANCE_SCHEMA_VERSION,
        "source": field_str(fields, "source")?,
        "agent": field_str(fields, "agent")?,
        "reason": field_str(fields, "reason")?,
        "parent": field_str(fields, "parent")?,
        "step": field_int(fields, "step")?,
    });
    Ok(obj.to_string())
}

pub fn from_wire(s: &str) -> Result<Value> {
    let v: serde_json::Value = serde_json::from_str(s).map_err(|e| Error::Runtime {
        message: format!("provenance_parse: invalid JSON: {e}"),
    })?;
    let obj = v.as_object().ok_or_else(|| Error::Runtime {
        message: "provenance_parse: expected JSON object".into(),
    })?;
    let ver = obj
        .get("lyn_provenance")
        .and_then(|x| x.as_u64())
        .ok_or_else(|| Error::Runtime {
            message: "provenance_parse: missing lyn_provenance version".into(),
        })?;
    if ver != PROVENANCE_SCHEMA_VERSION as u64 {
        return Err(Error::Runtime {
            message: format!(
                "provenance_parse: unsupported lyn_provenance={ver} (want {PROVENANCE_SCHEMA_VERSION})"
            ),
        });
    }
    let get_s = |k: &str| -> String {
        obj.get(k)
            .and_then(|x| x.as_str())
            .unwrap_or("")
            .to_string()
    };
    let step = obj
        .get("step")
        .and_then(|x| x.as_i64())
        .unwrap_or(-1);
    let p = make(
        get_s("source"),
        get_s("agent"),
        get_s("reason"),
        get_s("parent"),
        step,
    );
    if !schema_ok(&p) {
        return Err(Error::Runtime {
            message: "provenance_parse: schema check failed".into(),
        });
    }
    Ok(p)
}
