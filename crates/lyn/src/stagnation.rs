//! F-PH-10 — stagnation / hallucination-loop detection (subset).

use std::cell::{Cell, RefCell};

use crate::error::{Error, Result};

thread_local! {
    static LAST: RefCell<Option<String>> = const { RefCell::new(None) };
    static STREAK: Cell<i64> = const { Cell::new(0) };
    static LIMIT: Cell<i64> = const { Cell::new(3) };
}

pub fn reset() {
    LAST.with(|c| *c.borrow_mut() = None);
    STREAK.set(0);
    LIMIT.set(3);
}

pub fn set_limit(n: i64) -> Result<()> {
    if n < 1 {
        return Err(Error::Runtime {
            message: "stagnation_limit: n must be >= 1".into(),
        });
    }
    LIMIT.set(n);
    Ok(())
}

pub fn limit() -> i64 {
    LIMIT.get()
}

pub fn streak() -> i64 {
    STREAK.get()
}

/// Observe a signal; returns true if still ok, errors E510 if streak hits limit.
pub fn observe(signal: &str) -> Result<bool> {
    LAST.with(|cell| {
        let mut last = cell.borrow_mut();
        if last.as_deref() == Some(signal) {
            let s = STREAK.get() + 1;
            STREAK.set(s);
            if s >= LIMIT.get() {
                return Err(Error::Runtime {
                    message: format!(
                        "E510: stagnation detected (signal repeated {s}×, limit {})",
                        LIMIT.get()
                    ),
                });
            }
        } else {
            *last = Some(signal.to_string());
            STREAK.set(1);
        }
        Ok(true)
    })
}

pub fn clear() {
    LAST.with(|c| *c.borrow_mut() = None);
    STREAK.set(0);
}
