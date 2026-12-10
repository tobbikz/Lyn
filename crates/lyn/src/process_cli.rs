//! Honest OS primitives for Lyn programs (spawn CLI, env, soft file read, mkdir).
//! Not Zap product logic — register via [`ensure_os_kit`].

use std::collections::HashMap;
use std::io::Read;
use std::path::PathBuf;
use std::process::{Command, Stdio};
use std::sync::atomic::{AtomicBool, Ordering};
use std::thread;
use std::time::Duration;

use crate::ast::{Effect, Type};
use crate::error::Result;
use crate::eval::Value;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

/// Esc / host cancel during [`cli_run_env`] wait loop.
static CLI_CANCEL: AtomicBool = AtomicBool::new(false);

pub fn cli_request_cancel() {
    CLI_CANCEL.store(true, Ordering::SeqCst);
}

pub fn cli_clear_cancel() {
    CLI_CANCEL.store(false, Ordering::SeqCst);
}

pub fn which_tool(tool: &str) -> String {
    which_on_path(tool)
}

fn which_on_path(tool: &str) -> String {
    let name = tool.trim();
    if name.is_empty() {
        return String::new();
    }
    match Command::new("which").arg(name).output() {
        Ok(o) if o.status.success() => String::from_utf8_lossy(&o.stdout).trim().to_string(),
        _ => String::new(),
    }
}

fn resolve_cli(tool: &str) -> String {
    let w = which_on_path(tool);
    if !w.is_empty() {
        return w;
    }
    let name = tool.trim();
    if name.is_empty() {
        return String::new();
    }
    for prefix in [
        "/usr/bin/",
        "/usr/local/bin/",
        "/opt/homebrew/bin/",
        "/usr/pgsql-16/bin/",
        "/usr/pgsql-15/bin/",
        "/usr/pgsql-14/bin/",
    ] {
        let p = format!("{prefix}{name}");
        if PathBuf::from(&p).is_file() {
            return p;
        }
    }
    String::new()
}

fn poll_cancel_key() -> bool {
    use crossterm::event::{self, Event, KeyCode, KeyEventKind};
    match event::poll(Duration::from_millis(0)) {
        Ok(true) => match event::read() {
            Ok(Event::Key(k)) if k.kind == KeyEventKind::Press => {
                matches!(k.code, KeyCode::Esc)
                    || (k.modifiers.contains(crossterm::event::KeyModifiers::CONTROL)
                        && matches!(k.code, KeyCode::Char('c') | KeyCode::Char('C')))
            }
            _ => false,
        },
        _ => false,
    }
}

/// `argv_blob`: args separated by ASCII RS (`\x1e`) so values may contain newlines
/// (e.g. `psql -c` SQL). Legacy newline-separated blobs still work if no RS present.
/// `env_blob`: newline-separated `KEY=value`. Prefixed `err:` on failure.
/// Esc (or Ctrl-C) during wait → `err:cancelled`.
pub fn cli_run_env(cwd: &str, tool: &str, argv_blob: &str, env_blob: &str) -> String {
    let bin = resolve_cli(tool);
    if bin.is_empty() {
        return format!("err:{tool}: not found on PATH");
    }
    let args: Vec<&str> = if argv_blob.contains('\u{1e}') {
        argv_blob
            .split('\u{1e}')
            .map(str::trim)
            .filter(|s| !s.is_empty())
            .collect()
    } else {
        argv_blob
            .lines()
            .map(|s| s.trim())
            .filter(|s| !s.is_empty())
            .collect()
    };
    let mut cmd = Command::new(&bin);
    cmd.args(&args)
        .stdin(Stdio::null())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    let cwd = cwd.trim();
    if !cwd.is_empty() {
        cmd.current_dir(cwd);
    }
    for line in env_blob.lines() {
        let line = line.trim();
        if line.is_empty() {
            continue;
        }
        if let Some((k, v)) = line.split_once('=') {
            cmd.env(k.trim(), v);
        }
    }

    cli_clear_cancel();
    let mut child = match cmd.spawn() {
        Ok(c) => c,
        Err(e) => return format!("err:{tool}: {e}"),
    };

    let mut stdout_pipe = child.stdout.take();
    let mut stderr_pipe = child.stderr.take();
    let stdout_h = thread::spawn(move || {
        let mut buf = String::new();
        if let Some(mut r) = stdout_pipe.take() {
            let _ = r.read_to_string(&mut buf);
        }
        buf
    });
    let stderr_h = thread::spawn(move || {
        let mut buf = String::new();
        if let Some(mut r) = stderr_pipe.take() {
            let _ = r.read_to_string(&mut buf);
        }
        buf
    });

    let status = loop {
        if CLI_CANCEL.load(Ordering::SeqCst) || poll_cancel_key() {
            let _ = child.kill();
            let _ = child.wait();
            let _ = stdout_h.join();
            let _ = stderr_h.join();
            return "err:cancelled".into();
        }
        match child.try_wait() {
            Ok(Some(st)) => break st,
            Ok(None) => thread::sleep(Duration::from_millis(40)),
            Err(e) => {
                let _ = stdout_h.join();
                let _ = stderr_h.join();
                return format!("err:{tool}: {e}");
            }
        }
    };

    let stdout = stdout_h.join().unwrap_or_default();
    let stderr = stderr_h.join().unwrap_or_default();
    if !status.success() {
        let err = stderr.trim();
        if err.is_empty() {
            return format!("err:{tool}: exit {status}");
        }
        return format!("err:{err}");
    }
    let mut text = stdout.trim().to_string();
    if text.is_empty() {
        text = stderr.trim().to_string();
    }
    text
}

