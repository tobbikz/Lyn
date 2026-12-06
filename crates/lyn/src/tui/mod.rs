//! TUI kit surface for Lyn — implementation lives in the `lyn-tui` crate.
//!
//! Zap/`result.*` dict bridge stays here so the TUI library has no SQL/Studio deps.

pub use lyn_tui::{
    aside, clear, focus, footer, footer_brand, header_right, is_dirty, layout, line, list_row,
    masthead, modal, modal_clear, modal_open, modal_results, paint_to_buffer, pane, present_dump,
    present_text, request_animate, reset, results_grid, scan, scan_line, scan_line_indent,
    section, sql_edit_line, sql_line, set_results_provider, spinner, status, studio_split,
    studio_top_pct, tabs,
    theme, title, wants_animate, Buffer, ModalState, Palette, ResultsProvider,
};

use crate::batch;

fn result_dict_provider() -> (String, Vec<String>, Vec<Vec<String>>, Vec<String>, i64, i64) {
    let meta = batch::dict_get("result.meta").unwrap_or_else(|| "F5 run".into());
    let meta = if meta.is_empty() {
        "F5 run".into()
    } else {
        meta
    };
    let headers_tsv = batch::dict_get("result.headers").unwrap_or_default();
    let headers: Vec<String> = if headers_tsv.is_empty() {
        Vec::new()
    } else {
        headers_tsv.split('\t').map(str::to_string).collect()
    };
    let nrows: i64 = batch::dict_get("result.nrows")
        .and_then(|s| s.parse().ok())
        .unwrap_or(0);
    let mut rows = Vec::new();
    for i in 0..nrows {
        let tsv = batch::dict_get(&format!("result.row.{i}")).unwrap_or_default();
        rows.push(tsv.split('\t').map(str::to_string).collect());
    }
    let mut lines = Vec::new();
    if headers.is_empty() {
        let nl: i64 = batch::dict_get("result.nlines")
            .and_then(|s| s.parse().ok())
            .unwrap_or(0);
        for i in 0..nl {
            lines.push(batch::dict_get(&format!("result.line.{i}")).unwrap_or_default());
        }
    }
    let crow: i64 = batch::dict_get("studio.cur_row")
        .and_then(|s| s.parse().ok())
        .unwrap_or(0);
    let ccol: i64 = batch::dict_get("studio.cur_col")
        .and_then(|s| s.parse().ok())
        .unwrap_or(0);
    (meta, headers, rows, lines, crow, ccol)
}

/// Install Zap/result dict → grid provider (idempotent).
pub fn ensure_results_bridge() {
    set_results_provider(Some(result_dict_provider));
}
