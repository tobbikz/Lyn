//! Shared host: heap values + C ABI for native JIT and AOT staticlib.

use std::cell::{Cell, RefCell};
use std::collections::{HashMap, HashSet};
use std::ffi::{CStr, CString};
use std::io::{self, Read, Write};
use std::net::TcpStream;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Mutex, OnceLock};
use std::thread;
use std::time::Duration;

use crate::error::{Error, Result};
use crate::eval::Value;

/// Process-wide live handles: (tls_worker_id, local_handle) — E502 cross-thread refuse.
fn handle_owners() -> &'static Mutex<HashMap<(u64, i64), ()>> {
    static OWNERS: OnceLock<Mutex<HashMap<(u64, i64), ()>>> = OnceLock::new();
    OWNERS.get_or_init(|| Mutex::new(HashMap::new()))
}
static NEXT_WORKER: AtomicU64 = AtomicU64::new(1);

thread_local! {
    static HEAP: RefCell<Vec<Option<Value>>> = const { RefCell::new(Vec::new()) };
    static FREE: RefCell<Vec<usize>> = const { RefCell::new(Vec::new()) };
    static CSTRINGS: RefCell<Vec<CString>> = const { RefCell::new(Vec::new()) };
    /// Only these pointers may be read as C strings (ABI: refuse foreign / non-NUL buffers).
    static CSTRING_PTRS: RefCell<HashSet<usize>> = RefCell::new(HashSet::new());
    static LAST_ERR: RefCell<Option<String>> = const { RefCell::new(None) };
    static PRINT_CAPTURE: RefCell<Option<Vec<u8>>> = const { RefCell::new(None) };
    static ASSERT_FAILED: Cell<bool> = const { Cell::new(false) };
    /// Shadow stack of GC roots (JIT auto-roots via `box_value` + frame restore).
    static ROOTS: RefCell<Vec<i64>> = const { RefCell::new(Vec::new()) };
    static GC_THRESHOLD: Cell<usize> = const { Cell::new(10_000) };
    static GC_AUTO_RUNS: Cell<usize> = const { Cell::new(0) };
    static WORKER_ID: Cell<u64> = const { Cell::new(0) };
}

fn worker_id() -> u64 {
    WORKER_ID.with(|c| {
        if c.get() == 0 {
            c.set(NEXT_WORKER.fetch_add(1, Ordering::Relaxed));
        }
        c.get()
    })
}

fn owner_insert(handle: i64) {
    let wid = worker_id();
    if let Ok(mut g) = handle_owners().lock() {
        g.insert((wid, handle), ());
    }
}

fn owner_remove(handle: i64) {
    let wid = worker_id();
    if let Ok(mut g) = handle_owners().lock() {
        g.remove(&(wid, handle));
    }
}

fn owner_clear_worker() {
    let wid = worker_id();
    if let Ok(mut g) = handle_owners().lock() {
        g.retain(|&(w, _), _| w != wid);
    }
}

fn owned_by_other_worker(handle: i64) -> bool {
    let wid = worker_id();
    handle_owners()
        .lock()
        .map(|g| g.keys().any(|&(w, h)| h == handle && w != wid))
        .unwrap_or(false)
}

pub fn reset() {
    owner_clear_worker();
    HEAP.with(|h| h.borrow_mut().clear());
    FREE.with(|f| f.borrow_mut().clear());
    CSTRINGS.with(|c| c.borrow_mut().clear());
    CSTRING_PTRS.with(|p| p.borrow_mut().clear());
    LAST_ERR.with(|e| *e.borrow_mut() = None);
    ASSERT_FAILED.with(|c| c.set(false));
    ROOTS.with(|r| r.borrow_mut().clear());
    GC_AUTO_RUNS.with(|c| c.set(0));
    // PRINT_CAPTURE intentionally preserved across reset (tests begin_capture then run).
    crate::quantum::reset();
    crate::task::reset();
    crate::channel::reset();
    crate::check::reset_wave4();
    crate::screen::reset();
    // Kits stay registered across runs (host binary contract). Tests that need a clean
    // kit slate call `host_kits::reset_kits()` explicitly — see ADR 0005.
}

pub fn set_gc_threshold(n: usize) {
    GC_THRESHOLD.with(|c| c.set(n));
}

pub fn gc_threshold() -> usize {
    GC_THRESHOLD.with(|c| c.get())
}

