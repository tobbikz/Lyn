//! REA bridge — host-side reverse-engineering for AI agents.
//!
//! Not language opcodes: shells out to the `rea` CLI (or stub) and returns
//! machine-readable Evidence JSON. Declare effect `! rea` on callers.

use std::env;
use std::path::Path;
use std::process::Command;

use crate::error::{Error, Result};

const STUB_JSON: &str = r#"{"lyn_rea":"stub","ok":true,"note":"LYN_REA_STUB=1 — no real REA invocation","evidence":[]}"#;

thread_local! {
    static FORCE_STUB: std::cell::Cell<bool> = const { std::cell::Cell::new(false) };
}

/// Test helper: force stub without touching process env (edition 2024).
pub fn force_stub(on: bool) {
    FORCE_STUB.with(|c| c.set(on));
}

/// True if a REA CLI appears runnable (or stub mode is on).
pub fn available() -> bool {
    if stub_mode() {
        return true;
    }
    resolve_bin().is_some()
}

fn stub_mode() -> bool {
    if FORCE_STUB.with(|c| c.get()) {
        return true;
    }
    matches!(
        env::var("LYN_REA_STUB").as_deref(),
        Ok("1") | Ok("true") | Ok("yes")
    )
}

fn resolve_bin() -> Option<String> {
    if let Ok(p) = env::var("LYN_REA_BIN") {
        if !p.is_empty() {
            return Some(p);
        }
    }
    which("rea")
}

fn which(name: &str) -> Option<String> {
    let Ok(path) = env::var("PATH") else {
        return None;
    };
    for dir in env::split_paths(&path) {
        let candidate = dir.join(name);
        if candidate.is_file() {
            return Some(candidate.display().to_string());
        }
    }
    None
}

/// Run `rea analyze <path> --format json` (or stub). Returns Evidence JSON text.
pub fn analyze(path: &str) -> Result<String> {
    if stub_mode() {
        return Ok(format!(
            "{{\"lyn_rea\":\"stub\",\"ok\":true,\"path\":{},\"evidence\":[]}}",
            serde_json::to_string(path).unwrap_or_else(|_| "\"?\"".into())
        ));
    }
    let bin = resolve_bin().ok_or_else(|| Error::Runtime {
        message: "REA not available (install `rea` CLI or set LYN_REA_STUB=1 / LYN_REA_BIN)".into(),
    })?;
    let p = Path::new(path);
    if !p.exists() {
        return Err(Error::Runtime {
            message: format!("rea_analyze: path not found: {path}"),
        });
    }
    let out = Command::new(&bin)
        .args(["analyze", path, "--format", "json"])
        .output()
        .map_err(|e| Error::Runtime {
            message: format!("rea invoke failed: {e}"),
        })?;
    if !out.status.success() {
        let err = String::from_utf8_lossy(&out.stderr);
        let stdout = String::from_utf8_lossy(&out.stdout);
        return Err(Error::Runtime {
            message: format!(
                "rea analyze failed (status {:?}): {} {}",
                out.status.code(),
                err.trim(),
                stdout.trim()
            ),
        });
    }
    String::from_utf8(out.stdout).map_err(|e| Error::Runtime {
        message: format!("rea output not utf8: {e}"),
    })
}

/// Agent-facing envelope: availability + optional analyze result.
pub fn bridge_report(path: Option<&str>) -> String {
    let mut v = serde_json::json!({
        "kind": "lyn_rea_bridge",
        "available": available(),
        "stub": stub_mode(),
        "bin": resolve_bin(),
    });
    if let Some(p) = path {
        match analyze(p) {
            Ok(json) => {
                v["ok"] = serde_json::json!(true);
                v["analyze"] = serde_json::from_str(&json)
                    .unwrap_or_else(|_| serde_json::Value::String(json));
            }
            Err(e) => {
                v["ok"] = serde_json::json!(false);
                v["error"] = serde_json::json!(e.to_string());
                v["diagnostic"] = serde_json::to_value(e.to_diagnostic()).unwrap_or_default();
            }
        }
    }
    serde_json::to_string_pretty(&v).unwrap_or_else(|_| STUB_JSON.into())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn stub_analyze_ok() {
        force_stub(true);
        let j = analyze("/tmp/does-not-need-to-exist").unwrap();
        assert!(j.contains("stub"));
        force_stub(false);
    }
}
