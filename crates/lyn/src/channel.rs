//! MPSC channels keyed by id (`Value::Chan`).
//!
//! #445: the registry is process-global (`OnceLock<Mutex<…>>`) with an
//! atomic id counter — channels created on the main thread are visible to
//! spawned OS threads (Wave-3 producer/consumer) and ids never collide
//! across threads. Blocking operations clone the entry and release the
//! registry lock **before** touching the channel, so a blocked `chan_recv`
//! can never deadlock a concurrent `chan_send` on another thread.

use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::mpsc::{self, Receiver, RecvTimeoutError, Sender, TryRecvError};
use std::sync::{Arc, Mutex, OnceLock};
use std::thread;
use std::time::{Duration, Instant};

use crate::error::{Error, Result};
use crate::eval::Value;

struct ChanEntry {
    tx: Sender<Value>,
    rx: Mutex<Receiver<Value>>,
}

fn registry() -> &'static Mutex<HashMap<u64, Arc<ChanEntry>>> {
    static REG: OnceLock<Mutex<HashMap<u64, Arc<ChanEntry>>>> = OnceLock::new();
    REG.get_or_init(Default::default)
}

static NEXT_ID: AtomicU64 = AtomicU64::new(1);

fn poisoned() -> Error {
    Error::Runtime {
        message: "chan registry lock poisoned".into(),
    }
}

pub fn reset() {
    if let Ok(mut m) = registry().lock() {
        m.clear();
    }
    NEXT_ID.store(1, Ordering::SeqCst);
}

fn alloc_id() -> u64 {
    NEXT_ID.fetch_add(1, Ordering::SeqCst)
}

/// Look up a channel; the registry lock is released when this returns.
fn lookup(id: u64) -> Result<Arc<ChanEntry>> {
    let m = registry().lock().map_err(|_| poisoned())?;
    m.get(&id).cloned().ok_or_else(|| Error::Runtime {
        message: format!("unknown channel id {id}"),
    })
}

pub fn chan_new() -> Result<u64> {
    let id = alloc_id();
    let (tx, rx) = mpsc::channel();
    let _ = registry()
        .lock()
        .map_err(|_| poisoned())?
        .insert(
            id,
            Arc::new(ChanEntry {
                tx,
                rx: Mutex::new(rx),
            }),
        );
    Ok(id)
}

pub fn chan_send(id: u64, v: Value) -> Result<()> {
    let ch = lookup(id)?;
    ch.tx.send(v).map_err(|_| Error::Runtime {
        message: "chan_send: disconnected".into(),
    })
}

pub fn chan_recv(id: u64) -> Result<Value> {
    // Registry lock is already released here — blocking recv must not hold
    // it, or a producer thread would deadlock against the consumer (#445).
    let ch = lookup(id)?;
    let rx = ch.rx.lock().map_err(|_| Error::Runtime {
        message: "chan lock poisoned".into(),
    })?;
    rx.recv().map_err(|_| Error::Runtime {
        message: "chan_recv: disconnected".into(),
    })
}

pub fn chan_try_recv(id: u64) -> Result<Option<Value>> {
    let ch = lookup(id)?;
    let rx = ch.rx.lock().map_err(|_| Error::Runtime {
        message: "chan lock poisoned".into(),
    })?;
    match rx.try_recv() {
        Ok(v) => Ok(Some(v)),
        Err(TryRecvError::Empty) => Ok(None),
        Err(TryRecvError::Disconnected) => Err(Error::Runtime {
            message: "chan_try_recv: disconnected".into(),
        }),
    }
}

/// Timed receive on one channel → `Some(v)` or `None` on timeout.
pub fn select_ms(id: u64, ms: u64) -> Result<Option<Value>> {
    let ms = ms.clamp(0, 60_000);
    let ch = lookup(id)?;
    let rx = ch.rx.lock().map_err(|_| Error::Runtime {
        message: "chan lock poisoned".into(),
    })?;
    match rx.recv_timeout(Duration::from_millis(ms)) {
        Ok(v) => Ok(Some(v)),
        Err(RecvTimeoutError::Timeout) => Ok(None),
        Err(RecvTimeoutError::Disconnected) => Err(Error::Runtime {
            message: "select_ms: disconnected".into(),
        }),
    }
}

/// Poll two channels until one yields a value or timeout.
/// Returns `Some((0|1, value))` or `None`.
pub fn select2_ms(a: u64, b: u64, ms: u64) -> Result<Option<(u64, Value)>> {
    let ms = ms.clamp(0, 60_000);
    let deadline = Instant::now() + Duration::from_millis(ms);
    loop {
        if let Some(v) = chan_try_recv(a)? {
            return Ok(Some((0, v)));
        }
        if let Some(v) = chan_try_recv(b)? {
            return Ok(Some((1, v)));
        }
        if Instant::now() >= deadline {
            return Ok(None);
        }
        thread::sleep(Duration::from_millis(1));
    }
}