//! F-TL-16 S10 — codegen/AOT path bench: tree-walk eval vs Cranelift native.

use std::time::Instant;

use crate::error::{Error, Result};

/// Tiny dense program used when no source is supplied.
pub const DEFAULT_BENCH_SRC: &str = "m bench\nf main()>U/io@fuel{64}{print(str_int(2+3))}\n";

#[derive(Debug, Clone, serde::Serialize)]
pub struct BenchReport {
    pub iters: u32,
    pub eval_ns_total: u128,
    pub native_ns_total: u128,
    pub eval_ns_per_iter: u128,
    pub native_ns_per_iter: u128,
    pub native_faster_x: f64,
    /// #40: true when the "native" side actually bridged to tree-walk eval
    /// (wave1 features) — the ratio is then ~1.0 and is NOT a speedup.
    pub native_bridged: bool,
    pub path: String,
}

/// Time `iters` runs of eval vs `--native` on the same source.
pub fn bench_eval_vs_native(source: &str, iters: u32) -> Result<BenchReport> {
    let iters = iters.max(1);
    // Warmup / correctness
    let (_, eval_out) = crate::run_to_string(source).map_err(|e| Error::Runtime {
        message: format!("bench eval: {e}"),
    })?;
    let (_, native_out) = crate::run_native_to_string(source).map_err(|e| Error::Runtime {
        message: format!("bench native: {e}"),
    })?;
    if eval_out != native_out {
        return Err(Error::Runtime {
            message: format!("bench parity fail eval={eval_out:?} native={native_out:?}"),
        });
    }

    let t0 = Instant::now();
    for _ in 0..iters {
        crate::run_to_string(source)?;
    }
    let eval_ns = t0.elapsed().as_nanos();

    let t1 = Instant::now();
    for _ in 0..iters {
        crate::run_native_to_string(source)?;
    }
    let native_ns = t1.elapsed().as_nanos();

    let eval_per = eval_ns / u128::from(iters);
    let native_per = native_ns / u128::from(iters);
    let faster = if native_per == 0 {
        0.0
    } else {
        eval_per as f64 / native_per as f64
    };

    // #40: label bridge-eval runs so a ~1.0 ratio is not read as a speedup.
    let bridged = crate::native::native_will_bridge(source);
    let path = if bridged {
        "eval vs native — WARNING: native side bridged to eval (wave1 features); \
         ratio ~1.0 is expected and is NOT a codegen speedup"
            .to_string()
    } else {
        "eval vs cranelift-jit (--native); AOT = emit_object + lyn_rt.c (see CODEGEN.md)"
            .into()
    };

    Ok(BenchReport {
        iters,
        eval_ns_total: eval_ns,
        native_ns_total: native_ns,
        eval_ns_per_iter: eval_per,
        native_ns_per_iter: native_per,
        native_faster_x: faster,
        native_bridged: bridged,
        path,
    })
}

pub fn bench_eval_vs_native_json(source: &str, iters: u32) -> Result<String> {
    let r = bench_eval_vs_native(source, iters)?;
    Ok(serde_json::to_string_pretty(&r).expect("serialize"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn bench_reports_both_backends() {
        let r = bench_eval_vs_native(DEFAULT_BENCH_SRC, 3).expect("bench");
        assert!(r.eval_ns_total > 0);
        assert!(r.native_ns_total > 0);
        assert_eq!(r.iters, 3);
    }
}
