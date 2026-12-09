//! F-TL-14 S4 + F-TL-22 — process-isolated foreign call with time + memory caps.
//!
//! Extends F-AG-11: untrusted foreign work runs in a child so hang/OOM/crash
//! does not take down the Lyn runtime.

use std::io::Read;
use std::process::{Command, Stdio};
use std::time::{Duration, Instant};

use crate::error::{Error, Result};

/// Limits for a capped foreign process.
#[derive(Debug, Clone, Copy)]
pub struct FfiLimits {
    pub timeout_ms: u64,
    /// Soft address-space cap (Unix `RLIMIT_AS`). `None` = no mem cap.
    pub memory_bytes: Option<u64>,
}

impl FfiLimits {
    pub fn time_only(timeout_ms: u64) -> Self {
        Self {
            timeout_ms,
            memory_bytes: None,
        }
    }
}

/// Run `program` + `args` with a wall-clock timeout (no memory cap).
pub fn run_capped(program: &str, args: &[&str], timeout_ms: u64) -> Result<String> {
    run_capped_limited(program, args, FfiLimits::time_only(timeout_ms))
}

/// #406: like [`run_capped`] but adds environment variables to the child
/// (used to wire `.lyn-vendor` into `NODE_PATH` / `PYTHONPATH`).
pub fn run_capped_env(
    program: &str,
    args: &[&str],
    timeout_ms: u64,
    extra_env: &[(&str, String)],
) -> Result<String> {
    run_capped_limited_env(program, args, FfiLimits::time_only(timeout_ms), extra_env)
}

/// Run with optional address-space cap (F-TL-22). Returns stdout on success.
pub fn run_capped_limited(program: &str, args: &[&str], limits: FfiLimits) -> Result<String> {
    run_capped_limited_env(program, args, limits, &[])
}

/// Run with optional address-space cap (F-TL-22) + extra child env (#406).
pub fn run_capped_limited_env(
    program: &str,
    args: &[&str],
    limits: FfiLimits,
    extra_env: &[(&str, String)],
) -> Result<String> {
    if limits.timeout_ms == 0 {
        return Err(Error::Runtime {
            message: "E520: ffi sandbox timeout_ms must be > 0".into(),
        });
    }
    if matches!(limits.memory_bytes, Some(0)) {
        return Err(Error::Runtime {
            message: "E524: ffi sandbox memory_bytes must be > 0 when set".into(),
        });
    }

    let mut cmd = Command::new(program);
    cmd.args(args)
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    for (k, v) in extra_env {
        cmd.env(k, v);
    }

    #[cfg(unix)]
    {
        use std::os::unix::process::CommandExt;
        if let Some(bytes) = limits.memory_bytes {
            unsafe {
                cmd.pre_exec(move || apply_rlimit_as(bytes));
            }
        }
    }

    #[cfg(not(unix))]
    if limits.memory_bytes.is_some() {
        return Err(Error::Runtime {
            message: "E524: ffi sandbox memory caps require Unix RLIMIT_AS".into(),
        });
    }

    let mut child = cmd.spawn().map_err(|e| Error::Runtime {
        message: format!("E521: ffi sandbox spawn `{program}`: {e}"),
    })?;

    let deadline = Instant::now() + Duration::from_millis(limits.timeout_ms);
    loop {
        match child.try_wait() {
            Ok(Some(status)) => {
                let mut out = String::new();
                if let Some(mut stdout) = child.stdout.take() {
                    let mut buf = Vec::new();
                    let _ = stdout.read_to_end(&mut buf);
                    out = String::from_utf8_lossy(&buf).into_owned();
                }
                if !status.success() {
                    let mut err = String::new();
                    if let Some(mut stderr) = child.stderr.take() {
                        let mut buf = Vec::new();
                        let _ = stderr.read_to_end(&mut buf);
                        err = String::from_utf8_lossy(&buf).into_owned();
                    }
                    let hint = if limits.memory_bytes.is_some() {
                        " (possible E524 mem-cap / OOM)"
                    } else {
                        ""
                    };
                    return Err(Error::Runtime {
                        message: format!(
                            "E522: ffi sandbox exit {} — {}{hint}",
                            status.code().unwrap_or(-1),
                            err.chars().take(120).collect::<String>()
                        ),
                    });
                }
                return Ok(out);
            }
            Ok(None) => {
                if Instant::now() >= deadline {
                    let _ = child.kill();
                    let _ = child.wait();
                    return Err(Error::Runtime {
                        message: format!(
                            "E523: ffi sandbox timeout after {}ms (foreign hang/kill; Lyn runtime ok)",
                            limits.timeout_ms
                        ),
                    });
                }
                std::thread::sleep(Duration::from_millis(5));
            }
            Err(e) => {
                let _ = child.kill();
                return Err(Error::Runtime {
                    message: format!("E521: ffi sandbox wait: {e}"),
                });
            }
        }
    }
}

#[cfg(unix)]
fn apply_rlimit_as(bytes: u64) -> std::io::Result<()> {
    // Linux RLIMIT_AS=9; macOS RLIMIT_AS=5
    #[cfg(target_os = "linux")]
    const RLIMIT_AS: i32 = 9;
    #[cfg(target_os = "macos")]
    const RLIMIT_AS: i32 = 5;
    #[cfg(not(any(target_os = "linux", target_os = "macos")))]
    const RLIMIT_AS: i32 = 9;

    #[repr(C)]
    struct Rlimit {
        rlim_cur: u64,
        rlim_max: u64,
    }
    unsafe extern "C" {
        fn setrlimit(resource: i32, rlim: *const Rlimit) -> i32;
    }
    let lim = Rlimit {
        rlim_cur: bytes,
        rlim_max: bytes,
    };
    let rc = unsafe { setrlimit(RLIMIT_AS, &lim) };
    if rc != 0 {
        Err(std::io::Error::last_os_error())
    } else {
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn capped_echo_ok() {
        let out = run_capped("echo", &["hi-lyn"], 2000).expect("echo");
        assert!(out.contains("hi-lyn"), "{out}");
    }

    #[test]
    fn capped_hang_times_out_runtime_survives() {
        let err = run_capped("sleep", &["5"], 80).unwrap_err();
        let msg = err.to_string();
        assert!(msg.contains("E523") || msg.contains("timeout"), "{msg}");
        let out = run_capped("echo", &["alive"], 2000).expect("alive");
        assert!(out.contains("alive"));
    }

    #[test]
    #[cfg(unix)]
    fn memory_cap_kills_huge_alloc_runtime_survives() {
        // ~512 MiB attempt under 32 MiB AS — child dies; Lyn continues.
        let limits = FfiLimits {
            timeout_ms: 5000,
            memory_bytes: Some(32 * 1024 * 1024),
        };
        let py = "x = bytearray(512 * 1024 * 1024); print(len(x))";
        let err = run_capped_limited("python3", &["-c", py], limits).unwrap_err();
        let msg = err.to_string();
        assert!(
            msg.contains("E522") || msg.contains("E524") || msg.contains("E523"),
            "{msg}"
        );
        let out = run_capped("echo", &["after-oom"], 2000).expect("alive");
        assert!(out.contains("after-oom"));
    }
}
