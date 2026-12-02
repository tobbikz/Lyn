//! F-PH-05 — in-language resource accounting (compute / latency stub).
//! F-HF-19 — entropy quota on RNG draws.

use std::cell::Cell;

use crate::error::{Error, Result};

thread_local! {
    static COMPUTE: Cell<i64> = const { Cell::new(0) };
    static ENTROPY_LEFT: Cell<Option<i64>> = const { Cell::new(None) };
    static ENTROPY_USED: Cell<i64> = const { Cell::new(0) };
}

pub fn reset() {
    COMPUTE.set(0);
    ENTROPY_LEFT.set(None);
    ENTROPY_USED.set(0);
}

pub fn compute_bump(n: i64) {
    COMPUTE.set(COMPUTE.get().saturating_add(n));
}

pub fn compute() -> i64 {
    COMPUTE.get()
}

pub fn compute_clear() {
    COMPUTE.set(0);
}

pub fn entropy_set(n: i64) -> Result<()> {
    if n < 0 {
        return Err(Error::Runtime {
            message: "entropy_set: n must be >= 0".into(),
        });
    }
    ENTROPY_LEFT.set(Some(n));
    ENTROPY_USED.set(0);
    Ok(())
}

pub fn entropy_clear() {
    ENTROPY_LEFT.set(None);
}

pub fn entropy_left() -> i64 {
    ENTROPY_LEFT.get().unwrap_or(-1)
}

pub fn entropy_used() -> i64 {
    ENTROPY_USED.get()
}

/// Burn one entropy unit (random draw). E509 if exhausted.
pub fn entropy_burn(where_: &str) -> Result<()> {
    let Some(left) = ENTROPY_LEFT.get() else {
        return Ok(());
    };
    if left <= 0 {
        return Err(Error::Runtime {
            message: format!("E509: entropy quota exhausted in {where_}"),
        });
    }
    ENTROPY_LEFT.set(Some(left - 1));
    ENTROPY_USED.set(ENTROPY_USED.get() + 1);
    Ok(())
}