pub fn gc_auto_runs() -> usize {
    GC_AUTO_RUNS.with(|c| c.get())
}

pub fn root_checkpoint() -> usize {
    ROOTS.with(|r| r.borrow().len())
}

pub fn root_push(h: i64) {
    if h > 0 {
        ROOTS.with(|r| r.borrow_mut().push(h));
    }
}

pub fn root_restore(len: usize) {
    ROOTS.with(|r| {
        let mut roots = r.borrow_mut();
        if len < roots.len() {
            roots.truncate(len);
        }
    });
}

pub fn roots_snapshot() -> Vec<i64> {
    ROOTS.with(|r| r.borrow().clone())
}

/// Mark-sweep using the current shadow root stack.
pub fn gc_collect_auto() -> usize {
    let roots = roots_snapshot();
    gc_collect(&roots)
}

fn maybe_autogc() {
    let thr = GC_THRESHOLD.with(|c| c.get());
    if thr == 0 || heap_live() < thr {
        return;
    }
    let freed = gc_collect_auto();
    if freed > 0 {
        GC_AUTO_RUNS.with(|c| c.set(c.get() + 1));
    }
}

/// Total heap slots (live + free holes).
pub fn heap_len() -> usize {
    HEAP.with(|h| h.borrow().len())
}

/// Count of live (occupied) heap values.
pub fn heap_live() -> usize {
    HEAP.with(|h| h.borrow().iter().filter(|s| s.is_some()).count())
}

pub fn heap_free_count() -> usize {
    FREE.with(|f| f.borrow().len())
}

/// Mark-sweep: keep only `roots` handles; free the rest. Returns number freed.
/// Handles stay stable (holes go to freelist); no compaction.
pub fn gc_collect(roots: &[i64]) -> usize {
    use std::collections::HashSet;
    let marked: HashSet<usize> = roots
        .iter()
        .filter_map(|&h| if h > 0 { Some((h as usize) - 1) } else { None })
        .collect();
    let mut freed = 0usize;
    HEAP.with(|h| {
        let mut heap = h.borrow_mut();
        FREE.with(|f| {
            let mut free = f.borrow_mut();
            let mut already: HashSet<usize> = free.iter().copied().collect();
            for (i, slot) in heap.iter_mut().enumerate() {
                if slot.is_some() && !marked.contains(&i) {
                    *slot = None;
                    owner_remove((i + 1) as i64);
                    if already.insert(i) {
                        free.push(i);
                    }
                    freed += 1;
                }
            }
        });
    });
    freed
}

pub fn begin_capture() {
    PRINT_CAPTURE.with(|c| *c.borrow_mut() = Some(Vec::new()));
}

pub fn take_capture() -> Result<String> {
    PRINT_CAPTURE.with(|cell| {
        let raw = cell.borrow_mut().take().unwrap_or_default();
        String::from_utf8(raw).map_err(|e| Error::Runtime {
            message: format!("utf8: {e}"),
        })
    })
}

pub fn assert_failed() -> bool {
    ASSERT_FAILED.with(|c| c.get())
}

fn set_err(msg: String) {
    // First error wins — subsequent host entry points no-op via host_aborted().
    LAST_ERR.with(|e| {
        let mut g = e.borrow_mut();
        if g.is_none() {
            *g = Some(msg);
        }
    });
}

pub fn take_err() -> Option<String> {
    LAST_ERR.with(|e| e.borrow_mut().take())
}

/// True after a defined host soft-fail (or failed assert) — further host calls must no-op
/// so native matches eval/vm fail-stop (no trailing side effects).
#[inline]
pub fn host_aborted() -> bool {
    LAST_ERR.with(|e| e.borrow().is_some()) || assert_failed()
}

pub fn box_value(v: Value) -> i64 {
    maybe_autogc();
    let h = HEAP.with(|h| {
        let mut heap = h.borrow_mut();
        FREE.with(|f| {
            let mut free = f.borrow_mut();
            if let Some(i) = free.pop() {
                heap[i] = Some(v);
                return (i + 1) as i64;
            }
            heap.push(Some(v));
            heap.len() as i64
        })
    });
    owner_insert(h);
    root_push(h);
    h
}

