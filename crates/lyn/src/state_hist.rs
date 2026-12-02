//! F-PH-04 — time-travel state `@state[t-k]` (ring of checkpoints).

use std::cell::RefCell;

use crate::error::{Error, Result};

thread_local! {
    /// Newest last; ids from `checkpoint()`.
    static HIST: RefCell<Vec<String>> = RefCell::new(Vec::new());
    static CAP: RefCell<usize> = RefCell::new(32);
}

pub fn reset() {
    HIST.with(|h| h.borrow_mut().clear());
    CAP.with(|c| *c.borrow_mut() = 32);
}

pub fn set_cap(n: i64) -> Result<()> {
    if n < 1 {
        return Err(Error::Runtime {
            message: "state_cap: n must be >= 1".into(),
        });
    }
    CAP.with(|c| *c.borrow_mut() = n as usize);
    trim();
    Ok(())
}

fn trim() {
    let cap = CAP.with(|c| *c.borrow());
    HIST.with(|h| {
        let mut h = h.borrow_mut();
        while h.len() > cap {
            h.remove(0);
        }
    });
}

/// Push a new checkpoint id onto history (usually after `checkpoint()`).
pub fn push(id: String) -> Result<()> {
    if id.is_empty() {
        return Err(Error::Runtime {
            message: "state_push: empty id".into(),
        });
    }
    HIST.with(|h| h.borrow_mut().push(id));
    trim();
    Ok(())
}

pub fn len() -> i64 {
    HIST.with(|h| h.borrow().len() as i64)
}

/// `k=0` → newest; `k=1` → one step back, …
pub fn at(k: i64) -> Result<String> {
    if k < 0 {
        return Err(Error::Runtime {
            message: "state_at: k must be >= 0".into(),
        });
    }
    HIST.with(|h| {
        let h = h.borrow();
        let idx = h.len() as i64 - 1 - k;
        if idx < 0 || idx as usize >= h.len() {
            return Err(Error::Runtime {
                message: format!("state_at: k={k} out of range (len={})", h.len()),
            });
        }
        Ok(h[idx as usize].clone())
    })
}

/// Rewind to `state_at(k)`.
pub fn rewind_at(k: i64) -> Result<()> {
    let id = at(k)?;
    crate::checkpoint::rewind(&id)
}
