//! Native codegen via Cranelift JIT. Values are heap handles (see `host::abi`).

use std::cell::{Cell, RefCell};
use std::collections::HashMap;
use std::io::{self, Write};
use std::mem;

use cranelift::codegen;
use cranelift::codegen::ir::UserFuncName;
use cranelift::prelude::*;
use cranelift_jit::{JITBuilder, JITModule};
use cranelift_module::{DataDescription, DataId, FuncId, Linkage, Module, default_libcall_names};

use crate::ast::{BinOp, Expr, FnItem, Item, Module as LynModule, Stmt};
use crate::check;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::host::{self, abi};

thread_local! {
    static PRINT_CAPTURE: RefCell<Option<Vec<u8>>> = const { RefCell::new(None) };
    static ASSERT_FAILED: Cell<bool> = const { Cell::new(false) };
}

fn emit_host_line(prefix: &str, ptr: *const u8) {
    if ptr.is_null() {
        return;
    }
    let text = unsafe { std::ffi::CStr::from_ptr(ptr as *const i8) };
    let body = text.to_string_lossy();
    let line = if prefix.is_empty() {
        body.into_owned()
    } else {
        format!("{prefix}{body}")
    };
    PRINT_CAPTURE.with(|cell| {
        let mut guard = cell.borrow_mut();
        if let Some(buf) = guard.as_mut() {
            buf.extend_from_slice(line.as_bytes());
            buf.push(b'\n');
        } else {
            let _ = writeln!(io::stdout(), "{line}");
        }
    });
}