pub fn env_get(key: &str) -> String {
    std::env::var(key).unwrap_or_default()
}

/// Read file → contents, or empty if missing/unreadable.
pub fn read_file_soft(path: &str) -> String {
    std::fs::read_to_string(path).unwrap_or_default()
}

/// Write file (create/overwrite). Returns path on success; empty on failure.
pub fn write_file_soft(path: &str, body: &str) -> String {
    match std::fs::write(path, body) {
        Ok(()) => path.to_string(),
        Err(_) => String::new(),
    }
}

/// Create directory (and parents). Returns path; empty string on failure.
pub fn ensure_dir(path: &str) -> String {
    match std::fs::create_dir_all(path) {
        Ok(()) => path.to_string(),
        Err(_) => String::new(),
    }
}

fn es<'a>(values: &'a [Value], n: &str) -> crate::error::Result<&'a str> {
    match values.first() {
        Some(Value::Str(s)) => Ok(s.as_str()),
        _ => Err(crate::error::Error::Runtime {
            message: format!("{n} expects Str"),
        }),
    }
}

fn dispatch(name: &str, values: &[Value], _out: &mut dyn std::io::Write) -> Result<Value> {
    Ok(match name {
        "cli_run_env" => {
            let cwd = es(values, name)?;
            let tool = match values.get(1) {
                Some(Value::Str(s)) => s.as_str(),
                _ => {
                    return Err(crate::error::Error::Runtime {
                        message: "cli_run_env expects 4 Strs".into(),
                    })
                }
            };
            let argv = match values.get(2) {
                Some(Value::Str(s)) => s.as_str(),
                _ => {
                    return Err(crate::error::Error::Runtime {
                        message: "cli_run_env expects 4 Strs".into(),
                    })
                }
            };
            let envb = match values.get(3) {
                Some(Value::Str(s)) => s.as_str(),
                _ => {
                    return Err(crate::error::Error::Runtime {
                        message: "cli_run_env expects 4 Strs".into(),
                    })
                }
            };
            Value::Str(cli_run_env(cwd, tool, argv, envb))
        }
        "cli_request_cancel" => {
            cli_request_cancel();
            Value::Unit
        }
        "env_get" => Value::Str(env_get(es(values, name)?)),
        "read_file_soft" => Value::Str(read_file_soft(es(values, name)?)),
        "write_file_soft" => {
            let path = es(values, name)?;
            let body = match values.get(1) {
                Some(Value::Str(s)) => s.as_str(),
                _ => {
                    return Err(crate::error::Error::Runtime {
                        message: "write_file_soft expects (Str path, Str body)".into(),
                    })
                }
            };
            Value::Str(write_file_soft(path, body))
        }
        "ensure_dir" => Value::Str(ensure_dir(es(values, name)?)),
        other => {
            return Err(crate::error::Error::Runtime {
                message: format!("os kit: unhandled `{other}`"),
            })
        }
    })
}

/// Register OS builtins (eval+vm via host kit). Idempotent.
pub fn register_os_kit() -> Result<()> {
    let builtins = vec![
        Builtin {
            name: "cli_run_env",
            params: &[Type::Str, Type::Str, Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "cli_request_cancel",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "env_get",
            params: &[Type::Str],
            ret: Type::Str,
            // #45: env vars are not the filesystem — `/io` stays intentional
            // (documented in the issue + CONTRACTS); file builtins below need `/fs`.
            effects: &[Effect::Io],
        },
        // #45: file access requires the `/fs` capability (declare-to-pay,
        // F-AG-05/F-AG-11). Programs that only declare `/io` now get E301.
        Builtin {
            name: "read_file_soft",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Fs],
        },
        Builtin {
            name: "write_file_soft",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Fs],
        },
        Builtin {
            name: "ensure_dir",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Fs],
        },
    ];
    let handler: HostHandler = dispatch;
    let mut handlers: HashMap<String, HostHandler> = HashMap::new();
    for b in &builtins {
        handlers.insert(b.name.to_string(), handler);
    }
    register_kit(builtins, handlers)
}

/// Ensure OS kit is registered (safe to call from every check/run entry).
/// Kits are thread-local; always re-register (idempotent) so parallel tests /
/// `reset_kits` cannot leave a thread without OS builtins.
pub fn ensure_os_kit() {
    let _ = register_os_kit();
    let _ = crate::zap_compat::register_zap_compat_kit();
    let _ = crate::polyglot::register_polyglot_kit();
    let _ = crate::frameworks::register_frameworks_kit();
    let _ = crate::quantum_kits::register_quantum_kits();
    let _ = crate::domain_kits::register_domain_kits();
    crate::tui::ensure_results_bridge();
}

/// Clear Zap session dict prefixes (tests / reset between runs).
pub fn session_reset() {
    crate::batch::dict_remove_prefix("result.");
    crate::batch::dict_remove_prefix("db.");
    crate::batch::dict_remove_prefix("conn.");
    crate::batch::dict_remove_prefix("src.");
}
