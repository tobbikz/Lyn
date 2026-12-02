//! F-AG-08 — negotiation / handshake primitives.

use std::collections::{HashMap, HashSet};

use crate::error::{Error, Result};
use crate::eval::Value;

pub const HANDSHAKE_SCHEMA_VERSION: u32 = 1;

fn field_str(fields: &HashMap<String, Value>, key: &str) -> Result<String> {
    match fields.get(key) {
        Some(Value::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: format!("Handshake missing Str `{key}`"),
        }),
    }
}

pub fn make(
    phase: String,
    from: String,
    to: String,
    caps: String,
    nonce: String,
    note: String,
) -> Value {
    let mut fields = HashMap::new();
    fields.insert("phase".into(), Value::Str(phase));
    fields.insert("from".into(), Value::Str(from));
    fields.insert("to".into(), Value::Str(to));
    fields.insert("caps".into(), Value::Str(caps));
    fields.insert("nonce".into(), Value::Str(nonce));
    fields.insert("note".into(), Value::Str(note));
    Value::Record {
        name: "Handshake".into(),
        fields,
    }
}

pub fn schema_ok(v: &Value) -> bool {
    let Value::Record { name, fields } = v else {
        return false;
    };
    if name != "Handshake" {
        return false;
    }
    let Ok(phase) = field_str(fields, "phase") else {
        return false;
    };
    if !matches!(phase.as_str(), "hello" | "ack" | "nack") {
        return false;
    }
    let Ok(from) = field_str(fields, "from") else {
        return false;
    };
    if from.is_empty() {
        return false;
    }
    field_str(fields, "to").is_ok()
        && field_str(fields, "caps").is_ok()
        && field_str(fields, "nonce").is_ok()
        && field_str(fields, "note").is_ok()
}

pub fn hello(from: String, caps: String) -> Result<Value> {
    if from.is_empty() {
        return Err(Error::Runtime {
            message: "handshake_hello: from must be non-empty".into(),
        });
    }
    let nonce = format!("n{}", crate::mem::content_hash(&Value::Str(format!("{from}|{caps}"))));
    Ok(make(
        "hello".into(),
        from,
        String::new(),
        caps,
        nonce,
        String::new(),
    ))
}

pub fn ack(h: &Value, to: String) -> Result<Value> {
    let Value::Record { name, fields } = h else {
        return Err(Error::Runtime {
            message: "handshake_ack expects Handshake".into(),
        });
    };
    if name != "Handshake" {
        return Err(Error::Runtime {
            message: "handshake_ack expects Handshake".into(),
        });
    }
    let phase = field_str(fields, "phase")?;
    if phase != "hello" {
        return Err(Error::Runtime {
            message: "handshake_ack: phase must be hello".into(),
        });
    }
    if to.is_empty() {
        return Err(Error::Runtime {
            message: "handshake_ack: to must be non-empty".into(),
        });
    }
    Ok(make(
        "ack".into(),
        field_str(fields, "from")?,
        to,
        field_str(fields, "caps")?,
        field_str(fields, "nonce")?,
        field_str(fields, "note").unwrap_or_default(),
    ))
}

pub fn nack(h: &Value, reason: String) -> Result<Value> {
    let Value::Record { name, fields } = h else {
        return Err(Error::Runtime {
            message: "handshake_nack expects Handshake".into(),
        });
    };
    if name != "Handshake" {
        return Err(Error::Runtime {
            message: "handshake_nack expects Handshake".into(),
        });
    }
    let phase = field_str(fields, "phase")?;
    if phase != "hello" {
        return Err(Error::Runtime {
            message: "handshake_nack: phase must be hello".into(),
        });
    }
    Ok(make(
        "nack".into(),
        field_str(fields, "from")?,
        String::new(),
        field_str(fields, "caps")?,
        field_str(fields, "nonce")?,
        reason,
    ))
}

pub fn done(v: &Value) -> bool {
    let Value::Record { name, fields } = v else {
        return false;
    };
    name == "Handshake" && matches!(field_str(fields, "phase").as_deref(), Ok("ack"))
}

