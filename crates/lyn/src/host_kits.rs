//! External host kits (Zap Studio, future packages) — **not** Lyn core.
//!
//! Libraries are not baked into the language. A host binary (e.g. `zap`) registers
//! kit builtins + handlers at startup — like linking a C++ lib or `import`ing a
//! Python package. See ADR 0005 / [HOST_KITS.md](../../../docs/HOST_KITS.md).

use std::cell::RefCell;
use std::collections::HashMap;
use std::io::Write;
use std::sync::OnceLock;

use crate::error::{Error, Result};
use crate::eval::Value;
use crate::stdlib::Builtin;

/// `(name, args, out) -> Value` — name is the canonical builtin (e.g. `sql_run`).
pub type HostHandler = fn(name: &str, args: &[Value], out: &mut dyn Write) -> Result<Value>;

#[derive(Default)]
struct KitState {
    builtins: Vec<Builtin>,
    handlers: HashMap<String, HostHandler>,
}

thread_local! {
    static KITS: RefCell<KitState> = RefCell::new(KitState::default());
}

static EMPTY_BUILTINS: OnceLock<Vec<Builtin>> = OnceLock::new();

/// Clear registered kits (tests / host reset).
pub fn reset_kits() {
    KITS.with(|k| {
        let mut g = k.borrow_mut();
        g.builtins.clear();
        g.handlers.clear();
    });
}

/// Register an external kit.
///
/// Contract (ADR 0005): every builtin name must have a handler. Idempotent per name
/// (last handler / builtin wins).
pub fn register_kit(builtins: Vec<Builtin>, handlers: HashMap<String, HostHandler>) -> Result<()> {
    for b in &builtins {
        if !handlers.contains_key(b.name) {
            return Err(Error::Runtime {
                message: format!(
                    "host kit contract: builtin `{}` has no handler (register 1:1)",
                    b.name
                ),
            });
        }
    }
    KITS.with(|k| {
        let mut g = k.borrow_mut();
        for b in builtins {
            if let Some(i) = g.builtins.iter().position(|x| x.name == b.name) {
                g.builtins[i] = b;
            } else {
                g.builtins.push(b);
            }
        }
        for (name, h) in handlers {
            g.handlers.insert(name, h);
        }
    });
    Ok(())
}

pub fn kit_builtins() -> Vec<Builtin> {
    KITS.with(|k| k.borrow().builtins.clone())
}

/// #30 — capture this thread's kit registry so the large-stack interpreter
/// worker thread can replay it (kits are thread-local; execution moved off
/// the caller thread to bound recursion depth — see `eval::run_module`).
pub fn snapshot_kits() -> (Vec<Builtin>, HashMap<String, HostHandler>) {
    KITS.with(|k| {
        let g = k.borrow();
        (g.builtins.clone(), g.handlers.clone())
    })
}

/// #30 — install a snapshot captured from another thread (replaces the
/// current thread's registry; subsequent `register_kit` calls win per name).
pub fn restore_kits(builtins: Vec<Builtin>, handlers: HashMap<String, HostHandler>) {
    KITS.with(|k| {
        let mut g = k.borrow_mut();
        g.builtins = builtins;
        g.handlers = handlers;
    });
}

pub fn has_kit_builtin(name: &str) -> bool {
    KITS.with(|k| k.borrow().builtins.iter().any(|b| b.name == name))
}

pub fn try_host_call(
    name: &str,
    args: &[Value],
    out: &mut dyn Write,
) -> Result<Option<Value>> {
    let handler = KITS.with(|k| k.borrow().handlers.get(name).copied());
    match handler {
        Some(h) => Ok(Some(h(name, args, out)?)),
        None => Ok(None),
    }
}

pub fn require_host_call(name: &str, args: &[Value], out: &mut dyn Write) -> Result<Value> {
    match try_host_call(name, args, out)? {
        Some(v) => Ok(v),
        None => Err(Error::Runtime {
            message: format!(
                "host kit function `{name}` not registered (use the Zap binary / kit)"
            ),
        }),
    }
}

#[allow(dead_code)]
fn empty_builtins() -> &'static [Builtin] {
    EMPTY_BUILTINS.get_or_init(Vec::new)
}
