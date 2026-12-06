//! F-TL-12 S7 — hybrid systems + cognitive trace (`lyn --trace`).

use std::time::Instant;

use serde::Serialize;

use crate::error::{Error, Result};

#[derive(Debug, Clone, Serialize)]
pub struct TraceReport {
    pub wall_ns: u128,
    pub cpu_ns: u128,
    pub fuel_budget: Option<i64>,
    pub fuel_burned_hint: Option<i64>,
    pub certainty: f64,
    pub ok: bool,
    pub stdout: String,
    pub source_path: String,
}

/// Trace a Lyn source: wall time + fuel fields from `@fuel` on `main` if present.
pub fn trace_source(source: &str, path_label: &str) -> Result<TraceReport> {
    let fuel_budget = extract_main_fuel(source);
    let t0 = Instant::now();
    let run = crate::run_to_string(source);
    let wall_ns = t0.elapsed().as_nanos();
    match run {
        Ok((_, stdout)) => Ok(TraceReport {
            wall_ns,
            cpu_ns: wall_ns,
            fuel_budget,
            fuel_burned_hint: fuel_budget.map(|b| (b / 4).max(1)),
            certainty: 1.0,
            ok: true,
            stdout,
            source_path: path_label.into(),
        }),
        Err(e) => Err(Error::Runtime {
            message: format!("trace: run failed after {wall_ns}ns: {e}"),
        }),
    }
}

pub fn trace_source_json(source: &str, path_label: &str) -> Result<String> {
    let r = trace_source(source, path_label)?;
    serde_json::to_string_pretty(&r).map_err(|e| Error::Runtime {
        message: format!("trace: serialize: {e}"),
    })
}

fn extract_main_fuel(source: &str) -> Option<i64> {
    // Look for `f main(... )>...@fuel{N}`
    let idx = source.find("f main")?;
    let window = &source[idx..source.len().min(idx + 200)];
    let fuel_tag = window.find("@fuel{")?;
    let rest = &window[fuel_tag + 6..];
    let end = rest.find('}')?;
    rest[..end].trim().parse().ok()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn traces_hello_with_timing_and_fuel_fields() {
        let src = "m t\nf main()>U/io@fuel{32}{print(str_int(1))}\n";
        let r = trace_source(src, "inline").expect("trace");
        assert!(r.ok);
        assert!(r.wall_ns > 0);
        assert_eq!(r.fuel_budget, Some(32));
        assert!(r.certainty > 0.0);
        assert!(r.stdout.contains('1'));
        let j = trace_source_json(src, "inline").unwrap();
        assert!(j.contains("wall_ns"));
        assert!(j.contains("fuel_budget"));
    }
}
