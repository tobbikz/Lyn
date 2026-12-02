//! F-TR-02 / F-HF-11 — per-domain reputation / calibration (subset).

use std::cell::RefCell;
use std::collections::HashMap;

use crate::error::{Error, Result};

#[derive(Clone, Default)]
struct Stat {
    hits: i64,
    miss: i64,
    sum_conf: f64,
    n_conf: i64,
}

thread_local! {
    static REG: RefCell<HashMap<String, Stat>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    REG.with(|r| r.borrow_mut().clear());
}

pub fn record(domain: String, ok: bool, confidence: f64) -> Result<()> {
    if domain.is_empty() {
        return Err(Error::Runtime {
            message: "rep_record: domain must be non-empty".into(),
        });
    }
    if !(0.0..=1.0).contains(&confidence) {
        return Err(Error::Runtime {
            message: "rep_record: confidence must be in [0,1]".into(),
        });
    }
    REG.with(|r| {
        let mut r = r.borrow_mut();
        let s = r.entry(domain).or_default();
        if ok {
            s.hits += 1;
        } else {
            s.miss += 1;
        }
        s.sum_conf += confidence;
        s.n_conf += 1;
    });
    Ok(())
}

pub fn score(domain: &str) -> f64 {
    REG.with(|r| {
        let map = r.borrow();
        let Some(s) = map.get(domain) else {
            return 0.0;
        };
        let n = s.hits + s.miss;
        if n == 0 {
            return 0.0;
        }
        s.hits as f64 / n as f64
    })
}

pub fn calibration(domain: &str) -> f64 {
    REG.with(|r| {
        let map = r.borrow();
        let Some(s) = map.get(domain) else {
            return 0.0;
        };
        if s.n_conf == 0 {
            return 0.0;
        }
        s.sum_conf / s.n_conf as f64
    })
}

pub fn has(domain: &str) -> bool {
    REG.with(|r| r.borrow().contains_key(domain))
}

pub fn len() -> i64 {
    REG.with(|r| r.borrow().len() as i64)
}
