//! Zap Studio host kit — **not** part of Lyn.
//! Register with `zap_host::register()` before running Zap `.lyn` (see `crates/zap`).

mod admin_tree;
mod packs;
mod compare;
mod db;
mod dispatch;
mod studio;
mod stdlib_studio;
mod tree;

use std::collections::HashMap;

use lyn::host_kits::{register_kit, HostHandler};
use lyn::tui::{set_results_provider, ResultsProvider};

/// Install Zap Studio builtins + handlers into this Lyn process.
pub fn register() {
    let builtins = stdlib_studio::studio_builtins();
    let dispatch: HostHandler = dispatch::studio_call;
    let mut handlers: HashMap<String, HostHandler> = HashMap::new();
    for b in &builtins {
        handlers.insert(b.name.to_string(), dispatch);
    }
    register_kit(builtins, handlers).expect("zap-host kit contract");

    let provider: ResultsProvider = || {
        let meta = db::meta();
        let headers = db::result_columns();
        let n = db::result_row_count();
        let mut rows = Vec::new();
        for i in 0..n {
            rows.push(db::result_row(i));
        }
        let mut lines = Vec::new();
        if headers.is_empty() {
            for i in 0..db::line_count() {
                lines.push(db::line(i));
            }
        }
        (meta, headers, rows, lines)
    };
    set_results_provider(Some(provider));
}

pub fn reset() {
    db::reset();
    tree::reset();
    studio::reset();
    set_results_provider(None);
}
