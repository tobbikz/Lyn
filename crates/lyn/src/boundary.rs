//! F-HF-25 — boundary guards: foreign → TAINTED; VERIFIED only via gate.

use crate::ast::EpistemicTag;
use crate::error::{Error, Result};
use crate::eval::Value;

/// Wrap a foreign/external value as Tainted (always).
pub fn foreign(v: Value) -> Value {
    Value::Epistemic {
        tag: EpistemicTag::Tainted,
        value: Box::new(v),
    }
}

fn value_kind(v: &Value) -> &'static str {
    match v {
        Value::Unit => "unit",
        Value::Bool(_) => "bool",
        Value::Int(_) => "int",
        Value::Float(_) | Value::Dual { .. } => "float",
        Value::Str(_) => "str",
        Value::List(_) => "list",
        Value::Map(_) => "map",
        Value::Record { .. } => "record",
        Value::FnRef(_) | Value::Closure { .. } => "fn",
        Value::Epistemic { .. } => "epi",
        Value::MemRef { .. } => "mem",
        Value::Tensor { .. } => "tensor",
        Value::Task(_) => "task",
        Value::Chan(_) => "chan",
    }
}

/// Runtime schema: `kind` must match (`int`|`str`|`bool`|`float`|`list`|`record`|…).
/// On success returns Tainted-wrapped value; on mismatch E511.
pub fn admit(kind: &str, v: Value) -> Result<Value> {
    let inner = match &v {
        Value::Epistemic { value, .. } => (**value).clone(),
        other => other.clone(),
    };
    let got = value_kind(&inner);
    if got != kind {
        return Err(Error::Runtime {
            message: format!("E511: boundary schema want `{kind}`, got `{got}`"),
        });
    }
    Ok(foreign(inner))
}

pub fn is_foreign(v: &Value) -> bool {
    matches!(
        v,
        Value::Epistemic {
            tag: EpistemicTag::Tainted,
            ..
        }
    )
}