pub fn get_value(handle: i64) -> Result<Value> {
    if handle <= 0 {
        return Err(Error::Runtime {
            message: format!("bad heap handle {handle}"),
        });
    }
    let local = HEAP.with(|h| {
        h.borrow()
            .get((handle as usize) - 1)
            .and_then(|s| s.clone())
    });
    match local {
        Some(v) => Ok(v),
        None if owned_by_other_worker(handle) => Err(Error::Runtime {
            message: format!(
                "E502: heap handle {handle} belongs to another OS thread (Send / shared heap unsupported)"
            ),
        }),
        None => Err(Error::Runtime {
            message: format!("dangling heap handle {handle}"),
        }),
    }
}

pub fn intern_cstring(s: &str) -> *const u8 {
    // Embedded NUL would truncate in C ABI — strip so interned buffers stay well-formed.
    let c = CString::new(s.replace('\0', "")).unwrap_or_default();
    let ptr = c.as_ptr() as *const u8;
    let key = ptr as usize;
    CSTRINGS.with(|cell| cell.borrow_mut().push(c));
    CSTRING_PTRS.with(|p| {
        p.borrow_mut().insert(key);
    });
    ptr
}

fn read_interned_cstr(ptr: *const u8) -> Option<String> {
    if ptr.is_null() {
        return Some(String::new());
    }
    let key = ptr as usize;
    let ok = CSTRING_PTRS.with(|p| p.borrow().contains(&key));
    if !ok {
        set_err("cstr: pointer not interned (foreign / non-NUL buffer refused)".into());
        return None;
    }
    // SAFETY: pointer came from our CString arena and is still alive in CSTRINGS.
    let s = unsafe { CStr::from_ptr(ptr as *const i8) };
    Some(s.to_string_lossy().into_owned())
}

pub fn value_from_cstr(ptr: *const u8) -> Value {
    Value::Str(read_interned_cstr(ptr).unwrap_or_default())
}

fn emit_line(prefix: &str, ptr: *const u8) {
    let Some(body) = read_interned_cstr(ptr) else {
        return;
    };
    if ptr.is_null() {
        return;
    }
    let line = if prefix.is_empty() {
        body
    } else {
        format!("{prefix}{body}")
    };
    PRINT_CAPTURE.with(|cell| {
        let mut guard = cell.borrow_mut();
        if let Some(buf) = guard.as_mut() {
            buf.extend_from_slice(line.as_bytes());
            buf.push(b'\n');
        } else {
            let _ = writeln!(io::stdout(), "{line}");
        }
    });
}

pub fn http_get_url(url: &str) -> Result<String> {
    if let Some(rest) = url.strip_prefix("https://") {
        return https_get_url(rest);
    }
    let rest = url
        .strip_prefix("http://")
        .ok_or_else(|| Error::Runtime {
            message: "http_get expects http:// or https:// URL".into(),
        })?;
    cleartext_http_get(rest)
}

fn cleartext_http_get(rest: &str) -> Result<String> {
    let (host_port, path) = match rest.split_once('/') {
        Some((h, p)) => (h, format!("/{p}")),
        None => (rest, "/".into()),
    };
    let addr = if host_port.contains(':') {
        host_port.to_string()
    } else {
        format!("{host_port}:80")
    };
    let mut stream = TcpStream::connect(&addr).map_err(|e| Error::Runtime {
        message: format!("http_get connect: {e}"),
    })?;
    let host = host_port.split(':').next().unwrap_or(host_port);
    let req = format!("GET {path} HTTP/1.0\r\nHost: {host}\r\nConnection: close\r\n\r\n");
    stream
        .write_all(req.as_bytes())
        .map_err(|e| Error::Runtime {
            message: format!("http_get write: {e}"),
        })?;
    let mut buf = String::new();
    stream
        .read_to_string(&mut buf)
        .map_err(|e| Error::Runtime {
            message: format!("http_get read: {e}"),
        })?;
    Ok(strip_http_headers(&buf))
}

fn https_get_url(rest: &str) -> Result<String> {
    let url = format!("https://{rest}");
    ureq::get(&url)
        .call()
        .map_err(|e| Error::Runtime {
            message: format!("https_get: {e}"),
        })?
        .into_string()
        .map_err(|e| Error::Runtime {
            message: format!("https_get body: {e}"),
        })
}

fn strip_http_headers(buf: &str) -> String {
    if let Some(idx) = buf.find("\r\n\r\n") {
        buf[idx + 4..].to_string()
    } else {
        buf.to_string()
    }
}

