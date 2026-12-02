//! F-AG-12 — checkpoints / reversibility (mem + clock subset).

use std::cell::RefCell;
use std::collections::HashMap;
use std::hash::{Hash, Hasher};

use crate::error::{Error, Result};
use crate::mem::MemEntry;

struct Snap {
    worlds: Vec<HashMap<String, MemEntry>>,
    clock: i64,
    lod: i64,
}

thread_local! {
    static STORE: RefCell<HashMap<String, Snap>> = RefCell::new(HashMap::new());
}

pub fn reset() {
    STORE.with(|s| s.borrow_mut().clear());
}

fn id_for(payload: &str) -> String {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    payload.hash(&mut h);
    format!("cp{:016x}", h.finish())
}

/// Snapshot mem worlds + clock + lod → id.
pub fn checkpoint() -> String {
    let worlds = crate::mem::snapshot_worlds();
    let clock = crate::clock::now();
    let lod = crate::lod::get();
    let payload = format!("{}|{}|{}", worlds.len(), clock, lod);
    let id = id_for(&payload);
    // Disambiguate collisions with counter suffix via len.
    let id = format!("{id}_{}", STORE.with(|s| s.borrow().len()));
    STORE.with(|s| {
        s.borrow_mut().insert(
            id.clone(),
            Snap {
                worlds,
                clock,
                lod,
            },
        );
    });
    id
}

pub fn has(id: &str) -> bool {
    STORE.with(|s| s.borrow().contains_key(id))
}

pub fn rewind(id: &str) -> Result<()> {
    let snap = STORE.with(|s| {
        s.borrow()
            .get(id)
            .map(|x| Snap {
                worlds: x.worlds.clone(),
                clock: x.clock,
                lod: x.lod,
            })
            .ok_or_else(|| Error::Runtime {
                message: format!("rewind: unknown checkpoint `{id}`"),
            })
    })?;
    crate::mem::restore_worlds(snap.worlds)?;
    // clock: set by ticking isn't reversible via public API — expose set_now
    crate::clock::set_now(snap.clock);
    crate::lod::set(snap.lod)?;
    Ok(())
}

pub fn len() -> i64 {
    STORE.with(|s| s.borrow().len() as i64)
}
