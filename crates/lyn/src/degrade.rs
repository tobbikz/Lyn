//! F-WD-05 — graceful degradation / re-route on module failure.

use std::cell::{Cell, RefCell};
use std::collections::HashMap;

use crate::error::{Error, Result};
use crate::eval::Value;

thread_local! {
    static FALLBACKS: RefCell<HashMap<String, String>> = RefCell::new(HashMap::new());
    static MODE: Cell<&'static str> = const { Cell::new("normal") };
}

pub fn reset() {
    FALLBACKS.with(|f| f.borrow_mut().clear());
    MODE.set("normal");
}

pub fn set_fallback(primary: String, fallback: String) -> Result<()> {
    if primary.is_empty() || fallback.is_empty() {
        return Err(Error::Runtime {
            message: "degrade_set: primary and fallback must be non-empty".into(),
        });
    }
    FALLBACKS.with(|f| {
        f.borrow_mut().insert(primary, fallback);
    });
    Ok(())
}

pub fn get_fallback(primary: &str) -> Option<String> {
    FALLBACKS.with(|f| f.borrow().get(primary).cloned())
}

pub fn set_mode(mode: &str) -> Result<()> {
    let m: &'static str = match mode {
        "normal" => "normal",
        "degraded" => "degraded",
        "safe" => "safe",
        _ => {
            return Err(Error::Runtime {
                message: format!("degrade_mode: unknown `{mode}` (normal|degraded|safe)"),
            });
        }
    };
    MODE.set(m);
    Ok(())
}

pub fn mode() -> String {
    MODE.get().to_string()
}

/// If mode is degraded/safe and a fallback exists, return fallback name; else primary.
pub fn route(primary: &str) -> String {
    match MODE.get() {
        "normal" => primary.to_string(),
        _ => get_fallback(primary).unwrap_or_else(|| primary.to_string()),
    }
}

pub fn len() -> i64 {
    FALLBACKS.with(|f| f.borrow().len() as i64)
}

/// Helper: pick Str value for routed skill name (no call — agent uses name).
pub fn route_value(primary: &str) -> Value {
    Value::Str(route(primary))
}
