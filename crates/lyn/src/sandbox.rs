//! F-AG-11 — sandbox by default (runtime capability grants).

use std::cell::RefCell;
use std::collections::HashSet;

use crate::ast::Effect;
use crate::error::{Error, Result};

thread_local! {
    /// When true, fs/net (and future dangerous hosts) need an explicit grant.
    static ACTIVE: RefCell<bool> = const { RefCell::new(true) };
    static GRANTS: RefCell<HashSet<&'static str>> = RefCell::new(HashSet::new());
    /// Nested enter stack: each enter pushes a snapshot of grants to restore on leave.
    static STACK: RefCell<Vec<HashSet<&'static str>>> = RefCell::new(Vec::new());
}

fn effect_key(e: Effect) -> Option<&'static str> {
    match e {
        Effect::Fs => Some("fs"),
        Effect::Net => Some("net"),
        Effect::Io => Some("io"),
        Effect::Async => Some("async"),
        Effect::Tui => Some("tui"),
        Effect::Quantum => Some("quantum"),
        Effect::Rea => Some("rea"),
        Effect::Stats => Some("stats"),
        Effect::Ml => Some("ml"),
        // #466 — in-process kernel state, but keep the lattice uniform so
        // `main()>U/xc` grants the capability like every other effect.
        Effect::Xc => Some("xc"),
        Effect::Crypto => Some("crypto"),
        Effect::Bio => Some("bio"),
        Effect::Medic => Some("medic"),
        Effect::Climate => Some("climate"),
        Effect::Robotics => Some("robotics"),
        Effect::Finance => Some("finance"),
        Effect::Law => Some("law"),
    }
}

pub fn reset() {
    ACTIVE.with(|a| *a.borrow_mut() = true);
    GRANTS.with(|g| g.borrow_mut().clear());
    STACK.with(|s| s.borrow_mut().clear());
}

/// Install grants from `main` (and optionally other) declared effects.
pub fn grant_effects(effects: &[Effect]) {
    GRANTS.with(|g| {
        let mut g = g.borrow_mut();
        for e in effects {
            if let Some(k) = effect_key(*e) {
                g.insert(k);
            }
        }
    });
}

pub fn active() -> bool {
    ACTIVE.with(|a| *a.borrow())
}

pub fn set_active(on: bool) {
    ACTIVE.with(|a| *a.borrow_mut() = on);
}

pub fn has(cap: &str) -> bool {
    GRANTS.with(|g| g.borrow().contains(cap))
}

pub fn grant(cap: &str) -> Result<()> {
    let key = match cap {
        "fs" | "net" | "io" | "async" | "tui" | "quantum" | "rea" | "stats" | "ml" => cap,
        _ => {
            return Err(Error::Runtime {
                message: format!("sandbox_grant: unknown cap `{cap}`"),
            });
        }
    };
    // Leak-free: only allow known static keys.
    let static_key: &'static str = match key {
        "fs" => "fs",
        "net" => "net",
        "io" => "io",
        "async" => "async",
        "tui" => "tui",
        "quantum" => "quantum",
        "rea" => "rea",
        "stats" => "stats",
        "ml" => "ml",
        _ => unreachable!(),
    };
    GRANTS.with(|g| {
        g.borrow_mut().insert(static_key);
    });
    Ok(())
}

pub fn revoke(cap: &str) -> Result<()> {
    GRANTS.with(|g| {
        g.borrow_mut().remove(cap);
    });
    Ok(())
}

/// Nested untrusted block: push grants, clear them (deny all host caps).
pub fn enter() {
    GRANTS.with(|g| {
        STACK.with(|s| {
            s.borrow_mut().push(g.borrow().clone());
        });
        g.borrow_mut().clear();
    });
    ACTIVE.with(|a| *a.borrow_mut() = true);
}

pub fn leave() -> Result<()> {
    STACK.with(|s| {
        let mut s = s.borrow_mut();
        let Some(prev) = s.pop() else {
            return Err(Error::Runtime {
                message: "sandbox_leave: no nested sandbox".into(),
            });
        };
        GRANTS.with(|g| {
            *g.borrow_mut() = prev;
        });
        Ok(())
    })
}

pub fn depth() -> i64 {
    STACK.with(|s| s.borrow().len() as i64)
}

/// F-NS-10 — enter untrusted block with explicit allow-list (comma-separated caps).
pub fn cap_block_enter(allowed: &str) -> Result<()> {
    enter();
    for raw in allowed.split(',') {
        let cap = raw.trim();
        if cap.is_empty() {
            continue;
        }
        grant(cap)?;
    }
    Ok(())
}

pub fn cap_block_leave() -> Result<()> {
    leave()
}

/// Require capability when sandbox is active. No-op if inactive.
pub fn require(cap: &str, where_: &str) -> Result<()> {
    if !active() {
        return Ok(());
    }
    if has(cap) {
        return Ok(());
    }
    Err(Error::Runtime {
        message: format!("E507: sandbox denies `{cap}` in {where_}"),
    })
}
