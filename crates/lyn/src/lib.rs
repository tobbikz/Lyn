//! Lyn language core — AI-first AST through native AOT/JIT and hot-patch.

pub mod accel;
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
pub mod cli_ux;
pub mod clock;
pub mod compile;
pub mod constitution;
pub mod debug;
pub mod degrade;
pub mod device;
pub mod equiv;
pub mod error;
pub mod eval;
pub mod ffi_sandbox;
pub mod format;
pub mod ftp;
pub mod frameworks;
pub mod frontier;
pub mod fuse;
pub mod grammar;
pub mod handshake;
pub mod harness;
pub mod llm_gate;
pub mod host;
pub mod ir_cache;
pub mod kernel_profile;
pub mod parallel_compile;
pub mod host_kits;
pub mod hot;
pub mod intent_auction;
pub mod introspect;
pub mod kernel_fuse;
pub mod layered_ir;
pub mod label;
pub mod lex;
pub mod load;
pub mod lod;
pub mod lsp;
pub mod mem;
pub mod native;
pub mod neuro_sym;
pub mod outline;
pub mod parse;
pub mod par_nodes;
pub mod perf_bench;
pub mod pkg;
pub mod port;
pub mod port_kit;
pub mod process_cli;
pub mod zap_compat;
pub mod toolchain;
pub mod provenance;
pub mod polyglot;
pub mod py_lib;
pub mod quota;
pub mod sandbox;
pub mod quantum;
pub mod quantum_kits;
pub mod domain_kits;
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
pub mod trace;
pub mod tui;
pub mod task;
pub mod tensor_dsl;
pub mod tool_stream;
pub mod vendor;
pub mod vm;
pub mod wasm_sandbox;
pub mod web;

pub use agent::{
    agent_pipeline, apply_fn_ir, diagnose_actionable, diagnose_source, module_from_ir_json,
    report_json, source_from_ir_json, to_ir_envelope_json, AgentReport, IR_SCHEMA_VERSION,
};
pub use host_kits::{register_kit, reset_kits, HostHandler};
pub use aot::{build_executable, emit_object_bytes, write_asm_listing, write_object_file};
pub use ast::{Effect, Module};
pub use check::{check, check_source};
pub use compile::{compile, compile_source, optimize_chunk};
pub use debug::{disassemble, execute_debug, locate, Debugger, SourceMap};
pub use error::{Diagnostic, Error, Result};
pub use equiv::{lyn_vs_python_add, smoke_add_pairs};
pub use eval::{run_module, run_source, run_to_string, Value};
pub use ffi_sandbox::{run_capped, run_capped_env, run_capped_limited, FfiLimits};
pub use wasm_sandbox::{
    run_wasm_i32_add, smoke_wasm_add_file, wasm_memory_pages, WasmLimits,
};
pub use format::{count_comments, format_module, format_module_with, format_source, format_source_with, FormatStyle};
pub use frontier::{
    frontier_equivalence_source, register_py_process_kit, smoke_py_frontier,
};
pub use layered_ir::to_layered_ir_json;
pub use frameworks::{
    frameworks_smoke_source, register_frameworks_kit, smoke_frameworks,
};
pub use polyglot::{
    c_asm_polyglot_smoke_source, kit_ecosystem_json, ml_polyglot_smoke_source,
    polyglot_smoke_source, register_polyglot_kit, smoke_c_asm_polyglot, smoke_ml_polyglot,
    smoke_pg_kit, smoke_polyglot, smoke_sql_kit, pg_kit_smoke_source, sql_kit_smoke_source,
};
pub use pkg::pkg_add_foreign;
pub use toolchain::{make_build, make_install};
pub use py_lib::{py_lib_smoke_source, register_py_lib_kit, smoke_py_lib};
pub use grammar::{emit as emit_grammar, gbnf_subset, reject_illegal};
pub use quantum::{
    bloch_json, doctor_json as quantum_doctor_json, dump_json, helpers_json as quantum_helpers_json,
    status_json as quantum_status_json,
};
pub use quantum_kits::{register_quantum_kits, smoke_quantum_kits};
pub use domain_kits::{register_domain_kits, smoke_domain_kits};
pub use harness::gate_inbox;
pub use llm_gate::{
    check_openai_completion as llm_gate_openai_check, check_raw as llm_gate_check, intent_gbnf,
    intent_json_schema, pack_json as llm_gate_pack, smoke as smoke_llm_gate,
    system_prompt as llm_gate_prompt,
};
pub use hot::{hot_patch, run_with_hot_patch};
pub use ir_cache::{check_with_cache, smoke_hit_miss, CacheReport, CheckCache};
pub use kernel_profile::{profile_i64_add_kernel, profile_i64_add_kernel_json};
pub use parallel_compile::{spike_parallel_compile, spike_parallel_compile_json};
pub use perf_bench::{bench_eval_vs_native, bench_eval_vs_native_json, DEFAULT_BENCH_SRC};
pub use load::{check_path, load_path, package_meta, run_path, PackageMeta};
pub use native::{
    run_native_module, run_native_path, run_native_source, run_native_to_string,
    run_native_with_reload,
};
pub use outline::{
    locate_fn_source, locate_source, outline_module, outline_source, outline_text, OutlineEntry,
};
pub use parse::parse;
pub use port::{port_file, port_file_json, PortProposal, PortResult};
pub use port_kit::{equivalence_source, register_oracle_kit};
pub use skill::{load_manifest_path, manifest_json, query as skill_query, seed_demo_catalog};
pub use trace::{trace_source, trace_source_json, TraceReport};
pub use vm::{execute, run_vm_path, run_vm_source, run_vm_to_string, Program};
pub use web::{emit_html, emit_html_module, write_html_file};

/// Parse source and emit canonical JSON IR.
pub fn to_ir_json(source: &str) -> Result<String> {
    let module = parse(source)?;
    Ok(serde_json::to_string_pretty(&module).expect("AST always serializes"))
}
