//! F-WD-03 — persistent negative decision trees (“path fails by X”).

use std::cell::RefCell;
use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    static SCARS: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    SCARS.with(|s| s.borrow_mut().clear());
}

pub fn record(path: String, reason: String) -> Result<()> {
    if path.is_empty() {
        return Err(Error::Runtime {
            message: "scar_record: path must be non-empty".into(),
        });
    }
    SCARS.with(|s| {
        s.borrow_mut().insert(path, reason);
    });
    Ok(())
}

pub fn has(path: &str) -> bool {
    SCARS.with(|s| s.borrow().contains_key(path))
}

pub fn why(path: &str) -> Value {
    SCARS.with(|s| match s.borrow().get(path) {
        Some(r) => {
            let mut fields = HashMap::new();
            fields.insert("0".into(), Value::Str(r.clone()));
            Value::Record {
                name: "Some".into(),
                fields,
            }
        }
        None => Value::Record {
            name: "None".into(),
            fields: HashMap::new(),
        },
    })
}

pub fn clear(path: &str) -> Result<()> {
    SCARS.with(|s| {
        if s.borrow_mut().remove(path).is_none() {
            return Err(Error::Runtime {
                message: format!("scar_clear: unknown path `{path}`"),
            });
        }
        Ok(())
    })
}

pub fn len() -> i64 {
    SCARS.with(|s| s.borrow().len() as i64)
}