fn split_caps(s: &str) -> HashSet<String> {
    s.split(',')
        .map(|x| x.trim().to_string())
        .filter(|x| !x.is_empty())
        .collect()
}

/// Intersect caps of two `hello` handshakes → `Some(ack)` with shared caps, else `None`.
pub fn negotiate(a: &Value, b: &Value) -> Result<Value> {
    let Value::Record {
        name: na,
        fields: fa,
    } = a
    else {
        return Err(Error::Runtime {
            message: "handshake_negotiate expects Handshake".into(),
        });
    };
    let Value::Record {
        name: nb,
        fields: fb,
    } = b
    else {
        return Err(Error::Runtime {
            message: "handshake_negotiate expects Handshake".into(),
        });
    };
    if na != "Handshake" || nb != "Handshake" {
        return Err(Error::Runtime {
            message: "handshake_negotiate expects Handshake".into(),
        });
    }
    if field_str(fa, "phase")? != "hello" || field_str(fb, "phase")? != "hello" {
        return Err(Error::Runtime {
            message: "handshake_negotiate: both must be hello phase".into(),
        });
    }
    let from_a = field_str(fa, "from")?;
    let from_b = field_str(fb, "from")?;
    if from_a == from_b {
        return Err(Error::Runtime {
            message: "handshake_negotiate: agents must differ".into(),
        });
    }
    let caps_a = split_caps(&field_str(fa, "caps")?);
    let caps_b = split_caps(&field_str(fb, "caps")?);
    let mut shared: Vec<String> = caps_a.intersection(&caps_b).cloned().collect();
    shared.sort();
    if shared.is_empty() {
        return Ok(Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        });
    }
    let caps = shared.join(",");
    let nonce = format!(
        "{}+{}",
        field_str(fa, "nonce")?,
        field_str(fb, "nonce")?
    );
    let ack = make(
        "ack".into(),
        from_a,
        from_b,
        caps,
        nonce,
        "negotiate".into(),
    );
    let mut some = HashMap::new();
    some.insert("0".into(), ack);
    Ok(Value::Record {
        name: "Some".into(),
        fields: some,
    })
}

pub fn to_wire(v: &Value) -> Result<String> {
    if !schema_ok(v) {
        return Err(Error::Runtime {
            message: "handshake_wire: schema check failed".into(),
        });
    }
    let Value::Record { fields, .. } = v else {
        unreachable!();
    };
    let obj = serde_json::json!({
        "lyn_handshake": HANDSHAKE_SCHEMA_VERSION,
        "phase": field_str(fields, "phase")?,
        "from": field_str(fields, "from")?,
        "to": field_str(fields, "to")?,
        "caps": field_str(fields, "caps")?,
        "nonce": field_str(fields, "nonce")?,
        "note": field_str(fields, "note").unwrap_or_default(),
    });
    Ok(obj.to_string())
}

pub fn from_wire(s: &str) -> Result<Value> {
    let v: serde_json::Value = serde_json::from_str(s).map_err(|e| Error::Runtime {
        message: format!("handshake_parse: invalid JSON: {e}"),
    })?;
    let obj = v.as_object().ok_or_else(|| Error::Runtime {
        message: "handshake_parse: expected JSON object".into(),
    })?;
    let ver = obj
        .get("lyn_handshake")
        .and_then(|x| x.as_u64())
        .ok_or_else(|| Error::Runtime {
            message: "handshake_parse: missing lyn_handshake version".into(),
        })?;
    if ver != HANDSHAKE_SCHEMA_VERSION as u64 {
        return Err(Error::Runtime {
            message: format!(
                "handshake_parse: unsupported lyn_handshake={ver} (want {HANDSHAKE_SCHEMA_VERSION})"
            ),
        });
    }
    let get = |k: &str| -> Result<String> {
        Ok(obj
            .get(k)
            .and_then(|x| x.as_str())
            .unwrap_or("")
            .to_string())
    };
    let h = make(
        get("phase")?,
        get("from")?,
        get("to")?,
        get("caps")?,
        get("nonce")?,
        get("note")?,
    );
    if !schema_ok(&h) {
        return Err(Error::Runtime {
            message: "handshake_parse: schema check failed".into(),
        });
    }
    Ok(h)
}
