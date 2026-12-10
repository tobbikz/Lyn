//! F-TR-04 — compressed causal audit log (hash chain).
//!
//! #467: the log is process-global (Mutex, so spawned tasks share one chain)
//! and **durable**: every append is written through to a JSONL file
//! (`<cwd>/.lyn/audit.jsonl`, override with `LYN_AUDIT_LOG`). The hash chain
//! continues across processes via the file tail. `reset()` clears the
//! in-memory *session* view at the start of each run but never truncates the
//! durable file; `reload()` (builtin `audit_reload`) reads the file back so
//! a fresh process can verify the chain written by earlier ones.

use std::hash::{Hash, Hasher};
use std::io::{BufRead, BufReader, Write};
use std::path::PathBuf;
use std::sync::{Mutex, OnceLock};

use crate::error::{Error, Result};

#[derive(Clone, serde::Serialize, serde::Deserialize)]
struct Entry {
    event: String,
    prev: String,
    hash: String,
}

struct AuditState {
    /// Session view (cleared by `reset()` per run).
    entries: Vec<Entry>,
    /// Hash tail of the durable file — survives `reset()` so chains continue
    /// unbroken across processes/runs.
    file_tail: Option<String>,
}

fn state() -> &'static Mutex<AuditState> {
    static S: OnceLock<Mutex<AuditState>> = OnceLock::new();
    S.get_or_init(|| {
        Mutex::new(AuditState {
            entries: Vec::new(),
            file_tail: None,
        })
    })
}

fn locked() -> Result<std::sync::MutexGuard<'static, AuditState>> {
    state().lock().map_err(|_| Error::Runtime {
        message: "audit lock poisoned".into(),
    })
}

/// Durable log location: `$LYN_AUDIT_LOG` or `<cwd>/.lyn/audit.jsonl`.
fn log_path() -> PathBuf {
    if let Ok(p) = std::env::var("LYN_AUDIT_LOG") {
        if !p.is_empty() {
            return PathBuf::from(p);
        }
    }
    std::env::current_dir()
        .unwrap_or_else(|_| PathBuf::from("."))
        .join(".lyn")
        .join("audit.jsonl")
}

fn digest(s: &str) -> String {
    let mut h = std::collections::hash_map::DefaultHasher::new();
    s.hash(&mut h);
    format!("{:016x}", h.finish())
}

/// Read the hash of the file's last entry (chain continuation across
/// processes without a full reload). `None` when absent/unparsable.
fn tail_from_file() -> Option<String> {
    let path = log_path();
    let file = std::fs::File::open(&path).ok()?;
    let mut tail = None;
    for line in BufReader::new(file).lines().map_while(|l| l.ok()) {
        if line.trim().is_empty() {
            continue;
        }
        if let Ok(e) = serde_json::from_str::<Entry>(&line) {
            tail = Some(e.hash);
        }
    }
    tail
}

fn append_line(e: &Entry) -> Result<()> {
    let path = log_path();
    if let Some(parent) = path.parent() {
        let _ = std::fs::create_dir_all(parent);
    }
    let mut f = std::fs::OpenOptions::new()
        .create(true)
        .append(true)
        .open(&path)
        .map_err(|e| Error::Runtime {
            message: format!("audit: cannot open {}: {e}", path.display()),
        })?;
    let line = serde_json::to_string(e).map_err(|e| Error::Runtime {
        message: format!("audit: encode failed: {e}"),
    })?;
    writeln!(f, "{line}").map_err(|e| Error::Runtime {
        message: format!("audit: write failed: {e}"),
    })
}

/// Start a fresh session view. The durable file is intentionally kept —
/// appended chains continue from its tail across runs/processes (#467).
pub fn reset() {
    if let Ok(mut s) = locked() {
        s.entries.clear();
        // #35: the in-memory tail cache must not outlive the run either —
        // a later run in the SAME process (e.g. `--parity` vm/native after
        // eval) would otherwise chain from the previous run's tail even
        // when the durable file was rotated. `append` re-reads the file
        // tail on demand, so cross-process continuation is unaffected.
        s.file_tail = None;
    }
}

pub fn append(event: String) -> Result<String> {
    if event.is_empty() {
        return Err(Error::Runtime {
            message: "audit_append: event must be non-empty".into(),
        });
    }
    let mut s = locked()?;
    let prev = s
        .entries
        .last()
        .map(|e| e.hash.clone())
        .or_else(|| s.file_tail.clone())
        // Cross-process continuation: seed from the durable file's tail.
        .unwrap_or_else(|| tail_from_file().unwrap_or_else(|| "0".into()));
    let hash = digest(&format!("{prev}|{event}"));
    let entry = Entry {
        event,
        prev: prev.clone(),
        hash: hash.clone(),
    };
    append_line(&entry)?;
    s.file_tail = Some(hash.clone());
    s.entries.push(entry);
    Ok(hash)
}

pub fn root() -> String {
    locked()
        .map(|s| {
            s.entries
                .last()
                .map(|e| e.hash.clone())
                .unwrap_or_else(|| "0".into())
        })
        .unwrap_or_else(|_| "0".into())
}

pub fn len() -> i64 {
    locked().map(|s| s.entries.len() as i64).unwrap_or(0)
}

/// #467: load the durable JSONL back into the session view (cross-process
/// verify). Returns true when every line decoded and the chain is internally
/// consistent (each `hash == digest(prev|event)` and consecutive `prev`
/// links match).
pub fn reload() -> bool {
    let path = log_path();
    let Ok(file) = std::fs::File::open(&path) else {
        return false;
    };
    let mut entries = Vec::new();
    let mut tail: Option<String> = None;
    let mut ok = true;
    for line in BufReader::new(file).lines() {
        let Ok(line) = line else { ok = false; continue };
        if line.trim().is_empty() {
            continue;
        }
        match serde_json::from_str::<Entry>(&line) {
            Ok(e) => {
                if e.hash != digest(&format!("{}|{}", e.prev, e.event)) {
                    ok = false;
                }
                if let Some(t) = &tail {
                    if *t != e.prev {
                        ok = false;
                    }
                }
                tail = Some(e.hash.clone());
                entries.push(e);
            }
            Err(_) => ok = false,
        }
    }
    if let Ok(mut s) = locked() {
        s.entries = entries;
        s.file_tail = tail;
    }
    ok
}

/// Verify the session chain: per-entry digest consistency plus consecutive
/// `prev` links. The first entry's `prev` may reference history outside the
/// session (cross-run continuation), so genesis `"0"` is not required.
pub fn verify() -> bool {
    let Ok(s) = locked() else {
        return false;
    };
    let mut prev: Option<String> = None;
    for e in s.entries.iter() {
        if let Some(p) = &prev {
            if *p != e.prev {
                return false;
            }
        }
        if e.hash != digest(&format!("{}|{}", e.prev, e.event)) {
            return false;
        }
        prev = Some(e.hash.clone());
    }
    true
}