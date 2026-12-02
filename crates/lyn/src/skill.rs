//! F-PH-02 — capability / skill registry (query “have skill X?”).

use std::cell::RefCell;
use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

#[derive(Clone)]
struct Skill {
    version: String,
    caps: String,
}

thread_local! {
    static REG: RefCell<HashMap<String, Skill>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    REG.with(|r| r.borrow_mut().clear());
}

pub fn register(name: String, version: String, caps: String) -> Result<()> {
    if name.is_empty() || version.is_empty() {
        return Err(Error::Runtime {
            message: "skill_register: name and version must be non-empty".into(),
        });
    }
    REG.with(|r| {
        r.borrow_mut().insert(name, Skill { version, caps });
    });
    Ok(())
}

pub fn has(name: &str) -> bool {
    REG.with(|r| r.borrow().contains_key(name))
}

pub fn version(name: &str) -> Value {
    REG.with(|r| match r.borrow().get(name) {
        Some(s) => {
            let mut fields = HashMap::new();
            fields.insert("0".into(), Value::Str(s.version.clone()));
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

pub fn caps(name: &str) -> Result<String> {
    REG.with(|r| {
        r.borrow()
            .get(name)
            .map(|s| s.caps.clone())
            .ok_or_else(|| Error::Runtime {
                message: format!("skill_caps: unknown skill `{name}`"),
            })
    })
}

pub fn len() -> i64 {
    REG.with(|r| r.borrow().len() as i64)
}
