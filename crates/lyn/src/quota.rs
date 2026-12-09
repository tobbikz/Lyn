//! F-AG-10 — hard compute / recursion quotas (process TLS).

use std::cell::Cell;

use crate::error::{Error, Result};

thread_local! {
    /// Remaining call budget (`None` = unlimited).
    static QUOTA: Cell<Option<i64>> = const { Cell::new(None) };
    /// Max recursion depth (`None` = the documented default, see
    /// `DEFAULT_RECURSION_LIMIT`). Depth counts user frames.
    static RECURSION_LIMIT: Cell<Option<i64>> = const { Cell::new(None) };
    static RECURSION_DEPTH: Cell<i64> = const { Cell::new(0) };
}

/// #30 — default recursion depth guard for the tree-walk interpreter.
/// Keeps deep recursion a clean `E506` instead of a raw native
/// stack-overflow abort (~1500 interp frames fit the default 8 MB stack).
/// Raise per program with `recursion_limit(n)`; the interpreter runs on a
/// large-stack thread so raised limits have headroom.
pub const DEFAULT_RECURSION_LIMIT: i64 = 1024;

pub fn reset() {
    QUOTA.set(None);
    RECURSION_LIMIT.set(None);
    RECURSION_DEPTH.set(0);
}

pub fn set(n: i64) -> Result<()> {
    if n < 0 {
        return Err(Error::Runtime {
            message: "quota_set: n must be >= 0".into(),
        });
    }
    QUOTA.set(Some(n));
    Ok(())
}

pub fn clear() {
    QUOTA.set(None);
}

pub fn left() -> i64 {
    QUOTA.get().unwrap_or(-1)
}

/// Burn one unit of hard quota (per user fn call). No-op if unlimited.
pub fn burn(where_: &str) -> Result<()> {
    QUOTA.with(|c| {
        let Some(left) = c.get() else {
            return Ok(());
        };
        if left <= 0 {
            return Err(Error::Runtime {
                message: format!("E505: hard quota exhausted in {where_}"),
            });
        }
        c.set(Some(left - 1));
        Ok(())
    })
}

pub fn recursion_limit_set(n: i64) -> Result<()> {
    if n < 1 {
        return Err(Error::Runtime {
            message: "recursion_limit: n must be >= 1".into(),
        });
    }
    RECURSION_LIMIT.set(Some(n));
    Ok(())
}

pub fn recursion_limit_clear() {
    RECURSION_LIMIT.set(None);
}

pub fn recursion_depth() -> i64 {
    RECURSION_DEPTH.get()
}

pub fn recursion_limit_get() -> i64 {
    // #30: report the *effective* limit (the default guard when unset).
    RECURSION_LIMIT.get().unwrap_or(DEFAULT_RECURSION_LIMIT)
}

/// Enter a user frame: bump depth, enforce limit, burn quota.
pub fn enter(where_: &str) -> Result<()> {
    let d = RECURSION_DEPTH.get() + 1;
    let lim = RECURSION_LIMIT.get().unwrap_or(DEFAULT_RECURSION_LIMIT);
    if d > lim {
        return Err(Error::Runtime {
            message: format!(
                "E506: recursion limit {lim} exceeded in {where_} (raise with recursion_limit(n))"
            ),
        });
    }
    RECURSION_DEPTH.set(d);
    crate::resource::compute_bump(1);
    if let Err(e) = burn(where_) {
        RECURSION_DEPTH.set(d - 1);
        return Err(e);
    }
    Ok(())
}

pub fn leave() {
    let d = RECURSION_DEPTH.get();
    if d > 0 {
        RECURSION_DEPTH.set(d - 1);
    }
}
