//! F-TR-04 — compressed causal audit log (hash chain).

use std::cell::RefCell;
use std::hash::{Hash, Hasher};

use crate::error::{Error, Result};

#[derive(Clone)]
struct Entry {
    event: String,
    prev: String,
    hash: String,
}

thread_local! {
    static LOG: RefCell<Vec<Entry>> = RefCell::new(Vec::new());
}

fn digest(s: &str) -> String {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    s.hash(&mut h);
    format!("{:016x}", h.finish())
}

pub fn reset() {
    LOG.with(|l| l.borrow_mut().clear());
}

pub fn append(event: String) -> Result<String> {
    if event.is_empty() {
        return Err(Error::Runtime {
            message: "audit_append: event must be non-empty".into(),
        });
    }
    LOG.with(|l| {
        let mut l = l.borrow_mut();
        let prev = l.last().map(|e| e.hash.clone()).unwrap_or_else(|| "0".into());
        let hash = digest(&format!("{prev}|{event}"));
        l.push(Entry {
            event,
            prev: prev.clone(),
            hash: hash.clone(),
        });
        Ok(hash)
    })
}

pub fn root() -> String {
    LOG.with(|l| {
        l.borrow()
            .last()
            .map(|e| e.hash.clone())
            .unwrap_or_else(|| "0".into())
    })
}

pub fn len() -> i64 {
    LOG.with(|l| l.borrow().len() as i64)
}

pub fn verify() -> bool {
    LOG.with(|l| {
        let log = l.borrow();
        let mut prev = "0".to_string();
        for e in log.iter() {
            if e.prev != prev {
                return false;
            }
            let expect = digest(&format!("{}|{}", e.prev, e.event));
            if e.hash != expect {
                return false;
            }
            prev = e.hash.clone();
        }
        true
    })
}
