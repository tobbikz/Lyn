//! MPSC channels keyed by id (`Value::Chan`).

use std::cell::{Cell, RefCell};
use std::collections::HashMap;
use std::sync::mpsc::{self, Receiver, RecvTimeoutError, Sender, TryRecvError};
use std::sync::Mutex;
use std::thread;
use std::time::{Duration, Instant};

use crate::error::{Error, Result};
use crate::eval::Value;

struct ChanEntry {
    tx: Sender<Value>,
    rx: Mutex<Receiver<Value>>,
}

thread_local! {
    static CHANS: RefCell<HashMap<u64, ChanEntry>> = RefCell::new(HashMap::new());
    static NEXT_ID: Cell<u64> = const { Cell::new(1) };
}

pub fn reset() {
    CHANS.with(|c| c.borrow_mut().clear());
    NEXT_ID.with(|n| n.set(1));
}

fn alloc_id() -> u64 {
    NEXT_ID.with(|n| {
        let id = n.get();
        n.set(id + 1);
        id
    })
}

pub fn chan_new() -> u64 {
    let id = alloc_id();
    let (tx, rx) = mpsc::channel();
    CHANS.with(|c| {
        c.borrow_mut().insert(
            id,
            ChanEntry {
                tx,
                rx: Mutex::new(rx),
            },
        );
    });
    id
}

pub fn chan_send(id: u64, v: Value) -> Result<()> {
    CHANS.with(|c| {
        let map = c.borrow();
        let Some(ch) = map.get(&id) else {
            return Err(Error::Runtime {
                message: format!("unknown channel id {id}"),
            });
        };
        ch.tx.send(v).map_err(|_| Error::Runtime {
            message: "chan_send: disconnected".into(),
        })
    })
}

pub fn chan_recv(id: u64) -> Result<Value> {
    CHANS.with(|c| {
        let map = c.borrow();
        let Some(ch) = map.get(&id) else {
            return Err(Error::Runtime {
                message: format!("unknown channel id {id}"),
            });
        };
        let rx = ch.rx.lock().map_err(|_| Error::Runtime {
            message: "chan lock poisoned".into(),
        })?;
        rx.recv().map_err(|_| Error::Runtime {
            message: "chan_recv: disconnected".into(),
        })
    })
}

pub fn chan_try_recv(id: u64) -> Result<Option<Value>> {
    CHANS.with(|c| {
        let map = c.borrow();
        let Some(ch) = map.get(&id) else {
            return Err(Error::Runtime {
                message: format!("unknown channel id {id}"),
            });
        };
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
    })
}

/// Timed receive on one channel → `Some(v)` or `None` on timeout.
pub fn select_ms(id: u64, ms: u64) -> Result<Option<Value>> {
    let ms = ms.clamp(0, 60_000);
    CHANS.with(|c| {
        let map = c.borrow();
        let Some(ch) = map.get(&id) else {
            return Err(Error::Runtime {
                message: format!("unknown channel id {id}"),
            });
        };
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
    })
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
