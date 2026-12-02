//! F-TR-03 — immutable constitutional invariants (runtime root).

use std::cell::{Cell, RefCell};
use std::collections::HashMap;

use crate::error::{Error, Result};

thread_local! {
    static RULES: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static SEALED: Cell<bool> = const { Cell::new(false) };
}

pub fn reset() {
    RULES.with(|r| r.borrow_mut().clear());
    SEALED.set(false);
}

pub fn set(key: String, value: String) -> Result<()> {
    if SEALED.get() {
        return Err(Error::Runtime {
            message: "E508: constitution sealed; cannot set".into(),
        });
    }
    if key.is_empty() {
        return Err(Error::Runtime {
            message: "constitution_set: key must be non-empty".into(),
        });
    }
    RULES.with(|r| {
        r.borrow_mut().insert(key, value);
    });
    Ok(())
}

pub fn seal() {
    SEALED.set(true);
}

pub fn sealed() -> bool {
    SEALED.get()
}

pub fn get(key: &str) -> Result<String> {
    RULES.with(|r| {
        r.borrow()
            .get(key)
            .cloned()
            .ok_or_else(|| Error::Runtime {
                message: format!("constitution_get: unknown key `{key}`"),
            })
    })
}

pub fn has(key: &str) -> bool {
    RULES.with(|r| r.borrow().contains_key(key))
}

pub fn ok(key: &str, expected: &str) -> bool {
    RULES.with(|r| r.borrow().get(key).map(|v| v == expected).unwrap_or(false))
}

pub fn len() -> i64 {
    RULES.with(|r| r.borrow().len() as i64)
}
