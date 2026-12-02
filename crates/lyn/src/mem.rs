//! F-NS-01 / F-HF-02 — content-addressed shareable memory (`Mem[T]` / `@mem:hash`).
//! F-HF-03 / F-NS-04 / F-WD-01 — `fork_world` / `commit_world` / `abort_world` CoW stack over the store.

use std::cell::RefCell;
use std::collections::HashMap;
use std::hash::{Hash, Hasher};

use crate::error::{Error, Result};
use crate::eval::Value;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MemAcl {
    Public,
    Private,
}

impl MemAcl {
    pub fn as_str(self) -> &'static str {
        match self {
            MemAcl::Public => "public",
            MemAcl::Private => "private",
        }
    }

    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "public" => Some(MemAcl::Public),
            "private" => Some(MemAcl::Private),
            _ => None,
        }
    }
}

#[derive(Debug, Clone)]
pub(crate) struct MemEntry {
    value: Value,
    acl: MemAcl,
}

thread_local! {
    /// World stack: index 0 = root; `fork_world` pushes a CoW clone of the top.
    static WORLDS: RefCell<Vec<HashMap<String, MemEntry>>> = RefCell::new(vec![HashMap::new()]);
    /// F-WD-02 — named world snapshots for winner-only merge.
    static STASHES: RefCell<HashMap<String, HashMap<String, MemEntry>>> =
        RefCell::new(HashMap::new());
}

/// Reset store (tests / fresh run).
pub fn reset() {
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        w.clear();
        w.push(HashMap::new());
    });
    STASHES.with(|s| s.borrow_mut().clear());
}

fn stable_hash(payload: &str) -> String {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    payload.hash(&mut h);
    format!("{:016x}", h.finish())
}

/// Content hash for a value (JSON when possible, else Display).
pub fn content_hash(v: &Value) -> String {
    let payload = match crate::eval::value_to_json_pub(v) {
        Ok(j) => j.to_string(),
        Err(_) => format!("{v}"),
    };
    stable_hash(&payload)
}

pub fn put(value: Value, acl: MemAcl) -> String {
    let hash = content_hash(&value);
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        let top = w.last_mut().expect("world stack non-empty");
        top.entry(hash.clone()).or_insert(MemEntry { value, acl });
    });
    hash
}

pub fn get(hash: &str) -> Result<Value> {
    WORLDS.with(|w| {
        w.borrow()
            .last()
            .and_then(|top| top.get(hash).map(|e| e.value.clone()))
            .ok_or_else(|| Error::Runtime {
                message: format!("mem_get: unknown @mem:{hash}"),
            })
    })
}

pub fn has(hash: &str) -> bool {
    WORLDS.with(|w| {
        w.borrow()
            .last()
            .map(|top| top.contains_key(hash))
            .unwrap_or(false)
    })
}

pub fn acl_of(hash: &str) -> Result<MemAcl> {
    WORLDS.with(|w| {
        w.borrow()
            .last()
            .and_then(|top| top.get(hash).map(|e| e.acl))
            .ok_or_else(|| Error::Runtime {
                message: format!("mem_acl: unknown @mem:{hash}"),
            })
    })
}

/// F-WD-01 — push CoW clone of current world; returns new depth (1 = first fork).
pub fn fork_world() -> i64 {
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        let clone = w.last().expect("world stack non-empty").clone();
        w.push(clone);
        (w.len() as i64) - 1
    })
}

/// Merge forked world into parent (keep child entries).
pub fn commit_world() -> Result<()> {
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        if w.len() < 2 {
            return Err(Error::Runtime {
                message: "commit_world: no forked world to commit".into(),
            });
        }
        let child = w.pop().expect("len>=2");
        let parent = w.last_mut().expect("parent exists");
        for (k, v) in child {
            parent.insert(k, v);
        }
        Ok(())
    })
}

/// Discard forked world; restore parent snapshot.
pub fn abort_world() -> Result<()> {
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        if w.len() < 2 {
            return Err(Error::Runtime {
                message: "abort_world: no forked world to abort".into(),
            });
        }
        w.pop();
        Ok(())
    })
}

/// 0 = root world; each fork increments.
pub fn world_depth() -> i64 {
    WORLDS.with(|w| (w.borrow().len() as i64) - 1)
}

/// F-WD-02 — snapshot current top world under `name` (overwrites).
pub fn world_stash(name: &str) -> Result<()> {
    if name.is_empty() {
        return Err(Error::Runtime {
            message: "world_stash: name must be non-empty".into(),
        });
    }
    WORLDS.with(|w| {
        let snap = w.borrow().last().expect("world stack non-empty").clone();
        STASHES.with(|s| {
            s.borrow_mut().insert(name.to_string(), snap);
        });
    });
    Ok(())
}

pub fn world_has_stash(name: &str) -> bool {
    STASHES.with(|s| s.borrow().contains_key(name))
}

pub fn world_drop_stash(name: &str) -> Result<()> {
    STASHES.with(|s| {
        if s.borrow_mut().remove(name).is_none() {
            return Err(Error::Runtime {
                message: format!("world_drop_stash: unknown stash `{name}`"),
            });
        }
        Ok(())
    })
}

/// Replace **current top** world with stashed winner only (no blend of losers).
pub fn merge_world(name: &str) -> Result<()> {
    let winner = STASHES.with(|s| {
        s.borrow()
            .get(name)
            .cloned()
            .ok_or_else(|| Error::Runtime {
                message: format!("merge_world: unknown stash `{name}`"),
            })
    })?;
    WORLDS.with(|w| {
        let mut w = w.borrow_mut();
        let top = w.last_mut().expect("world stack non-empty");
        *top = winner;
    });
    Ok(())
}

/// F-AG-12 — clone entire world stack (for checkpoints).
pub(crate) fn snapshot_worlds() -> Vec<HashMap<String, MemEntry>> {
    WORLDS.with(|w| w.borrow().clone())
}

pub(crate) fn restore_worlds(worlds: Vec<HashMap<String, MemEntry>>) -> Result<()> {
    if worlds.is_empty() {
        return Err(Error::Runtime {
            message: "restore_worlds: empty stack".into(),
        });
    }
    WORLDS.with(|w| {
        *w.borrow_mut() = worlds;
    });
    Ok(())
}

