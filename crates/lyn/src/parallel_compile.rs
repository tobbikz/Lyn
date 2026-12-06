//! F-TL-19 S13 — parallel compile spike on ≥2 units (design + measured wall).

use std::path::{Path, PathBuf};
use std::thread;
use std::time::Instant;

use crate::error::{Error, Result};

#[derive(Debug, Clone, serde::Serialize)]
pub struct UnitResult {
    pub path: String,
    pub ok: bool,
    pub module: Option<String>,
    pub error: Option<String>,
    pub wall_ns: u128,
}

#[derive(Debug, Clone, serde::Serialize)]
pub struct ParallelCompileReport {
    pub units: usize,
    pub serial_ns: u128,
    pub parallel_ns: u128,
    pub speedup_x: f64,
    pub serial: Vec<UnitResult>,
    pub parallel: Vec<UnitResult>,
    pub note: String,
}

fn compile_one(path: &Path) -> UnitResult {
    let t0 = Instant::now();
    let path_s = path.display().to_string();
    match crate::check_path(path) {
        Ok(m) => UnitResult {
            path: path_s,
            ok: true,
            module: Some(m.name),
            error: None,
            wall_ns: t0.elapsed().as_nanos(),
        },
        Err(e) => UnitResult {
            path: path_s,
            ok: false,
            module: None,
            error: Some(e.to_string()),
            wall_ns: t0.elapsed().as_nanos(),
        },
    }
}

/// Serial then parallel check of ≥2 `.lyn` paths; reports wall-clock speedup.
pub fn spike_parallel_compile(paths: &[PathBuf]) -> Result<ParallelCompileReport> {
    if paths.len() < 2 {
        return Err(Error::Runtime {
            message: "parallel-compile: need ≥2 units".into(),
        });
    }

    let t_serial = Instant::now();
    let serial: Vec<UnitResult> = paths.iter().map(|p| compile_one(p)).collect();
    let serial_ns = t_serial.elapsed().as_nanos();

    let t_par = Instant::now();
    let handles: Vec<_> = paths
        .iter()
        .cloned()
        .map(|p| thread::spawn(move || compile_one(&p)))
        .collect();
    let mut parallel = Vec::with_capacity(handles.len());
    for h in handles {
        parallel.push(h.join().map_err(|_| Error::Runtime {
            message: "parallel-compile: worker panicked".into(),
        })?);
    }
    let parallel_ns = t_par.elapsed().as_nanos();

    if serial.iter().any(|u| !u.ok) || parallel.iter().any(|u| !u.ok) {
        let err = serial
            .iter()
            .chain(parallel.iter())
            .find(|u| !u.ok)
            .and_then(|u| u.error.clone())
            .unwrap_or_else(|| "unit failed".into());
        return Err(Error::Runtime {
            message: format!("parallel-compile: {err}"),
        });
    }

    let speedup = if parallel_ns == 0 {
        0.0
    } else {
        serial_ns as f64 / parallel_ns as f64
    };

    Ok(ParallelCompileReport {
        units: paths.len(),
        serial_ns,
        parallel_ns,
        speedup_x: speedup,
        serial,
        parallel,
        note: "S13 spike — parse+check units on threads; see PARALLEL_COMPILE.md".into(),
    })
}

pub fn spike_parallel_compile_json(paths: &[PathBuf]) -> Result<String> {
    let r = spike_parallel_compile(paths)?;
    Ok(serde_json::to_string_pretty(&r).expect("serialize"))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn corpus(name: &str) -> PathBuf {
        PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("../../corpus")
            .join(name)
    }

    #[test]
    fn spike_two_units() {
        let paths = vec![corpus("hello.lyn"), corpus("trace_smoke.lyn")];
        let r = spike_parallel_compile(&paths).expect("spike");
        assert_eq!(r.units, 2);
        assert!(r.serial_ns > 0);
        assert!(r.parallel_ns > 0);
        assert!(r.serial.iter().all(|u| u.ok));
        assert!(r.parallel.iter().all(|u| u.ok));
    }
}