// Cranelift registers these as function pointers; Rust may not call them directly.
#[allow(dead_code)]
extern "C" fn lyn_print(ptr: *const u8) {
    emit_host_line("", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_page_title(ptr: *const u8) {
    emit_host_line("title: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_heading(ptr: *const u8) {
    emit_host_line("# ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_text(ptr: *const u8) {
    emit_host_line("", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_set_bg(ptr: *const u8) {
    emit_host_line("style bg: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_set_fg(ptr: *const u8) {
    emit_host_line("style fg: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_set_accent(ptr: *const u8) {
    emit_host_line("style accent: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_button(ptr: *const u8) {
    emit_host_line("button: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_on_click(ptr: *const u8) {
    emit_host_line("on_click: ", ptr);
}
#[allow(dead_code)]
extern "C" fn lyn_assert(cond: i64) {
    if cond == 0 {
        ASSERT_FAILED.with(|c| c.set(true));
    }
}

pub fn run_native_with_reload(base: &str, next: &str) -> Result<(String, String)> {
    let (_, a) = run_native_to_string(base)?;
    let (_, b) = run_native_to_string(next)?;
    Ok((a, b))
}

/// JIT/eval a path (resolves `import` via `load_path`).
pub fn run_native_path(path: &std::path::Path) -> Result<Value> {
    let module = crate::load::load_path(path)?;
    run_native_module(&module)
}

pub fn run_native_source(source: &str) -> Result<Value> {
    let module = crate::parse(source)?;
    run_native_module(&module)
}

/// Wave-1/2 surface runs via tree-walk bridge until Cranelift lowers those ops.
fn module_uses_wave1(module: &LynModule) -> bool {
    fn is_bridge_callee(name: &str) -> bool {
        matches!(
            name,
            "map_new"
                | "map_set"
                | "map_get"
                | "map_has"
                | "map_keys"
                | "abs"
                | "min"
                | "max"
                | "clamp"
                | "list_sum"
                | "list_rev"
                | "list_map"
                | "list_filter"
                | "json_parse"
                | "json_stringify"
                | "join"
                | "join_all"
                | "timeout_ms"
                | "chan_new"
                | "chan_send"
                | "chan_recv"
                | "chan_try_recv"
                | "select_ms"
                | "select2_ms"
                | "tui_open"
                | "tui_close"
                | "tui_clear"
                | "tui_put"
                | "tui_cols"
                | "tui_rows"
                | "tui_present"
                | "tui_poll_key"
                | "tui_push_key"
                | "tui_live"
                | "tui_theme"
                | "tui_layout"
                | "tui_masthead"
                | "tui_status"
                | "tui_title"
                | "tui_tabs"
                | "tui_pane"
                | "tui_focus"
                | "tui_header_right"
                | "tui_spinner"
                | "tui_scan"
                | "tui_scan_line"
                | "tui_scan_indented"
                | "tui_request_animate"
                | "tui_animating"
                | "tui_studio_split"
                | "tui_studio_top"
                | "tui_section"
                | "tui_list_row"
                | "tui_line"
                | "tui_sql_line"
                | "tui_sql_edit_line"
                | "tui_aside"
                | "tui_footer_brand"
                | "tui_footer"
                | "tui_modal"
                | "tui_modal_clear"
                | "tui_modal_open"
                | "tui_modal_results"
                | "tui_results_grid"
                | "now_ms"
                | "random_seed"
                | "random_int"
                | "rea_available"
                | "rea_analyze"
                | "stats_available"
                | "ml_available"
                // Quantum extended surface → eval bridge (honest: not Cranelift-lowered)
                | "y"
                | "z"
                | "s"
                | "t"
                | "rx"
                | "ry"
                | "rz"
                | "cnot"
                | "cx"
                | "cz"
                | "swap"
                | "toffoli"
                | "ccx"
                | "quantum_reset"
                | "quantum_barrier"
                | "measure_shots"
                | "measure_inferred"
                | "quantum_gate_count"
                | "quantum_depth"
                | "quantum_fidelity"
                | "quantum_dump"
                | "quantum_bloch"
                | "qpu_submit"
                | "vendor_sim"
                | "ibm_quantum"
                | "aws_braket"
                | "azure_quantum"
                | "quantum_noisy"
                | "depolarize"
                | "amplitude_damp"
                | "phase_damp"
                | "quantum_width"
                | "quantum_circ"
                | "quantum_qasm"
                | "quantum_qasm_emit"
                | "quantum_qasm_ingest"
        )
    }
    fn stmt_w1(s: &Stmt) -> bool {
        match s {
            Stmt::For { .. } | Stmt::Return { .. } => true,
            Stmt::If {
                then_body,
                else_body,
                cond,
            } => expr_w1(cond) || then_body.iter().any(stmt_w1) || else_body.iter().any(stmt_w1),
            Stmt::While { body, cond, .. } => expr_w1(cond) || body.iter().any(stmt_w1),
            Stmt::Match { arms, scrutinee, .. } => {
                expr_w1(scrutinee) || arms.iter().any(|a| a.body.iter().any(stmt_w1))
            }
            Stmt::Let { value, .. } | Stmt::Assign { value, .. } => expr_w1(value),
            Stmt::Expr { expr } => expr_w1(expr),
        }
    }
    fn expr_w1(e: &Expr) -> bool {
        match e {
            Expr::CallValue { .. }
            | Expr::Closure { .. }
            | Expr::Try { .. }
            | Expr::MethodCall { .. }
            | Expr::Float { .. } => true,
            Expr::Ascribe { expr, .. } => expr_w1(expr),
            Expr::Call { callee, args, .. } => {
                is_bridge_callee(callee)
                    || crate::check::is_enum_variant(callee)
                    || args.iter().any(expr_w1)
            }
            Expr::List { elems } => elems.iter().any(expr_w1),
            Expr::RecordLit { fields, .. } => fields.iter().any(|f| expr_w1(&f.value)),
            Expr::Field { object, .. } => expr_w1(object),
            Expr::Index { base, index } => expr_w1(base) || expr_w1(index),
            Expr::Spawn { args, .. } => args.iter().any(expr_w1),
            Expr::Await { inner } => expr_w1(inner),
            Expr::Binary { left, right, .. } => expr_w1(left) || expr_w1(right),
            _ => false,
        }
    }
    module.items.iter().any(|it| match it {
        Item::Fn(f) => f.body.iter().any(stmt_w1) || f.name.contains('.'),
        Item::Enum(_) => true,
        _ => false,
    })
}

/// #40: true when `--native` on this source would bridge to tree-walk eval
/// instead of running Cranelift codegen (wave1 features: `^`/`?`/loops/…).
/// Used by `lyn bench` to label bridge-eval runs honestly.
pub fn native_will_bridge(source: &str) -> bool {
    match crate::parse(source) {
        Ok(m) => module_uses_wave1(&m),
        Err(_) => false,
    }
}

/// #40: one-shot stderr notice so silent eval fallbacks are never invisible.
fn note_wave1_bridge() {
    use std::sync::atomic::{AtomicBool, Ordering};
    static NOTED: AtomicBool = AtomicBool::new(false);
    if !NOTED.swap(true, Ordering::Relaxed) {
        eprintln!(
            "native: wave1 features in module — bridging to interpreter eval (Cranelift codegen skipped)"
        );
    }
}

pub fn run_native_module(module: &LynModule) -> Result<Value> {
    check::check(module)?;
    if module_uses_wave1(module) {
        // Bridge path (TUI/net/async/…): same eval surface as `--run`, print live.
        note_wave1_bridge();
        host::reset();
        let mut out = std::io::stdout();
        return crate::eval::run_module(module, &mut out);
    }
    host::reset();
    let mut engine = NativeEngine::new()?;
    engine.compile_module(module)?;
    engine.run_main()
}

pub fn run_native_to_string(source: &str) -> Result<(Value, String)> {
    let module = crate::parse(source)?;
    check::check(&module)?;
    if module_uses_wave1(&module) {
        note_wave1_bridge();
        host::reset();
        return crate::eval::run_to_string(source);
    }
    host::reset();
    host::begin_capture();
    let mut engine = NativeEngine::new()?;
    engine.compile_module(&module)?;
    let v = engine.run_main()?;
    let out = host::take_capture()?;
    Ok((v, out))
}

struct HostIds {
    box_int: FuncId,
    box_bool: FuncId,
    box_str: FuncId,
    box_unit: FuncId,
    unbox_int: FuncId,
    int_div: FuncId,
    int_add: FuncId,
    int_sub: FuncId,
    int_mul: FuncId,
    unbox_bool: FuncId,
    str_ptr: FuncId,
    list_new: FuncId,
    list_push: FuncId,
    list_len: FuncId,
    list_get: FuncId,
    record_new: FuncId,
    record_set: FuncId,
    record_get: FuncId,
    record_name: FuncId,
    eq: FuncId,
    str_int: FuncId,
    str_len: FuncId,
    str_concat: FuncId,
    str_slice: FuncId,
    sleep_ms: FuncId,
    task_spawn_sleep: FuncId,
    task_wrap: FuncId,
    task_await: FuncId,
    qalloc: FuncId,
    q_h: FuncId,
    q_x: FuncId,
    q_measure: FuncId,
    read_file: FuncId,
    write_file: FuncId,
    http_get: FuncId,
    print: FuncId,
    page_title: FuncId,
    heading: FuncId,
    text: FuncId,
    set_bg: FuncId,
    set_fg: FuncId,
    set_accent: FuncId,
    button: FuncId,
    on_click: FuncId,
    assert: FuncId,
    root_checkpoint: FuncId,
    root_push: FuncId,
    root_restore: FuncId,
}

struct NativeEngine {
    builder_context: FunctionBuilderContext,
    ctx: codegen::Context,
    data_description: DataDescription,
    module: JITModule,
    ptr_ty: types::Type,
    host: HostIds,
    fn_ids: HashMap<String, FuncId>,
    string_ids: HashMap<String, DataId>,
}

fn import_unary(
    module: &mut JITModule,
    name: &str,
    ptr_ty: types::Type,
    ret: bool,
) -> Result<FuncId> {
    let mut sig = module.make_signature();
    sig.params.push(AbiParam::new(ptr_ty));
    if ret {
        sig.returns.push(AbiParam::new(ptr_ty));
    }
    module
        .declare_function(name, Linkage::Import, &sig)
        .map_err(|e| Error::Compile {
            message: e.to_string(),
        })
}

fn import_nullary(module: &mut JITModule, name: &str, ptr_ty: types::Type) -> Result<FuncId> {
    let mut sig = module.make_signature();
    sig.returns.push(AbiParam::new(ptr_ty));
    module
        .declare_function(name, Linkage::Import, &sig)
        .map_err(|e| Error::Compile {
            message: e.to_string(),
        })
}

fn import_binary(module: &mut JITModule, name: &str, ptr_ty: types::Type) -> Result<FuncId> {
    let mut sig = module.make_signature();
    sig.params.push(AbiParam::new(ptr_ty));
    sig.params.push(AbiParam::new(ptr_ty));
    sig.returns.push(AbiParam::new(ptr_ty));
    module
        .declare_function(name, Linkage::Import, &sig)
        .map_err(|e| Error::Compile {
            message: e.to_string(),
        })
}

impl NativeEngine {
    fn new() -> Result<Self> {
        let mut flag_builder = settings::builder();
        flag_builder
            .set("use_colocated_libcalls", "false")
            .map_err(|e| Error::Compile {
                message: e.to_string(),
            })?;
        flag_builder.set("is_pic", "false").map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        let isa_builder = cranelift_native::builder().map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        let isa = isa_builder
            .finish(settings::Flags::new(flag_builder))
            .map_err(|e| Error::Compile {
                message: e.to_string(),
            })?;

        let mut jit_builder = JITBuilder::with_isa(isa, default_libcall_names());
        let syms: &[(&str, *const u8)] = &[
            ("lyn_box_int", abi::lyn_box_int as *const u8),
            ("lyn_box_bool", abi::lyn_box_bool as *const u8),
            ("lyn_box_str", abi::lyn_box_str as *const u8),
            ("lyn_box_unit", abi::lyn_box_unit as *const u8),
            ("lyn_unbox_int", abi::lyn_unbox_int as *const u8),
            ("lyn_int_div", abi::lyn_int_div as *const u8),
            ("lyn_int_add", abi::lyn_int_add as *const u8),
            ("lyn_int_sub", abi::lyn_int_sub as *const u8),
            ("lyn_int_mul", abi::lyn_int_mul as *const u8),
            ("lyn_unbox_bool", abi::lyn_unbox_bool as *const u8),
            ("lyn_str_ptr", abi::lyn_str_ptr as *const u8),
            ("lyn_list_new", abi::lyn_list_new as *const u8),
            ("lyn_list_push", abi::lyn_list_push as *const u8),
            ("lyn_list_len", abi::lyn_list_len as *const u8),
            ("lyn_list_get", abi::lyn_list_get as *const u8),
            ("lyn_record_new", abi::lyn_record_new as *const u8),
            ("lyn_record_set", abi::lyn_record_set as *const u8),
            ("lyn_record_get", abi::lyn_record_get as *const u8),
            ("lyn_record_name", abi::lyn_record_name as *const u8),
            ("lyn_eq", abi::lyn_eq as *const u8),
            ("lyn_str_int", abi::lyn_str_int as *const u8),
            ("lyn_str_len", abi::lyn_str_len as *const u8),
            ("lyn_str_concat", abi::lyn_str_concat as *const u8),
            ("lyn_str_slice", abi::lyn_str_slice as *const u8),
            ("lyn_sleep_ms", abi::lyn_sleep_ms as *const u8),
            ("lyn_task_spawn_sleep", abi::lyn_task_spawn_sleep as *const u8),
            ("lyn_task_wrap", abi::lyn_task_wrap as *const u8),
            ("lyn_task_await", abi::lyn_task_await as *const u8),
            ("lyn_qalloc", abi::lyn_qalloc as *const u8),
            ("lyn_q_h", abi::lyn_q_h as *const u8),
            ("lyn_q_x", abi::lyn_q_x as *const u8),
            ("lyn_q_measure", abi::lyn_q_measure as *const u8),
            ("lyn_read_file", abi::lyn_read_file as *const u8),
            ("lyn_write_file", abi::lyn_write_file as *const u8),
            ("lyn_http_get", abi::lyn_http_get as *const u8),
            ("lyn_print", abi::lyn_print as *const u8),
            ("lyn_page_title", abi::lyn_page_title as *const u8),
            ("lyn_heading", abi::lyn_heading as *const u8),
            ("lyn_text", abi::lyn_text as *const u8),
            ("lyn_set_bg", abi::lyn_set_bg as *const u8),
            ("lyn_set_fg", abi::lyn_set_fg as *const u8),
            ("lyn_set_accent", abi::lyn_set_accent as *const u8),
            ("lyn_button", abi::lyn_button as *const u8),
            ("lyn_on_click", abi::lyn_on_click as *const u8),
            ("lyn_assert", abi::lyn_assert as *const u8),
            ("lyn_root_checkpoint", abi::lyn_root_checkpoint as *const u8),
            ("lyn_root_push", abi::lyn_root_push as *const u8),
            ("lyn_root_restore", abi::lyn_root_restore as *const u8),
        ];
        for (n, p) in syms {
            jit_builder.symbol(*n, *p);
        }

        let mut module = JITModule::new(jit_builder);
        let ptr_ty = module.target_config().pointer_type();

        // box_unit / list_new / qalloc: () -> i64
        let box_unit = import_nullary(&mut module, "lyn_box_unit", ptr_ty)?;
        let list_new = import_nullary(&mut module, "lyn_list_new", ptr_ty)?;
        let qalloc = import_nullary(&mut module, "lyn_qalloc", ptr_ty)?;

        // unary with return
        let box_int = import_unary(&mut module, "lyn_box_int", ptr_ty, true)?;
        let box_bool = import_unary(&mut module, "lyn_box_bool", ptr_ty, true)?;
        let box_str = import_unary(&mut module, "lyn_box_str", ptr_ty, true)?;
        let unbox_int = import_unary(&mut module, "lyn_unbox_int", ptr_ty, true)?;
        let int_div = import_binary(&mut module, "lyn_int_div", ptr_ty)?;
        let int_add = import_binary(&mut module, "lyn_int_add", ptr_ty)?;
        let int_sub = import_binary(&mut module, "lyn_int_sub", ptr_ty)?;
        let int_mul = import_binary(&mut module, "lyn_int_mul", ptr_ty)?;
        let unbox_bool = import_unary(&mut module, "lyn_unbox_bool", ptr_ty, true)?;
        let str_ptr = import_unary(&mut module, "lyn_str_ptr", ptr_ty, true)?;
        let list_len = import_unary(&mut module, "lyn_list_len", ptr_ty, true)?;
        let record_new = import_unary(&mut module, "lyn_record_new", ptr_ty, true)?;
        let str_int = import_unary(&mut module, "lyn_str_int", ptr_ty, true)?;
        let str_len = import_unary(&mut module, "lyn_str_len", ptr_ty, true)?;
        let str_concat = import_binary(&mut module, "lyn_str_concat", ptr_ty)?;
        let mut sig_slice = module.make_signature();
        sig_slice.params.push(AbiParam::new(ptr_ty));
        sig_slice.params.push(AbiParam::new(ptr_ty));
        sig_slice.params.push(AbiParam::new(ptr_ty));
        sig_slice.returns.push(AbiParam::new(ptr_ty));
        let str_slice = module
            .declare_function("lyn_str_slice", Linkage::Import, &sig_slice)
            .map_err(|e| Error::Compile {
                message: e.to_string(),
            })?;
        let sleep_ms = import_unary(&mut module, "lyn_sleep_ms", ptr_ty, true)?;
        let task_spawn_sleep = import_unary(&mut module, "lyn_task_spawn_sleep", ptr_ty, true)?;
        let task_wrap = import_unary(&mut module, "lyn_task_wrap", ptr_ty, true)?;
        let task_await = import_unary(&mut module, "lyn_task_await", ptr_ty, true)?;
        let q_h = import_unary(&mut module, "lyn_q_h", ptr_ty, true)?;
        let q_x = import_unary(&mut module, "lyn_q_x", ptr_ty, true)?;
        let q_measure = import_unary(&mut module, "lyn_q_measure", ptr_ty, true)?;
        let read_file = import_unary(&mut module, "lyn_read_file", ptr_ty, true)?;
        let http_get = import_unary(&mut module, "lyn_http_get", ptr_ty, true)?;

        let list_push = import_binary(&mut module, "lyn_list_push", ptr_ty)?;
        let list_get = import_binary(&mut module, "lyn_list_get", ptr_ty)?;
        let eq = import_binary(&mut module, "lyn_eq", ptr_ty)?;
        let write_file = import_binary(&mut module, "lyn_write_file", ptr_ty)?;
        let record_get = import_binary(&mut module, "lyn_record_get", ptr_ty)?;
        let record_name = import_unary(&mut module, "lyn_record_name", ptr_ty, true)?;

        // record_set(rec, field_cstr, val) — 3 args
        let mut sig3 = module.make_signature();
        sig3.params.push(AbiParam::new(ptr_ty));
        sig3.params.push(AbiParam::new(ptr_ty));
        sig3.params.push(AbiParam::new(ptr_ty));
        sig3.returns.push(AbiParam::new(ptr_ty));
        let record_set = module
            .declare_function("lyn_record_set", Linkage::Import, &sig3)
            .map_err(|e| Error::Compile {
                message: e.to_string(),
            })?;

        // UI: cstr → void
        let print = import_unary(&mut module, "lyn_print", ptr_ty, false)?;
        let page_title = import_unary(&mut module, "lyn_page_title", ptr_ty, false)?;
        let heading = import_unary(&mut module, "lyn_heading", ptr_ty, false)?;
        let text = import_unary(&mut module, "lyn_text", ptr_ty, false)?;
        let set_bg = import_unary(&mut module, "lyn_set_bg", ptr_ty, false)?;
        let set_fg = import_unary(&mut module, "lyn_set_fg", ptr_ty, false)?;
        let set_accent = import_unary(&mut module, "lyn_set_accent", ptr_ty, false)?;
        let button = import_unary(&mut module, "lyn_button", ptr_ty, false)?;
        let on_click = import_unary(&mut module, "lyn_on_click", ptr_ty, false)?;
        let assert = import_unary(&mut module, "lyn_assert", ptr_ty, false)?;
        let root_checkpoint = import_nullary(&mut module, "lyn_root_checkpoint", ptr_ty)?;
        let root_push = import_unary(&mut module, "lyn_root_push", ptr_ty, true)?;
        let root_restore = import_unary(&mut module, "lyn_root_restore", ptr_ty, false)?;

        Ok(Self {
            builder_context: FunctionBuilderContext::new(),
            ctx: module.make_context(),
            data_description: DataDescription::new(),
            module,
            ptr_ty,
            host: HostIds {
                box_int,
                box_bool,
                box_str,
                box_unit,
                unbox_int,
                int_div,
                int_add,
                int_sub,
                int_mul,
                unbox_bool,
                str_ptr,
                list_new,
                list_push,
                list_len,
                list_get,
                record_new,
                record_set,
                record_get,
                record_name,
                eq,
                str_int,
                str_len,
                str_concat,
                str_slice,
                sleep_ms,
                task_spawn_sleep,
                task_wrap,
                task_await,
                qalloc,
                q_h,
                q_x,
                q_measure,
                read_file,
                write_file,
                http_get,
                print,
                page_title,
                heading,
                text,
                set_bg,
                set_fg,
                set_accent,
                button,
                on_click,
                assert,
                root_checkpoint,
                root_push,
                root_restore,
            },
            fn_ids: HashMap::new(),
            string_ids: HashMap::new(),
        })
    }

    fn compile_module(&mut self, lyn: &LynModule) -> Result<()> {
        let mut strings = Vec::new();
        for item in &lyn.items {
            match item {
                Item::Fn(f) => collect_strings_fn(f, &mut strings),
                Item::Record(r) => {
                    if !strings.contains(&r.name) {
                        strings.push(r.name.clone());
                    }
                    for f in &r.fields {
                        if !strings.contains(&f.name) {
                            strings.push(f.name.clone());
                        }
                    }
                }
                Item::Enum(_) => {}
                Item::Import { .. } => {}
            }
        }
        // Also collect record lit names / field names from exprs
        for item in &lyn.items {
            if let Item::Fn(f) = item {
                collect_strings_fn(f, &mut strings);
            }
        }

        for (i, s) in strings.iter().enumerate() {
            if self.string_ids.contains_key(s) {
                continue;
            }
            let mut bytes = s.as_bytes().to_vec();
            bytes.push(0);
            self.data_description.define(bytes.into_boxed_slice());
            let name = format!("str_{i}");
            let id = self
                .module
                .declare_data(&name, Linkage::Local, false, false)
                .map_err(|e| Error::Compile {
                    message: e.to_string(),
                })?;
            self.module
                .define_data(id, &self.data_description)
                .map_err(|e| Error::Compile {
                    message: e.to_string(),
                })?;
            self.data_description.clear();
            self.string_ids.insert(s.clone(), id);
        }

        for item in &lyn.items {
            match item {
                Item::Fn(f) => {
                    let mut sig = self.module.make_signature();
                    for _ in &f.params {
                        sig.params.push(AbiParam::new(self.ptr_ty));
                    }
                    sig.returns.push(AbiParam::new(self.ptr_ty));
                    let id = self
                        .module
                        .declare_function(&f.name, Linkage::Local, &sig)
                        .map_err(|e| Error::Compile {
                            message: e.to_string(),
                        })?;
                    self.fn_ids.insert(f.name.clone(), id);
                }
                Item::Record(_) | Item::Enum(_) | Item::Import { .. } => {}
            }
        }

        let fns: Vec<FnItem> = lyn
            .items
            .iter()
            .filter_map(|i| match i {
                Item::Fn(f) => Some(f.clone()),
                _ => None,
            })
            .collect();
        for f in &fns {
            self.define_function(f)?;
        }

        self.module.finalize_definitions().map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        Ok(())
    }

    fn define_function(&mut self, f: &FnItem) -> Result<()> {
        let id = *self.fn_ids.get(&f.name).unwrap();
        self.ctx.func.signature = self.module.make_signature();
        for _ in &f.params {
            self.ctx
                .func
                .signature
                .params
                .push(AbiParam::new(self.ptr_ty));
        }
        self.ctx
            .func
            .signature
            .returns
            .push(AbiParam::new(self.ptr_ty));
        self.ctx.func.name = UserFuncName::user(0, id.as_u32());

        {
            let ptr_ty = self.ptr_ty;
            let mut builder =
                FunctionBuilder::new(&mut self.ctx.func, &mut self.builder_context);
            let entry = builder.create_block();
            builder.append_block_params_for_function_params(entry);
            builder.switch_to_block(entry);
            builder.seal_block(entry);

            let mut vars: HashMap<String, Variable> = HashMap::new();
            let declare = |builder: &mut FunctionBuilder,
                           vars: &mut HashMap<String, Variable>,
                           name: &str| {
                if vars.contains_key(name) {
                    return;
                }
                let var = builder.declare_var(ptr_ty);
                vars.insert(name.to_string(), var);
            };

            for (i, p) in f.params.iter().enumerate() {
                declare(&mut builder, &mut vars, &p.name);
                let val = builder.block_params(entry)[i];
                builder.def_var(vars[&p.name], val);
            }
            declare_vars_in_block(&f.body, &mut |name| {
                declare(&mut builder, &mut vars, name);
            });
            let zero = builder.ins().iconst(ptr_ty, 0);
            for (name, var) in &vars {
                if f.params.iter().any(|p| p.name == *name) {
                    continue;
                }
                builder.def_var(*var, zero);
            }

            let target_config = self.module.target_config();
            let mut tx = FuncTx {
                ptr_ty,
                builder,
                vars,
                module: &mut self.module,
                host: &self.host,
                fn_ids: &self.fn_ids,
                string_ids: &self.string_ids,
            };
            // GC frame: drop auto-roots from this fn after return (keep retval).
            let ck = tx.call(tx.host.root_checkpoint, &[]);
            let ret = tx.compile_fn_body(&f.body)?;
            let _ = tx.call(tx.host.root_restore, &[ck]);
            let ret = tx.call(tx.host.root_push, &[ret]);
            tx.builder.ins().return_(&[ret]);
            tx.builder.seal_all_blocks();
            tx.builder.finalize(target_config);
        }

        self.module
            .define_function(id, &mut self.ctx)
            .map_err(|e| Error::Compile {
                message: e.to_string(),
            })?;
        self.module.clear_context(&mut self.ctx);
        Ok(())
    }

    fn run_main(&mut self) -> Result<Value> {
        let id = *self.fn_ids.get("main").ok_or_else(|| Error::Compile {
            message: "no `main`".into(),
        })?;
        let code = self.module.get_finalized_function(id);
        let main_fn = unsafe { mem::transmute::<_, extern "C" fn() -> i64>(code) };
        let _ = main_fn();
        if host::assert_failed() {
            return Err(Error::Runtime {
                message: "assert failed".into(),
            });
        }
        if let Some(e) = host::take_err() {
            return Err(Error::Runtime { message: e });
        }
        Ok(Value::Unit)
    }
}


fn collect_pattern_binds(p: &crate::ast::Pattern, declare: &mut dyn FnMut(&str)) {
    match p {
        crate::ast::Pattern::Bind { name } => declare(name),
        crate::ast::Pattern::Ctor { args, .. } => {
            for a in args {
                collect_pattern_binds(a, declare);
            }
        }
        crate::ast::Pattern::Record { fields, .. } => {
            for f in fields {
                collect_pattern_binds(&f.pattern, declare);
            }
        }
        _ => {}
    }
}

fn collect_pattern_strings(p: &crate::ast::Pattern, out: &mut Vec<String>) {
    match p {
        crate::ast::Pattern::Str { value } => {
            if !out.contains(value) {
                out.push(value.clone());
            }
        }
        crate::ast::Pattern::Ctor { name, args } => {
            if !out.contains(name) {
                out.push(name.clone());
            }
            if !args.is_empty() && !out.iter().any(|s| s == "0") {
                out.push("0".into());
            }
            for a in args {
                collect_pattern_strings(a, out);
            }
        }
        crate::ast::Pattern::Record { name, fields } => {
            if !out.contains(name) {
                out.push(name.clone());
            }
            for f in fields {
                if !out.contains(&f.name) {
                    out.push(f.name.clone());
                }
                collect_pattern_strings(&f.pattern, out);
            }
        }
        _ => {}
    }
}

fn declare_vars_in_block(body: &[Stmt], declare: &mut dyn FnMut(&str)) {
    for stmt in body {
        match stmt {
            Stmt::Let { name, .. } | Stmt::Assign { name, .. } => declare(name),
            Stmt::If {
                then_body,
                else_body,
                ..
            } => {
                declare_vars_in_block(then_body, declare);
                declare_vars_in_block(else_body, declare);
            }
            Stmt::While { body, .. } | Stmt::For { body, .. } => {
                declare_vars_in_block(body, declare)
            }
            Stmt::Match { arms, .. } => {
                for arm in arms {
                    collect_pattern_binds(&arm.pattern, declare);
                    declare_vars_in_block(&arm.body, declare);
                }
            }
            Stmt::Return { .. } | Stmt::Expr { .. } => {}
        }
    }
}


fn collect_strings_fn(f: &FnItem, out: &mut Vec<String>) {
    collect_strings_block(&f.body, out);
}

fn collect_strings_block(body: &[Stmt], out: &mut Vec<String>) {
    for stmt in body {
        match stmt {
            Stmt::Let { value, .. } | Stmt::Assign { value, .. } | Stmt::Expr { expr: value } => {
                collect_strings_expr(value, out);
            }
            Stmt::If {
                cond,
                then_body,
                else_body,
            } => {
                collect_strings_expr(cond, out);
                collect_strings_block(then_body, out);
                collect_strings_block(else_body, out);
            }
            Stmt::While { cond, body } => {
                collect_strings_expr(cond, out);
                collect_strings_block(body, out);
            }
            Stmt::Match { scrutinee, arms } => {
                collect_strings_expr(scrutinee, out);
                for arm in arms {
                    collect_pattern_strings(&arm.pattern, out);
                    collect_strings_block(&arm.body, out);
                }
            }
            Stmt::For { iter, body, .. } => {
                collect_strings_expr(iter, out);
                collect_strings_block(body, out);
            }
            Stmt::Return { value } => collect_strings_expr(value, out),
        }
    }
}

fn collect_strings_expr(expr: &Expr, out: &mut Vec<String>) {
    match expr {
        Expr::Str { value } => {
            if !out.contains(value) {
                out.push(value.clone());
            }
        }
        Expr::Binary { left, right, .. } => {
            collect_strings_expr(left, out);
            collect_strings_expr(right, out);
        }
        Expr::Call { callee, args, .. } => {
            if matches!(callee.as_str(), "Some" | "None" | "Ok" | "Err") {
                if !out.contains(callee) {
                    out.push(callee.clone());
                }
                if !args.is_empty() && !out.iter().any(|s| s == "0") {
                    out.push("0".into());
                }
            }
            for a in args {
                collect_strings_expr(a, out);
            }
        }
        Expr::Spawn { args, .. } => {
            for a in args {
                collect_strings_expr(a, out);
            }
        }
        Expr::MethodCall { object, args, .. } => {
            collect_strings_expr(object, out);
            for a in args {
                collect_strings_expr(a, out);
            }
        }
        Expr::Await { inner } => collect_strings_expr(inner, out),
        Expr::List { elems } => {
            for e in elems {
                collect_strings_expr(e, out);
            }
        }
        Expr::RecordLit { name, fields, .. } => {
            if !out.contains(name) {
                out.push(name.clone());
            }
            for f in fields {
                if !out.contains(&f.name) {
                    out.push(f.name.clone());
                }
                collect_strings_expr(&f.value, out);
            }
        }
        Expr::Field { object, field } => {
            if !out.contains(field) {
                out.push(field.clone());
            }
            collect_strings_expr(object, out);
        }
        Expr::Index { base, index } => {
            collect_strings_expr(base, out);
            collect_strings_expr(index, out);
        }
        _ => {}
    }
}

struct FuncTx<'a> {
    ptr_ty: types::Type,
    builder: FunctionBuilder<'a>,
    vars: HashMap<String, Variable>,
    module: &'a mut JITModule,
    host: &'a HostIds,
    fn_ids: &'a HashMap<String, FuncId>,
    #[allow(dead_code)] // retained for optional Cranelift data emission
    string_ids: &'a HashMap<String, DataId>,
}

impl<'a> FuncTx<'a> {
    fn call(&mut self, id: FuncId, args: &[cranelift::prelude::Value]) -> cranelift::prelude::Value {
        let fref = self.module.declare_func_in_func(id, self.builder.func);
        let call = self.builder.ins().call(fref, args);
        let results = self.builder.inst_results(call);
        if results.is_empty() {
            self.builder.ins().iconst(self.ptr_ty, 0)
        } else {
            results[0]
        }
    }

    fn unit(&mut self) -> cranelift::prelude::Value {
        self.call(self.host.box_unit, &[])
    }

    fn cstr(&mut self, s: &str) -> Result<cranelift::prelude::Value> {
        // Host APIs only accept interned cstrs (ABI). Emit the intern pointer as an
        // immediate — Cranelift data-section symbols are foreign to host::CSTRING_PTRS.
        let ptr = host::intern_cstring(s) as i64;
        Ok(self.builder.ins().iconst(self.ptr_ty, ptr))
    }

    fn compile_fn_body(&mut self, body: &[Stmt]) -> Result<cranelift::prelude::Value> {
        if body.is_empty() {
            return Ok(self.unit());
        }
        let mut last = self.unit();
        for (i, stmt) in body.iter().enumerate() {
            let keep = i + 1 == body.len();
            last = self.compile_stmt(stmt, keep)?;
        }
        Ok(last)
    }

    fn compile_block(&mut self, body: &[Stmt]) -> Result<()> {
        for stmt in body {
            let _ = self.compile_stmt(stmt, false)?;
        }
        Ok(())
    }

    /// #35 — eval_block's tail-value rule for native codegen: a block's value
    /// is its last statement's value (`Flow::Value(Unit)` when empty). Used
    /// when an `if`/`match` tail must propagate its branch value as the
    /// function result instead of dropping it (`unit()` miscompile).
    fn compile_block_value(
        &mut self,
        body: &[Stmt],
        keep_value: bool,
    ) -> Result<cranelift::prelude::Value> {
        if !keep_value {
            self.compile_block(body)?;
            return Ok(self.unit());
        }
        let mut last = self.unit();
        for (i, stmt) in body.iter().enumerate() {
            last = self.compile_stmt(stmt, i + 1 == body.len())?;
        }
        Ok(last)
    }

    fn compile_stmt(
        &mut self,
        stmt: &Stmt,
        keep_value: bool,
    ) -> Result<cranelift::prelude::Value> {
        match stmt {
            Stmt::Let { name, value } | Stmt::Assign { name, value } => {
                let v = self.compile_cl_expr(value)?;
                let var = *self.vars.get(name).ok_or_else(|| Error::Compile {
                    message: format!("missing var `{name}`"),
                })?;
                self.builder.def_var(var, v);
                Ok(self.unit())
            }
            Stmt::If {
                cond,
                then_body,
                else_body,
            } => {
                let c = self.compile_cl_expr(cond)?;
                let b = self.call(self.host.unbox_bool, &[c]);
                let then_b = self.builder.create_block();
                let else_b = self.builder.create_block();
                let merge = self.builder.create_block();
                // #35: tail-value dense-if — merge the branch values through an
                // SSA variable (cranelift inserts the block-edge moves) so a
                // function whose body ends in `?c{a}:{b}` returns the branch
                // value instead of Unit. Mirrors eval's eval_block rule.
                let merge_var = if keep_value {
                    Some(self.builder.declare_var(self.ptr_ty))
                } else {
                    None
                };
                self.builder.ins().brif(b, then_b, &[], else_b, &[]);
                self.builder.switch_to_block(then_b);
                self.builder.seal_block(then_b);
                let tv = self.compile_block_value(then_body, keep_value)?;
                if let Some(v) = merge_var {
                    self.builder.def_var(v, tv);
                }
                self.builder.ins().jump(merge, &[]);
                self.builder.switch_to_block(else_b);
                self.builder.seal_block(else_b);
                let ev = self.compile_block_value(else_body, keep_value)?;
                if let Some(v) = merge_var {
                    self.builder.def_var(v, ev);
                }
                self.builder.ins().jump(merge, &[]);
                self.builder.switch_to_block(merge);
                self.builder.seal_block(merge);
                Ok(match merge_var {
                    Some(v) => self.builder.use_var(v),
                    None => self.unit(),
                })
            }
            Stmt::While { cond, body } => {
                let header = self.builder.create_block();
                let body_b = self.builder.create_block();
                let exit = self.builder.create_block();
                self.builder.ins().jump(header, &[]);
                self.builder.switch_to_block(header);
                let ch = self.compile_cl_expr(cond)?;
                let c = self.call(self.host.unbox_bool, &[ch]);
                self.builder.ins().brif(c, body_b, &[], exit, &[]);
                self.builder.switch_to_block(body_b);
                self.builder.seal_block(body_b);
                self.compile_block(body)?;
                self.builder.ins().jump(header, &[]);
                self.builder.switch_to_block(exit);
                self.builder.seal_block(header);
                self.builder.seal_block(exit);
                Ok(self.unit())
            }
            Stmt::Match { scrutinee, arms } => {
                let scrut = self.compile_cl_expr(scrutinee)?;
                let merge = self.builder.create_block();
                // #35: tail-value match — same SSA-variable merge as `Stmt::If`
                // (branch values propagate as the function result).
                let merge_var = if keep_value {
                    Some(self.builder.declare_var(self.ptr_ty))
                } else {
                    None
                };
                for (i, arm) in arms.iter().enumerate() {
                    let body_b = self.builder.create_block();
                    let next_b = self.builder.create_block();
                    self.branch_pattern(&arm.pattern, scrut, body_b, next_b)?;
                    self.builder.switch_to_block(body_b);
                    self.builder.seal_block(body_b);
                    let av = self.compile_block_value(&arm.body, keep_value)?;
                    if let Some(v) = merge_var {
                        self.builder.def_var(v, av);
                    }
                    self.builder.ins().jump(merge, &[]);
                    self.builder.switch_to_block(next_b);
                    self.builder.seal_block(next_b);
                    if i + 1 == arms.len() {
                        // No-arm-matched fallthrough reaches merge: def Unit so
                        // every incoming edge defines the var (eval: Unit too).
                        if let Some(v) = merge_var {
                            let u = self.unit();
                            self.builder.def_var(v, u);
                        }
                        self.builder.ins().jump(merge, &[]);
                    }
                }
                self.builder.switch_to_block(merge);
                self.builder.seal_block(merge);
                Ok(match merge_var {
                    Some(v) => self.builder.use_var(v),
                    None => self.unit(),
                })
            }
            Stmt::For { .. } | Stmt::Return { .. } => Err(Error::Compile {
                message: "for/return require wave1 eval bridge".into(),
            }),
            Stmt::Expr { expr } => {
                let v = self.compile_cl_expr(expr)?;
                Ok(if keep_value { v } else { self.unit() })
            }
        }
    }

    fn branch_pattern(
        &mut self,
        pattern: &crate::ast::Pattern,
        scrut: cranelift::prelude::Value,
        body_b: cranelift::prelude::Block,
        next_b: cranelift::prelude::Block,
    ) -> Result<()> {
        match pattern {
            crate::ast::Pattern::Wild => {
                self.builder.ins().jump(body_b, &[]);
                Ok(())
            }
            crate::ast::Pattern::Bind { name } => {
                let var = *self.vars.get(name).ok_or_else(|| Error::Compile {
                    message: format!("missing bind var `{name}`"),
                })?;
                self.builder.def_var(var, scrut);
                self.builder.ins().jump(body_b, &[]);
                Ok(())
            }
            crate::ast::Pattern::Int { value } => {
                let n = self.builder.ins().iconst(self.ptr_ty, *value);
                let boxed = self.call(self.host.box_int, &[n]);
                let eq = self.call(self.host.eq, &[scrut, boxed]);
                let c = self.call(self.host.unbox_bool, &[eq]);
                self.builder.ins().brif(c, body_b, &[], next_b, &[]);
                Ok(())
            }
            crate::ast::Pattern::Bool { value } => {
                let n = self
                    .builder
                    .ins()
                    .iconst(self.ptr_ty, if *value { 1 } else { 0 });
                let boxed = self.call(self.host.box_bool, &[n]);
                let eq = self.call(self.host.eq, &[scrut, boxed]);
                let c = self.call(self.host.unbox_bool, &[eq]);
                self.builder.ins().brif(c, body_b, &[], next_b, &[]);
                Ok(())
            }
            crate::ast::Pattern::Str { value } => {
                let p = self.cstr(value)?;
                let boxed = self.call(self.host.box_str, &[p]);
                let eq = self.call(self.host.eq, &[scrut, boxed]);
                let c = self.call(self.host.unbox_bool, &[eq]);
                self.builder.ins().brif(c, body_b, &[], next_b, &[]);
                Ok(())
            }
            crate::ast::Pattern::Ctor { name, args } => {
                let rn = self.call(self.host.record_name, &[scrut]);
                let p = self.cstr(name)?;
                let expect = self.call(self.host.box_str, &[p]);
                let eq = self.call(self.host.eq, &[rn, expect]);
                let c = self.call(self.host.unbox_bool, &[eq]);
                if args.is_empty() {
                    self.builder.ins().brif(c, body_b, &[], next_b, &[]);
                    return Ok(());
                }
                if args.len() != 1 {
                    return Err(Error::Compile {
                        message: "ctor patterns support at most one payload".into(),
                    });
                }
                let mid = self.builder.create_block();
                self.builder.ins().brif(c, mid, &[], next_b, &[]);
                self.builder.switch_to_block(mid);
                self.builder.seal_block(mid);
                let fp = self.cstr("0")?;
                let payload = self.call(self.host.record_get, &[scrut, fp]);
                self.branch_pattern(&args[0], payload, body_b, next_b)
            }
            crate::ast::Pattern::Record { name, fields } => {
                let rn = self.call(self.host.record_name, &[scrut]);
                let p = self.cstr(name)?;
                let expect = self.call(self.host.box_str, &[p]);
                let eq = self.call(self.host.eq, &[rn, expect]);
                let c = self.call(self.host.unbox_bool, &[eq]);
                if fields.is_empty() {
                    self.builder.ins().brif(c, body_b, &[], next_b, &[]);
                    return Ok(());
                }
                let mut cur = self.builder.create_block();
                self.builder.ins().brif(c, cur, &[], next_b, &[]);
                for (i, f) in fields.iter().enumerate() {
                    self.builder.switch_to_block(cur);
                    self.builder.seal_block(cur);
                    let fp = self.cstr(&f.name)?;
                    let fv = self.call(self.host.record_get, &[scrut, fp]);
                    let is_last = i + 1 == fields.len();
                    let dest = if is_last {
                        body_b
                    } else {
                        self.builder.create_block()
                    };
                    // For nested pattern, branch_pattern jumps to dest or next
                    // But for field Int literal we need mid-chain: success -> next field block
                    match &f.pattern {
                        crate::ast::Pattern::Wild => {
                            if is_last {
                                self.builder.ins().jump(body_b, &[]);
                            } else {
                                self.builder.ins().jump(dest, &[]);
                                cur = dest;
                            }
                        }
                        crate::ast::Pattern::Bind { name } => {
                            let var = *self.vars.get(name).ok_or_else(|| Error::Compile {
                                message: format!("missing bind var `{name}`"),
                            })?;
                            self.builder.def_var(var, fv);
                            if is_last {
                                self.builder.ins().jump(body_b, &[]);
                            } else {
                                self.builder.ins().jump(dest, &[]);
                                cur = dest;
                            }
                        }
                        other => {
                            let fail = next_b;
                            if is_last {
                                self.branch_pattern(other, fv, body_b, fail)?;
                            } else {
                                let ok = dest;
                                self.branch_pattern(other, fv, ok, fail)?;
                                cur = ok;
                            }
                        }
                    }
                }
                Ok(())
            }
        }
    }

    fn compile_cl_expr(&mut self, expr: &Expr) -> Result<cranelift::prelude::Value> {
        match expr {
            Expr::Int { value } => {
                let n = self.builder.ins().iconst(self.ptr_ty, *value);
                Ok(self.call(self.host.box_int, &[n]))
            }
            Expr::Bool { value } => {
                let n = self
                    .builder
                    .ins()
                    .iconst(self.ptr_ty, if *value { 1 } else { 0 });
                Ok(self.call(self.host.box_bool, &[n]))
            }
            Expr::Str { value } => {
                let p = self.cstr(value)?;
                Ok(self.call(self.host.box_str, &[p]))
            }
            Expr::Name { name } => {
                let var = *self.vars.get(name).ok_or_else(|| Error::Compile {
                    message: format!("undefined `{name}`"),
                })?;
                Ok(self.builder.use_var(var))
            }
            Expr::Float { .. } => Err(Error::Compile {
                message: "Float literals require eval/vm bridge (native Float pending)".into(),
            }),
            Expr::Ascribe { expr, .. } => self.compile_cl_expr(expr),
            Expr::List { elems } => {
                let mut list = self.call(self.host.list_new, &[]);
                for e in elems {
                    let v = self.compile_cl_expr(e)?;
                    list = self.call(self.host.list_push, &[list, v]);
                }
                Ok(list)
            }
            Expr::RecordLit { name, fields, .. } => {
                let name_p = self.cstr(name)?;
                let mut rec = self.call(self.host.record_new, &[name_p]);
                for f in fields {
                    let fp = self.cstr(&f.name)?;
                    let v = self.compile_cl_expr(&f.value)?;
                    rec = self.call(self.host.record_set, &[rec, fp, v]);
                }
                Ok(rec)
            }
            Expr::Field { object, field } => {
                let obj = self.compile_cl_expr(object)?;
                let fp = self.cstr(field)?;
                Ok(self.call(self.host.record_get, &[obj, fp]))
            }
            Expr::Index { base, index } => {
                let b = self.compile_cl_expr(base)?;
                let i = self.compile_cl_expr(index)?;
                Ok(self.call(self.host.list_get, &[b, i]))
            }
            Expr::Binary { op, left, right } => {
                let lh = self.compile_cl_expr(left)?;
                let rh = self.compile_cl_expr(right)?;
                match op {
                    BinOp::Eq => Ok(self.call(self.host.eq, &[lh, rh])),
                    BinOp::Ne => {
                        let eq = self.call(self.host.eq, &[lh, rh]);
                        let b = self.call(self.host.unbox_bool, &[eq]);
                        let one = self.builder.ins().iconst(self.ptr_ty, 1);
                        let nb = self.builder.ins().isub(one, b);
                        Ok(self.call(self.host.box_bool, &[nb]))
                    }
                    BinOp::Rem | BinOp::And => Err(Error::Compile {
                        message: "rem/&& not in native yet".into(),
                    }),
                    BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Lt | BinOp::Le
                    | BinOp::Gt | BinOp::Ge => {
                        let l = self.call(self.host.unbox_int, &[lh]);
                        let r = self.call(self.host.unbox_int, &[rh]);
                        match op {
                            // #31: checked i64 ops via host (E513 soft-fail),
                            // not raw wrapping iadd/isub/imul.
                            BinOp::Add => {
                                let n = self.call(self.host.int_add, &[l, r]);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Sub => {
                                let n = self.call(self.host.int_sub, &[l, r]);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Mul => {
                                let n = self.call(self.host.int_mul, &[l, r]);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Div => {
                                let n = self.call(self.host.int_div, &[l, r]);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Lt => {
                                let b = self.builder.ins().icmp(IntCC::SignedLessThan, l, r);
                                let e = self.builder.ins().uextend(self.ptr_ty, b);
                                Ok(self.call(self.host.box_bool, &[e]))
                            }
                            BinOp::Le => {
                                let b = self
                                    .builder
                                    .ins()
                                    .icmp(IntCC::SignedLessThanOrEqual, l, r);
                                let e = self.builder.ins().uextend(self.ptr_ty, b);
                                Ok(self.call(self.host.box_bool, &[e]))
                            }
                            BinOp::Gt => {
                                let b = self.builder.ins().icmp(IntCC::SignedGreaterThan, l, r);
                                let e = self.builder.ins().uextend(self.ptr_ty, b);
                                Ok(self.call(self.host.box_bool, &[e]))
                            }
                            BinOp::Ge => {
                                let b = self
                                    .builder
                                    .ins()
                                    .icmp(IntCC::SignedGreaterThanOrEqual, l, r);
                                let e = self.builder.ins().uextend(self.ptr_ty, b);
                                Ok(self.call(self.host.box_bool, &[e]))
                            }
                            _ => unreachable!(),
                        }
                    }
                }
            }
            Expr::Spawn { callee, args, .. } => {
                if callee == "sleep_ms" {
                    let mut arg_vs = Vec::new();
                    for a in args {
                        arg_vs.push(self.compile_cl_expr(a)?);
                    }
                    return Ok(self.call(self.host.task_spawn_sleep, &[arg_vs[0]]));
                }
                let call = self.compile_cl_expr(&Expr::Call {
                    callee: callee.clone(),
                    type_args: Vec::new(),
                    args: args.clone(),
                })?;
                Ok(self.call(self.host.task_wrap, &[call]))
            }
            Expr::CallValue { .. }
            | Expr::Closure { .. }
            | Expr::Try { .. }
            | Expr::MethodCall { .. }
            | Expr::MemLit { .. }
            | Expr::If { .. } => Err(Error::Compile {
                message: "closures/try/call-value/methods/mem-lit/ternary require wave1 eval bridge".into(),
            }),
            Expr::Await { inner } => {
                let t = self.compile_cl_expr(inner)?;
                Ok(self.call(self.host.task_await, &[t]))
            }
            Expr::Call { callee, args, .. } => {
                let mut arg_vs = Vec::new();
                for a in args {
                    arg_vs.push(self.compile_cl_expr(a)?);
                }
                match callee.as_str() {
                    "Some" | "Ok" | "Err" => {
                        let name_p = self.cstr(callee)?;
                        let mut rec = self.call(self.host.record_new, &[name_p]);
                        let fp = self.cstr("0")?;
                        rec = self.call(self.host.record_set, &[rec, fp, arg_vs[0]]);
                        Ok(rec)
                    }
                    "None" => {
                        let name_p = self.cstr("None")?;
                        Ok(self.call(self.host.record_new, &[name_p]))
                    }
                    "print" | "page_title" | "heading" | "text" | "set_bg" | "set_fg"
                    | "set_accent" | "button" | "on_click" => {
                        let id = match callee.as_str() {
                            "print" => self.host.print,
                            "page_title" => self.host.page_title,
                            "heading" => self.host.heading,
                            "text" => self.host.text,
                            "set_bg" => self.host.set_bg,
                            "set_fg" => self.host.set_fg,
                            "set_accent" => self.host.set_accent,
                            "button" => self.host.button,
                            "on_click" => self.host.on_click,
                            _ => unreachable!(),
                        };
                        let ptr = self.call(self.host.str_ptr, &[arg_vs[0]]);
                        self.call(id, &[ptr]);
                        Ok(self.unit())
                    }
                    "assert" => {
                        let b = self.call(self.host.unbox_bool, &[arg_vs[0]]);
                        self.call(self.host.assert, &[b]);
                        Ok(self.unit())
                    }
                    "len" => Ok(self.call(self.host.list_len, &[arg_vs[0]])),
                    "get" => Ok(self.call(self.host.list_get, &[arg_vs[0], arg_vs[1]])),
                    "push" => Ok(self.call(self.host.list_push, &[arg_vs[0], arg_vs[1]])),
                    "str_int" => Ok(self.call(self.host.str_int, &[arg_vs[0]])),
                    "str_len" => Ok(self.call(self.host.str_len, &[arg_vs[0]])),
                    "str_concat" => Ok(self.call(self.host.str_concat, &[arg_vs[0], arg_vs[1]])),
                    "str_slice" => Ok(self.call(
                        self.host.str_slice,
                        &[arg_vs[0], arg_vs[1], arg_vs[2]],
                    )),
                    "sleep_ms" => Ok(self.call(self.host.sleep_ms, &[arg_vs[0]])),
                    "qalloc" => Ok(self.call(self.host.qalloc, &[])),
                    "h" => Ok(self.call(self.host.q_h, &[arg_vs[0]])),
                    "x" => Ok(self.call(self.host.q_x, &[arg_vs[0]])),
                    "measure" => Ok(self.call(self.host.q_measure, &[arg_vs[0]])),
                    "read_file" => Ok(self.call(self.host.read_file, &[arg_vs[0]])),
                    "write_file" => Ok(self.call(self.host.write_file, &[arg_vs[0], arg_vs[1]])),
                    "http_get" => Ok(self.call(self.host.http_get, &[arg_vs[0]])),
                    _ => {
                        let id = *self.fn_ids.get(callee).ok_or_else(|| Error::Compile {
                            message: format!("undefined function `{callee}`"),
                        })?;
                        Ok(self.call(id, &arg_vs))
                    }
                }
            }
        }
    }
}
