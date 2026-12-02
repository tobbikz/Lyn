//! Lyn language core — AI-first AST through native AOT/JIT and hot-patch.

pub mod agent;
pub mod aot;
pub mod ast;
pub mod audit;
pub mod batch;
pub mod batch_xc;
pub mod boundary;
pub mod channel;
pub mod check;
pub mod checkpoint;
pub mod clock;
pub mod compile;
pub mod constitution;
pub mod debug;
pub mod degrade;
pub mod error;
pub mod eval;
pub mod format;
pub mod fuse;
pub mod handshake;
pub mod host;
pub mod host_kits;
pub mod hot;
pub mod intent_auction;
pub mod introspect;
pub mod label;
pub mod lex;
pub mod load;
pub mod lod;
pub mod lsp;
pub mod mem;
pub mod native;
pub mod parse;
pub mod pkg;
pub mod provenance;
pub mod quota;
pub mod sandbox;
pub mod quantum;
pub mod rea;
pub mod reputation;
pub mod resource;
pub mod scar;
pub mod stagnation;
pub mod state_hist;
pub mod skill;
pub mod stats_ml;
pub mod screen;
pub mod stdlib;
pub mod tui;
pub mod task;
pub mod vm;
pub mod web;

pub use agent::{
    agent_pipeline, apply_fn_ir, diagnose_actionable, diagnose_source, module_from_ir_json,
    report_json, source_from_ir_json, to_ir_envelope_json, AgentReport, IR_SCHEMA_VERSION,
};
pub use host_kits::{register_kit, reset_kits, HostHandler};
pub use aot::{build_executable, emit_object_bytes, write_object_file};
pub use ast::{Effect, Module};
pub use check::{check, check_source};
pub use compile::{compile, compile_source, optimize_chunk};
pub use debug::{disassemble, execute_debug, locate, Debugger, SourceMap};
pub use error::{Diagnostic, Error, Result};
pub use eval::{run_module, run_source, run_to_string, Value};
pub use format::{format_module, format_source};
pub use hot::{hot_patch, run_with_hot_patch};
pub use load::{check_path, load_path, package_meta, run_path, PackageMeta};
pub use native::{
    run_native_module, run_native_path, run_native_source, run_native_to_string,
    run_native_with_reload,
};
pub use parse::parse;
pub use vm::{execute, run_vm_path, run_vm_source, run_vm_to_string, Program};
pub use web::{emit_html, emit_html_module, write_html_file};

/// Parse source and emit canonical JSON IR.
pub fn to_ir_json(source: &str) -> Result<String> {
    let module = parse(source)?;
    Ok(serde_json::to_string_pretty(&module).expect("AST always serializes"))
}
