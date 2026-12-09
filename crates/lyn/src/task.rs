//! Concurrent tasks: registry keyed by id (`Value::Task`).
//! Completion is shared so `timeout_ms` can poll without consuming the task.

use std::cell::{Cell, RefCell};
use std::collections::HashMap;
use std::sync::{Arc, Mutex};
use std::thread::{self, JoinHandle};
use std::time::{Duration, Instant};

use crate::error::{Error, Result};
use crate::eval::Value;

type TaskResult = std::result::Result<(Value, Vec<u8>), String>;

struct TaskEntry {
    /// Filled by worker when finished.
    result: Arc<Mutex<Option<TaskResult>>>,
    /// Kept so we can join (and detect panic) when awaiting.
    handle: Option<JoinHandle<()>>,
}

thread_local! {
    static TASKS: RefCell<HashMap<u64, TaskEntry>> = RefCell::new(HashMap::new());
    static NEXT_ID: Cell<u64> = const { Cell::new(1) };
}

pub fn reset() {
    TASKS.with(|t| t.borrow_mut().clear());
    NEXT_ID.with(|n| n.set(1));
}

fn alloc_id() -> u64 {
    NEXT_ID.with(|n| {
        let id = n.get();
        n.set(id + 1);
        id
    })
}

/// Spawn work on an OS thread; returns task id.
pub fn spawn_work<F>(f: F) -> u64
where
    F: FnOnce() -> TaskResult + Send + 'static,
{
    let id = alloc_id();
    let result = Arc::new(Mutex::new(None));
    let slot = Arc::clone(&result);
    let handle = thread::spawn(move || {
        let r = f();
        if let Ok(mut g) = slot.lock() {
            *g = Some(r);
        }
    });
    TASKS.with(|t| {
        t.borrow_mut().insert(
            id,
            TaskEntry {
                result,
                handle: Some(handle),
            },
        );
    });
    id
}

/// Completed task (still awaitable).
pub fn from_value(value: Value) -> u64 {
    let id = alloc_id();
    let result = Arc::new(Mutex::new(Some(Ok((value, Vec::new())))));
    TASKS.with(|t| {
        t.borrow_mut().insert(
            id,
            TaskEntry {
                result,
                handle: None,
            },
        );
    });
    id
}

/// Spawn a sleep then Unit (concurrent).
pub fn spawn_sleep_ms(ms: u64) -> u64 {
    let ms = ms.clamp(0, 60_000);
    spawn_work(move || {
        thread::sleep(Duration::from_millis(ms));
        Ok((Value::Unit, Vec::new()))
    })
}

fn take_finished(id: u64) -> Result<Option<(Value, Vec<u8>)>> {
    TASKS.with(|t| {
        let mut map = t.borrow_mut();
        let Some(entry) = map.get_mut(&id) else {
            return Err(Error::Runtime {
                message: format!("unknown task id {id}"),
            });
        };
        let ready = entry
            .result
            .lock()
            .map_err(|_| Error::Runtime {
                message: "task lock poisoned".into(),
            })?
            .take();
        match ready {
            Some(Ok(pair)) => {
                if let Some(h) = entry.handle.take() {
                    let _ = h.join();
                }
                map.remove(&id);
                Ok(Some(pair))
            }
            Some(Err(msg)) => {
                if let Some(h) = entry.handle.take() {
                    let _ = h.join();
                }
                map.remove(&id);
                // Worker errors arrive as fully-Display'd strings (e.g.
                // "runtime error: …"); re-wrap without doubling the prefix (#445).
                let msg = msg
                    .strip_prefix("runtime error: ")
                    .map(str::to_string)
                    .unwrap_or(msg);
                Err(Error::Runtime { message: msg })
            }
            None => Ok(None),
        }
    })
}

/// Join task; returns value and any captured stdout from the worker.
pub fn await_task(id: u64) -> Result<(Value, Vec<u8>)> {
    loop {
        if let Some(pair) = take_finished(id)? {
            return Ok(pair);
        }
        // Check panic / still running
        let alive = TASKS.with(|t| t.borrow().contains_key(&id));
        if !alive {
            return Err(Error::Runtime {
                message: format!("unknown task id {id}"),
            });
        }
        thread::sleep(Duration::from_millis(1));
    }
}

/// Await with timeout. On timeout the task stays registered (still awaitable).
/// `Ok(Ok(v))` finished; `Ok(Err(()))` timed out.
pub fn await_timeout(id: u64, ms: u64) -> Result<std::result::Result<(Value, Vec<u8>), ()>> {
    let ms = ms.clamp(0, 60_000);
    let deadline = Instant::now() + Duration::from_millis(ms);
    loop {
        if let Some(pair) = take_finished(id)? {
            return Ok(Ok(pair));
        }
        let alive = TASKS.with(|t| t.borrow().contains_key(&id));
        if !alive {
            return Err(Error::Runtime {
                message: format!("unknown task id {id}"),
            });
        }
        if Instant::now() >= deadline {
            return Ok(Err(()));
        }
        thread::sleep(Duration::from_millis(1));
    }
}

/// Await every task id; returns values in order (stdout from each is concatenated).
pub fn join_all(ids: &[u64]) -> Result<(Vec<Value>, Vec<u8>)> {
    let mut values = Vec::with_capacity(ids.len());
    let mut stdout = Vec::new();
    for id in ids {
        let (v, buf) = await_task(*id)?;
        values.push(v);
        stdout.extend_from_slice(&buf);
    }
    Ok((values, stdout))
}

/// Host-friendly: await and drop stdout (caller merges if needed).
pub fn await_value(id: u64) -> Result<Value> {
    await_task(id).map(|(v, _)| v)
}
