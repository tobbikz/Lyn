//! F-PH-03 — Lamport logical clock (subset).

use std::cell::Cell;

use crate::error::{Error, Result};

thread_local! {
    static CLOCK: Cell<i64> = const { Cell::new(0) };
}

pub fn reset() {
    CLOCK.set(0);
}

pub fn now() -> i64 {
    CLOCK.get()
}

/// Restore clock (F-AG-12 rewind).
pub fn set_now(n: i64) {
    CLOCK.set(n.max(0));
}

/// Local event: C := C+1; return new time.
pub fn tick() -> i64 {
    let n = CLOCK.get() + 1;
    CLOCK.set(n);
    n
}

/// Receive remote timestamp: C := max(C, remote)+1.
pub fn merge(remote: i64) -> Result<i64> {
    if remote < 0 {
        return Err(Error::Runtime {
            message: "clock_merge: remote must be >= 0".into(),
        });
    }
    let cur = CLOCK.get();
    let n = cur.max(remote) + 1;
    CLOCK.set(n);
    Ok(n)
}

pub fn happens_before(a: i64, b: i64) -> bool {
    a >= 0 && b >= 0 && a < b
}
