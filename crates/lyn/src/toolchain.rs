//! `lyn make` / `lyn make install` — brand-facing toolchain build (hides cargo).

use std::path::{Path, PathBuf};
use std::process::Command;

use crate::cli_ux::{banner, err as ux_err, ok as ux_ok, with_spinner};
use crate::error::{Error, Result};

fn find_repo_root(start: &Path) -> Option<PathBuf> {
    let mut cur = start.to_path_buf();
    loop {
        let marker = cur.join("crates").join("lync").join("Cargo.toml");
        if marker.is_file() {
            return Some(cur);
        }
        if !cur.pop() {
            return None;
        }
    }
}

fn cargo_quiet(root: &Path, args: &[&str]) -> Result<(bool, String)> {
    let out = Command::new("cargo")
        .args(args)
        .current_dir(root)
        .env("CARGO_TERM_COLOR", "never")
        .env("CARGO_TERM_PROGRESS_WHEN", "never")
        .output()
        .map_err(|e| Error::Compile {
            message: format!("lyn make: cargo missing or failed to spawn ({e})"),
        })?;
    let mut buf = String::new();
    buf.push_str(&String::from_utf8_lossy(&out.stdout));
    if !out.stderr.is_empty() {
        if !buf.is_empty() {
            buf.push('\n');
        }
        buf.push_str(&String::from_utf8_lossy(&out.stderr));
    }
    Ok((out.status.success(), buf))
}

/// Build debug `target/debug/lyn` under the Lyn repo.
pub fn make_build(cwd: &Path) -> Result<String> {
    let root = find_repo_root(cwd).ok_or_else(|| Error::Compile {
        message: "lyn make: not inside a Lyn checkout (want crates/lync/)".into(),
    })?;
    banner("make", "toolchain");
    let (ok, log) = with_spinner("compiling", || {
        cargo_quiet(&root, &["build", "-p", "lync", "--bin", "lyn", "--quiet"])
    })?;
    if !ok {
        ux_err("toolchain");
        return Err(Error::Compile {
            message: format!("lyn make failed\n{log}"),
        });
    }
    let bin = root.join("target/debug/lyn");
    ux_ok(&bin.display().to_string());
    Ok(String::new())
}

/// Release-install `lyn` into `~/.local` (or `$LYN_INSTALL_ROOT`).
pub fn make_install(cwd: &Path) -> Result<String> {
    let root = find_repo_root(cwd).ok_or_else(|| Error::Compile {
        message: "lyn make install: not inside a Lyn checkout (want crates/lync/)".into(),
    })?;
    let install_root = std::env::var("LYN_INSTALL_ROOT").unwrap_or_else(|_| {
        dirs_home()
            .map(|h| h.join(".local").to_string_lossy().into_owned())
            .unwrap_or_else(|| "/usr/local".into())
    });
    banner("make", "install");
    let (ok, log) = with_spinner("installing", || {
        cargo_quiet(
            &root,
            &[
                "install",
                "--path",
                "crates/lync",
                "--root",
                &install_root,
                "--force",
                "--quiet",
            ],
        )
    })?;
    if !ok {
        ux_err("install");
        return Err(Error::Compile {
            message: format!("lyn make install failed\n{log}"),
        });
    }
    let bin = PathBuf::from(&install_root).join("bin/lyn");
    ux_ok(&bin.display().to_string());
    Ok(String::new())
}

fn dirs_home() -> Option<PathBuf> {
    std::env::var_os("HOME").map(PathBuf::from)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_repo_from_crate() {
        let here = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
        let root = find_repo_root(&here).expect("repo");
        assert!(root.join("crates/lync/Cargo.toml").is_file());
    }
}
