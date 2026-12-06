//! F-TL-17 S11 — profile ≥1 C kernel vs Rust; evidence for KERNEL_PERF.md.

use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::Instant;

use crate::error::{Error, Result};

const ITERS: u64 = 2_000_000;

#[derive(Debug, Clone, serde::Serialize)]
pub struct KernelProfile {
    pub kernel: String,
    pub iters: u64,
    pub rust_ns: u128,
    pub c_ns: u64,
    pub rust_acc: i64,
    pub c_acc: i64,
    pub note: String,
}

fn workspace_runtime_dir() -> PathBuf {
    // Prefer CARGO_MANIFEST_DIR/../../runtime (crates/lyn → repo root)
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let root = manifest
        .parent()
        .and_then(|p| p.parent())
        .unwrap_or(manifest.as_path());
    root.join("runtime")
}

fn rust_i64_add_loop(iters: u64) -> (u128, i64) {
    let t0 = Instant::now();
    let mut acc: i64 = 0;
    for i in 0..iters {
        acc = acc.wrapping_add((i & 7) as i64);
    }
    // prevent elision
    std::hint::black_box(acc);
    (t0.elapsed().as_nanos(), acc)
}

/// Compile + run `runtime/lyn_kernels_bench.c`; compare to Rust wrapping_add.
pub fn profile_i64_add_kernel() -> Result<KernelProfile> {
    let runtime = workspace_runtime_dir();
    let bench_c = runtime.join("lyn_kernels_bench.c");
    if !bench_c.is_file() {
        return Err(Error::Runtime {
            message: format!("kernel profile: missing {}", bench_c.display()),
        });
    }

    let out_dir = std::env::temp_dir().join("lyn_kernel_profile");
    let _ = std::fs::create_dir_all(&out_dir);
    let bin = out_dir.join("lyn_kernels_bench");

    let compile = Command::new("cc")
        .args(["-O2", "-std=c11", "-D_POSIX_C_SOURCE=199309L"])
        .arg(&bench_c)
        .arg("-o")
        .arg(&bin)
        .output()
        .map_err(|e| Error::Runtime {
            message: format!("kernel profile: cc spawn: {e}"),
        })?;
    if !compile.status.success() {
        return Err(Error::Runtime {
            message: format!(
                "kernel profile: cc failed ({}): {}",
                compile.status,
                String::from_utf8_lossy(&compile.stderr)
            ),
        });
    }

    let out = Command::new(&bin)
        .output()
        .map_err(|e| Error::Runtime {
            message: format!("kernel profile: run: {e}"),
        })?;
    if !out.status.success() {
        return Err(Error::Runtime {
            message: format!(
                "kernel profile: bench exit {}: {}",
                out.status,
                String::from_utf8_lossy(&out.stderr)
            ),
        });
    }
    let stdout = String::from_utf8_lossy(&out.stdout);
    let (c_ns, c_acc) = parse_c_bench(&stdout)?;

    let (rust_ns, rust_acc) = rust_i64_add_loop(ITERS);
    if rust_acc != c_acc {
        return Err(Error::Runtime {
            message: format!("kernel profile: acc mismatch rust={rust_acc} c={c_acc}"),
        });
    }

    Ok(KernelProfile {
        kernel: "lyn_kernel_i64_add".into(),
        iters: ITERS,
        rust_ns,
        c_ns,
        rust_acc,
        c_acc,
        note: format!(
            "C source {}; annotated host lyn_int_div soft-fail (KERNEL_PERF.md)",
            Path::new("runtime/lyn_kernels.c").display()
        ),
    })
}

pub fn profile_i64_add_kernel_json() -> Result<String> {
    let r = profile_i64_add_kernel()?;
    Ok(serde_json::to_string_pretty(&r).expect("serialize"))
}

fn parse_c_bench(stdout: &str) -> Result<(u64, i64)> {
    // c_ns=… acc=… iters=…
    let mut c_ns = None;
    let mut acc = None;
    for part in stdout.split_whitespace() {
        if let Some(v) = part.strip_prefix("c_ns=") {
            c_ns = Some(v.parse().map_err(|_| Error::Runtime {
                message: format!("bad c_ns: {v}"),
            })?);
        } else if let Some(v) = part.strip_prefix("acc=") {
            acc = Some(v.parse().map_err(|_| Error::Runtime {
                message: format!("bad acc: {v}"),
            })?);
        }
    }
    match (c_ns, acc) {
        (Some(n), Some(a)) => Ok((n, a)),
        _ => Err(Error::Runtime {
            message: format!("kernel profile: parse failed: {stdout:?}"),
        }),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn profiles_c_kernel_vs_rust() {
        let r = profile_i64_add_kernel().expect("profile");
        assert_eq!(r.kernel, "lyn_kernel_i64_add");
        assert!(r.rust_ns > 0);
        assert!(r.c_ns > 0);
        assert_eq!(r.rust_acc, r.c_acc);
    }
}