/// Alias used by eval/vm.
pub fn http_get(url: &str) -> Result<String> {
    http_get_url(url)
}

pub mod abi {
    use super::*;

    #[inline]
    fn stop_i64() -> bool {
        if host_aborted() {
            return true;
        }
        false
    }
    #[inline]
    fn stop_unit() -> bool {
        host_aborted()
    }
    #[inline]
    fn stop_ptr() -> bool {
        host_aborted()
    }


    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_box_int(n: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        box_value(Value::Int(n))
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_box_bool(b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        box_value(Value::Bool(b != 0))
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_box_str(ptr: *const u8) -> i64 {
        if stop_i64() {
            return 0;
        }

        box_value(value_from_cstr(ptr))
    }

    /// #37 — register a compiler-emitted **static** string literal (NUL
    /// terminated, process lifetime) so the cstr provenance guard in
    /// `read_interned_cstr` accepts it. AOT codegen calls this for every
    /// `.rodata` string reference (the literal lives in the object, not the
    /// host intern arena); native/eval pass already-interned pointers and
    /// never need it. Idempotent. Contract: the pointer MUST outlive the
    /// process — never pass heap or foreign buffers here.
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_cstr_trust(ptr: *const u8) -> *const u8 {
        if stop_ptr() {
            return ptr;
        }
        if !ptr.is_null() {
            CSTRING_PTRS.with(|p| {
                p.borrow_mut().insert(ptr as usize);
            });
        }
        ptr
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_box_unit() -> i64 {
        if stop_i64() {
            return 0;
        }

        box_value(Value::Unit)
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_unbox_int(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(h) {
            Ok(Value::Int(n)) => n,
            Ok(_) => {
                set_err("unbox_int: not Int".into());
                0
            }
            Err(e) => {
                set_err(e.to_string());
                0
            }
        }
    }
    /// Soft `/` for native/AOT — same defined error as eval/vm (`division by zero`).
    ///
    /// F-TL-17 profile note: soft-fail branches (b==0, i64::MIN/-1) keep this in Rust;
    /// pure arithmetic twin moved to C as `lyn_kernel_i64_add` (`runtime/lyn_kernels.c`,
    /// measured in `docs/KERNEL_PERF.md` / `kernel_profile`).
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_int_div(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        if b == 0 {
            set_err("division by zero".into());
            0
        } else if a == i64::MIN && b == -1 {
            // Defined soft-fail — Rust/LLVM would overflow/abort on i64::MIN / -1.
            set_err("E513: integer overflow in `div`".into());
            0
        } else {
            a / b
        }
    }

    /// #31 — checked i64 add: overflow is an E513 soft-fail (parity with the
    /// tree-walk eval and VM, which raise E513 instead of wrapping).
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_int_add(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }
        match a.checked_add(b) {
            Some(n) => n,
            None => {
                set_err("E513: integer overflow in `add`".into());
                0
            }
        }
    }

    /// #31 — checked i64 sub (see `lyn_int_add`).
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_int_sub(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }
        match a.checked_sub(b) {
            Some(n) => n,
            None => {
                set_err("E513: integer overflow in `sub`".into());
                0
            }
        }
    }

    /// #31 — checked i64 mul (see `lyn_int_add`).
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_int_mul(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }
        match a.checked_mul(b) {
            Some(n) => n,
            None => {
                set_err("E513: integer overflow in `mul`".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_unbox_bool(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(h) {
            Ok(Value::Bool(b)) => i64::from(b),
            Ok(Value::Int(n)) => n,
            _ => 0,
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_str_ptr(h: i64) -> *const u8 {
        if stop_ptr() {
            return std::ptr::null();
        }

        match get_value(h) {
            Ok(Value::Str(s)) => intern_cstring(&s),
            _ => {
                set_err("str_ptr: not Str".into());
                std::ptr::null()
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_list_new() -> i64 {
        if stop_i64() {
            return 0;
        }

        box_value(Value::List(Vec::new()))
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_list_push(list: i64, elem: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match (get_value(list), get_value(elem)) {
            (Ok(Value::List(mut xs)), Ok(v)) => {
                xs.push(v);
                box_value(Value::List(xs))
            }
            (Err(e), _) | (_, Err(e)) => {
                set_err(e.to_string());
                0
            }
            _ => {
                set_err("list_push: bad args".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_list_len(list: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(list) {
            Ok(Value::List(xs)) => box_value(Value::Int(xs.len() as i64)),
            _ => {
                set_err("list_len: not List".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_list_get(list: i64, idx: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let i = match get_value(idx) {
            Ok(Value::Int(n)) => n,
            _ => {
                set_err("list_get: idx not Int".into());
                return 0;
            }
        };
        match get_value(list) {
            Ok(Value::List(xs)) => {
                if i < 0 || i as usize >= xs.len() {
                    set_err(format!(
                        "list_get: index {i} out of bounds (len {})",
                        xs.len()
                    ));
                    return 0;
                }
                box_value(xs[i as usize].clone())
            }
            _ => {
                set_err("list_get: not List".into());
                0
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_record_new(name: *const u8) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Value::Str(name) = value_from_cstr(name) else {
            return 0;
        };
        box_value(Value::Record {
            name,
            fields: HashMap::new(),
        })
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_record_set(rec: i64, field: *const u8, val: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let field = match value_from_cstr(field) {
            Value::Str(s) => s,
            _ => return 0,
        };
        match (get_value(rec), get_value(val)) {
            (Ok(Value::Record { name, mut fields }), Ok(v)) => {
                fields.insert(field, v);
                box_value(Value::Record { name, fields })
            }
            (Err(e), _) | (_, Err(e)) => {
                set_err(e.to_string());
                0
            }
            _ => {
                set_err("record_set: bad args".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_record_name(rec: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(rec) {
            Ok(Value::Record { name, .. }) => box_value(Value::Str(name)),
            _ => {
                set_err("record_name: not Record".into());
                0
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_record_get(rec: i64, field: *const u8) -> i64 {
        if stop_i64() {
            return 0;
        }

        let field = match value_from_cstr(field) {
            Value::Str(s) => s,
            _ => return 0,
        };
        match get_value(rec) {
            Ok(Value::Record { fields, .. }) => match fields.get(&field) {
                Some(v) => box_value(v.clone()),
                None => {
                    set_err(format!("missing field {field}"));
                    0
                }
            },
            _ => {
                set_err("record_get: not Record".into());
                0
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_eq(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match (get_value(a), get_value(b)) {
            (Ok(x), Ok(y)) => box_value(Value::Bool(x == y)),
            _ => box_value(Value::Bool(false)),
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_str_int(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(h) {
            Ok(Value::Int(n)) => box_value(Value::Str(n.to_string())),
            _ => {
                set_err("str_int: not Int".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_str_len(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match get_value(h) {
            Ok(Value::Str(s)) => box_value(Value::Int(s.chars().count() as i64)),
            _ => {
                set_err("str_len: not Str".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_str_concat(a: i64, b: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        match (get_value(a), get_value(b)) {
            (Ok(Value::Str(x)), Ok(Value::Str(y))) => box_value(Value::Str(format!("{x}{y}"))),
            _ => {
                set_err("str_concat: need Str, Str".into());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_str_slice(h: i64, start: i64, end: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let (Ok(Value::Str(s)), Ok(Value::Int(start)), Ok(Value::Int(end))) =
            (get_value(h), get_value(start), get_value(end))
        else {
            set_err("str_slice: bad args".into());
            return 0;
        };
        let chars: Vec<char> = s.chars().collect();
        let n = chars.len() as i64;
        let start = start.clamp(0, n) as usize;
        let end = end.clamp(0, n) as usize;
        if start > end {
            set_err("str_slice: start > end".into());
            return 0;
        }
        box_value(Value::Str(chars[start..end].iter().collect()))
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_qalloc() -> i64 {
        if stop_i64() {
            return 0;
        }

        match crate::quantum::qalloc() {
            Ok(n) => box_value(Value::Int(n)),
            Err(e) => {
                set_err(e.to_string());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_q_h(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Int(q)) = get_value(h) else {
            set_err("h: not Qubit".into());
            return 0;
        };
        if let Err(e) = crate::quantum::h(q) {
            set_err(e.to_string());
        }
        box_value(Value::Unit)
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_q_x(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Int(q)) = get_value(h) else {
            set_err("x: not Qubit".into());
            return 0;
        };
        if let Err(e) = crate::quantum::x(q) {
            set_err(e.to_string());
        }
        box_value(Value::Unit)
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_q_measure(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Int(q)) = get_value(h) else {
            set_err("measure: not Qubit".into());
            return 0;
        };
        match crate::quantum::measure(q) {
            Ok(n) => box_value(Value::Int(n)),
            Err(e) => {
                set_err(e.to_string());
                0
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_read_file(path: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Str(path)) = get_value(path) else {
            set_err("read_file: not Str".into());
            return 0;
        };
        match std::fs::read_to_string(&path) {
            Ok(s) => box_value(Value::Str(s)),
            Err(e) => {
                set_err(format!("read_file: {e}"));
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_write_file(path: i64, content: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let (Ok(Value::Str(path)), Ok(Value::Str(content))) =
            (get_value(path), get_value(content))
        else {
            set_err("write_file: bad args".into());
            return 0;
        };
        if let Err(e) = std::fs::write(&path, &content) {
            set_err(format!("write_file: {e}"));
            return 0;
        }
        box_value(Value::Unit)
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_http_get(url: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Str(url)) = get_value(url) else {
            set_err("http_get: not Str".into());
            return 0;
        };
        match super::http_get_url(&url) {
            Ok(s) => box_value(crate::boundary::foreign(Value::Str(s))),
            Err(e) => {
                set_err(e.to_string());
                0
            }
        }
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_sleep_ms(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Int(ms)) = get_value(h) else {
            set_err("sleep_ms: not Int".into());
            return 0;
        };
        let ms = ms.clamp(0, 60_000) as u64;
        thread::sleep(Duration::from_millis(ms));
        box_value(Value::Unit)
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_task_spawn_sleep(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Int(ms)) = get_value(h) else {
            set_err("task_spawn_sleep: not Int".into());
            return 0;
        };
        let id = crate::task::spawn_sleep_ms(ms.clamp(0, 60_000) as u64);
        box_value(Value::Task(id))
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_task_wrap(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(v) = get_value(h) else {
            set_err("task_wrap: bad handle".into());
            return 0;
        };
        // Detach completed value onto a thread so await still joins.
        let id = crate::task::spawn_work(move || Ok((v, Vec::new())));
        box_value(Value::Task(id))
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_gc(root: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let freed = if root > 0 {
            gc_collect(&[root])
        } else {
            gc_collect_auto()
        };
        // Avoid re-entrancy noise: allocate Int without going through autogc root spam.
        let h = {
            let v = Value::Int(freed as i64);
            HEAP.with(|h| {
                let mut heap = h.borrow_mut();
                FREE.with(|f| {
                    let mut free = f.borrow_mut();
                    if let Some(i) = free.pop() {
                        heap[i] = Some(v);
                        return (i + 1) as i64;
                    }
                    heap.push(Some(v));
                    heap.len() as i64
                })
            })
        };
        root_push(h);
        h
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_root_checkpoint() -> i64 {
        if stop_i64() {
            return 0;
        }

        root_checkpoint() as i64
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_root_push(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        root_push(h);
        h
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_root_restore(n: i64) {
        if stop_unit() {
            return;
        }

        root_restore(n.max(0) as usize);
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_task_await(h: i64) -> i64 {
        if stop_i64() {
            return 0;
        }

        let Ok(Value::Task(id)) = get_value(h) else {
            set_err("task_await: not Task".into());
            return 0;
        };
        match crate::task::await_task(id) {
            Ok((v, buf)) => {
                if !buf.is_empty() {
                    PRINT_CAPTURE.with(|cell| {
                        if let Some(cap) = cell.borrow_mut().as_mut() {
                            cap.extend_from_slice(&buf);
                        } else {
                            let _ = io::stdout().write_all(&buf);
                        }
                    });
                }
                box_value(v)
            }
            Err(e) => {
                set_err(e.to_string());
                0
            }
        }
    }

    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_print(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_page_title(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("title: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_heading(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("# ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_text(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_set_bg(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("style bg: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_set_fg(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("style fg: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_set_accent(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("style accent: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_button(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("button: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_on_click(ptr: *const u8) {
        if stop_unit() {
            return;
        }

        emit_line("on_click: ", ptr);
    }
    #[unsafe(no_mangle)]
    pub extern "C" fn lyn_assert(cond: i64) {
        if stop_unit() {
            return;
        }

        if cond == 0 {
            ASSERT_FAILED.with(|c| c.set(true));
        }
    }
}
