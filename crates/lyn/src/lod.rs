//! F-PH-08 / F-HF-08 — variable fidelity LOD=0/1/2.

use std::cell::Cell;

use crate::error::{Error, Result};

thread_local! {
    static LOD: Cell<i64> = const { Cell::new(1) };
}

pub fn reset() {
    LOD.set(1);
}

pub fn get() -> i64 {
    LOD.get()
}

pub fn set(n: i64) -> Result<()> {
    if !(0..=2).contains(&n) {
        return Err(Error::Runtime {
            message: "lod_set: level must be 0, 1, or 2".into(),
        });
    }
    LOD.set(n);
    Ok(())
}

/// Pick string by current LOD (0=lo, 1=mid, 2=hi).
pub fn pick(lo: String, mid: String, hi: String) -> String {
    match LOD.get() {
        0 => lo,
        2 => hi,
        _ => mid,
    }
}
