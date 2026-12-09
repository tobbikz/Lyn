//! Minimal stdlib: builtins with types + effects.
//!
//! UI/style builtins are **Lyn**, not HTML/CSS/JS source.
//! Backends lower them (DOM + CSS variables, terminal, …).

use crate::ast::{Effect, EpistemicTag, Type};

#[derive(Debug, Clone)]
pub struct Builtin {
    pub name: &'static str,
    pub params: &'static [Type],
    pub ret: Type,
    pub effects: &'static [Effect],
}

fn core_builtins_vec() -> Vec<Builtin> {
    vec![
        Builtin {
            name: "print",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "assert",
            params: &[Type::Bool],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "page_title",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "heading",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "text",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "set_bg",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "set_fg",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "set_accent",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        // Interactive UI (web → <button>; tree-walk logs)
        Builtin {
            name: "button",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "on_click",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        // Quantum CPU sim (`--run`). Handles are `Qubit`.
        Builtin {
            name: "qalloc",
            params: &[],
            ret: Type::Qubit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "h",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "x",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "y",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "z",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "s",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "t",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "rx",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "ry",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "rz",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "cnot",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "cx",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "cz",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "swap",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "toffoli",
            params: &[Type::Qubit, Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "ccx",
            params: &[Type::Qubit, Type::Qubit, Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_reset",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_barrier",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "measure",
            params: &[Type::Qubit],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "measure_shots",
            params: &[
                Type::Qubit,
                Type::Int,
            ],
            ret: Type::List {
                elem: Box::new(Type::Int),
            },
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_gate_count",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_depth",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_fidelity",
            params: &[],
            ret: Type::Float,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_dump",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_bloch",
            params: &[Type::Qubit],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "measure_inferred",
            params: &[Type::Qubit],
            ret: Type::Epistemic {
                tag: EpistemicTag::Inferred,
                elem: Box::new(Type::Int),
            },
            effects: &[Effect::Quantum],
        },
        // Filesystem
        Builtin {
            name: "read_file",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Fs],
        },
        Builtin {
            name: "write_file",
            params: &[Type::Str, Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Fs],
        },
        // Network (HTTP GET) — foreign net → TAINTED (F-PL-21 customs)
        Builtin {
            name: "http_get",
            params: &[Type::Str],
            ret: Type::Epistemic {
                tag: EpistemicTag::Tainted,
                elem: Box::new(Type::Str),
            },
            effects: &[Effect::Net],
        },
        Builtin {
            name: "str_len",
            params: &[Type::Str],
            ret: Type::Int,
            effects: &[],
        },
        Builtin {
            name: "str_concat",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[],
        },
        Builtin {
            name: "str_slice",
            params: &[Type::Str, Type::Int, Type::Int],
            ret: Type::Str,
            effects: &[],
        },
        Builtin {
            name: "str_format",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[],
        },
        Builtin {
            name: "sleep_ms",
            params: &[Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Async],
        },
        Builtin {
            name: "range",
            params: &[Type::Int, Type::Int],
            ret: Type::List {
                elem: Box::new(Type::Int),
            },
            effects: &[],
        },
        // Wave 2 math
        Builtin {
            name: "abs",
            params: &[Type::Int],
            ret: Type::Int,
            effects: &[],
        },
        Builtin {
            name: "min",
            params: &[Type::Int, Type::Int],
            ret: Type::Int,
            effects: &[],
        },
        Builtin {
            name: "max",
            params: &[Type::Int, Type::Int],
            ret: Type::Int,
            effects: &[],
        },
        Builtin {
            name: "clamp",
            params: &[Type::Int, Type::Int, Type::Int],
            ret: Type::Int,
            effects: &[],
        },
        // TUI / framebuffer
        Builtin {
            name: "tui_open",
            params: &[Type::Int, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_close",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_clear",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_put",
            params: &[Type::Int, Type::Int, Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_cols",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_rows",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_present",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_poll_key",
            params: &[],
            ret: Type::Named {
                name: "Option".into(),
                args: vec![Type::Str],
            },
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_push_key",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_live",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Tui],
        },
        // Lyn TUI kit (themed chrome)
        Builtin {
            name: "tui_theme",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_layout",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_masthead",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_status",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_title",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_tabs",
            params: &[Type::Str, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_pane",
            params: &[Type::Str, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_focus",
            params: &[Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_header_right",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_spinner",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_scan",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_scan_line",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_scan_indented",
            params: &[Type::Int, Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_request_animate",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_animating",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_studio_split",
            params: &[Type::Int, Type::Int, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_studio_top",
            params: &[Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_section",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_list_row",
            params: &[Type::Int, Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_line",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_sql_line",
            params: &[Type::Str, Type::Int, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_sql_edit_line",
            params: &[Type::Str, Type::Int, Type::Int, Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_aside",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_footer_brand",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_footer",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_modal",
            params: &[Type::Str, Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_modal_clear",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_modal_open",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_modal_results",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        Builtin {
            name: "tui_results_grid",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Tui],
        },
        // Zap/Studio DB bridge: see stdlib_studio.rs (not Lyn core).
        // Games helpers
        Builtin {
            name: "now_ms",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Async],
        },
        Builtin {
            name: "random_seed",
            params: &[Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "random_int",
            params: &[Type::Int, Type::Int],
            ret: Type::Int,
            effects: &[Effect::Io],
        },
        // REA host bridge (CLI Evidence JSON)
        Builtin {
            name: "rea_available",
            params: &[],
            ret: Type::Bool,
            effects: &[Effect::Rea],
        },
        Builtin {
            name: "rea_analyze",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Rea],
        },
        // Stats / ML kits (ADR 0006) — v0 discovery stubs
        Builtin {
            name: "stats_available",
            params: &[],
            ret: Type::Bool,
            effects: &[Effect::Stats],
        },
        Builtin {
            name: "ml_available",
            params: &[],
            ret: Type::Bool,
            effects: &[Effect::Ml],
        },
        // F-HF-03 / F-NS-04 / F-WD-01 — world CoW over mem store
        Builtin {
            name: "fork_world",
            params: &[],
            ret: Type::Int,
            effects: &[],
        },
        Builtin {
            name: "commit_world",
            params: &[],
            ret: Type::Unit,
            effects: &[],
        },
        Builtin {
            name: "abort_world",
            params: &[],
            ret: Type::Unit,
            effects: &[],
        },
        Builtin {
            name: "world_depth",
            params: &[],
            ret: Type::Int,
            effects: &[],
        },
    ]
}

/// Builtins for check/eval = Lyn core + any **registered** external kits.
pub fn builtins() -> Vec<Builtin> {
    let mut v = core_builtins_vec();
    v.extend(crate::host_kits::kit_builtins());
    v
}

/// Lyn core only (no external kits).
pub fn core_builtins() -> Vec<Builtin> {
    core_builtins_vec()
}

/// Aliases (long names remain canonical):
/// - `t_*` → `tui_*` — Lyn TUI kit
/// - `dt_*` / `s_*` — only if an external kit registered those names (e.g. Zap)
pub fn canonicalize(name: &str) -> String {
    let candidate = if let Some(rest) = name.strip_prefix("t_") {
        Some(format!("tui_{rest}"))
    } else if let Some(rest) = name.strip_prefix("dt_") {
        Some(format!("db_tree_{rest}"))
    } else if let Some(rest) = name.strip_prefix("s_") {
        Some(format!("sql_{rest}"))
    } else {
        None
    };
    if let Some(c) = candidate {
        if builtins().iter().any(|b| b.name == c) {
            return c;
        }
    }
    name.to_string()
}

pub fn lookup(name: &str) -> Option<Builtin> {
    let canon = canonicalize(name);
    builtins().into_iter().find(|b| b.name == canon)
}
