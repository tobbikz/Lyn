//! AOT: Cranelift → object file, linked with liblyn.a (host heap ABI).

use std::collections::HashMap;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

use cranelift::codegen;
use cranelift::codegen::ir::UserFuncName;
use cranelift::prelude::*;
use cranelift_module::{DataDescription, DataId, FuncId, Linkage, Module, default_libcall_names};
use cranelift_native;
use cranelift_object::{ObjectBuilder, ObjectModule};

use crate::ast::{BinOp, Expr, FnItem, Item, Module as LynModule, Stmt};
use crate::check;
use crate::error::{Error, Result};
/// Compile Lyn source to a relocatable object (ELF/Mach-O/COFF).
pub fn emit_object_bytes(source: &str) -> Result<Vec<u8>> {
    let module = crate::parse(source)?;
    emit_object_module(&module)
}

pub fn emit_object_module(lyn: &LynModule) -> Result<Vec<u8>> {
    check::check(lyn)?;
    let mut eng = AotEngine::new()?;
    eng.compile_module(lyn)?;
    eng.finish_bytes()
}

pub fn write_object_file(source: &str, out: &Path) -> Result<()> {
    let bytes = emit_object_bytes(source)?;
    fs::write(out, bytes).map_err(|e| Error::Compile {
        message: format!("write {}: {e}", out.display()),
    })
}

/// Emit relocatable object, then write a **machine** instruction listing (not VM `--disasm`).
///
/// Uses `llvm-objdump` or `objdump -d` on the AOT object. This is Lyn → Cranelift → ELF → asm
/// listing — **not** a Lyn→C source transpile.
pub fn write_asm_listing(source: &str, out: &Path) -> Result<()> {
    let obj = out.with_extension("o");
    write_object_file(source, &obj)?;
    let dump = dump_machine_asm(&obj)?;
    let header = format!(
        "; lyn --emit-asm — machine listing of AOT object (Cranelift → ELF)\n; object: {}\n; not Lyn→C source; runtime link uses runtime/lyn_rt.c via --build\n\n",
        obj.display()
    );
    fs::write(out, format!("{header}{dump}")).map_err(|e| Error::Compile {
        message: format!("write {}: {e}", out.display()),
    })?;
    Ok(())
}

fn dump_machine_asm(obj: &Path) -> Result<String> {
    let candidates = ["llvm-objdump", "objdump"];
    let mut last_err = String::from("no objdump");
    for bin in candidates {
        let output = Command::new(bin)
            .arg("-d")
            .arg(obj)
            .output();
        match output {
            Ok(o) if o.status.success() => {
                let stdout = String::from_utf8_lossy(&o.stdout).into_owned();
                if stdout.trim().is_empty() {
                    last_err = format!("{bin} -d produced empty listing");
                    continue;
                }
                return Ok(stdout);
            }
            Ok(o) => {
                last_err = format!(
                    "{bin} -d failed: {}",
                    String::from_utf8_lossy(&o.stderr).trim()
                );
            }
            Err(e) => {
                last_err = format!("spawn {bin}: {e}");
            }
        }
    }
    Err(Error::Compile {
        message: format!("emit-asm: {last_err}"),
    })
}

/// Emit object + link `runtime/lyn_rt.c` + Lyn host staticlib → executable.
pub fn build_executable(source: &str, out: &Path) -> Result<()> {
    let obj = out.with_extension("o");
    write_object_file(source, &obj)?;
    let rt = runtime_c_path()?;
    let host_a = find_liblyn_static()?;
    let status = Command::new("cc")
        .arg("-O2")
        .arg(&rt)
        .arg(&obj)
        .arg(&host_a)
        .arg("-ldl")
        .arg("-lpthread")
        .arg("-lm")
        .arg("-o")
        .arg(out)
        .status()
        .map_err(|e| Error::Compile {
            message: format!("spawn cc: {e}"),
        })?;
    if !status.success() {
        return Err(Error::Compile {
            message: format!(
                "cc failed linking {} (host {})",
                out.display(),
                host_a.display()
            ),
        });
    }
    let _ = fs::remove_file(&obj);
    Ok(())
}

fn runtime_c_path() -> Result<PathBuf> {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let candidates = [
        manifest.join("../../runtime/lyn_rt.c"),
        PathBuf::from("runtime/lyn_rt.c"),
    ];
    for c in candidates {
        if c.exists() {
            return Ok(c.canonicalize().unwrap_or(c));
        }
    }
    Err(Error::Compile {
        message: "runtime/lyn_rt.c not found".into(),
    })
}

fn find_liblyn_static() -> Result<PathBuf> {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let target = manifest.join("../../target");
    let mut found: Vec<PathBuf> = Vec::new();
    for profile in ["debug", "release"] {
        let root = target.join(profile);
        collect_liblyn_a(&root, &mut found);
    }
    found.sort_by_key(|p| {
        fs::metadata(p)
            .and_then(|m| m.modified())
            .ok()
            .unwrap_or(std::time::SystemTime::UNIX_EPOCH)
    });
    found.pop().ok_or_else(|| Error::Compile {
        message: "liblyn*.a not found — run `cargo build -p lyn` first".into(),
    })
}

fn collect_liblyn_a(dir: &Path, out: &mut Vec<PathBuf>) {
    let Ok(rd) = fs::read_dir(dir) else {
        return;
    };
    for ent in rd.flatten() {
        let path = ent.path();
        if path.is_dir() {
            collect_liblyn_a(&path, out);
        } else if let Some(name) = path.file_name().and_then(|n| n.to_str()) {
            if (name == "liblyn.a" || (name.starts_with("liblyn-") && name.ends_with(".a")))
                && !name.contains("rmeta")
            {
                out.push(path);
            }
        }
    }
}

struct HostIds {
    box_int: FuncId,
    box_bool: FuncId,
    box_str: FuncId,
    cstr_trust: FuncId,
    box_unit: FuncId,
    unbox_int: FuncId,
    int_div: FuncId,
    unbox_bool: FuncId,
    str_ptr: FuncId,
    str_len: FuncId,
    str_concat: FuncId,
    str_slice: FuncId,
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
}

struct AotEngine {
    builder_context: FunctionBuilderContext,
    ctx: codegen::Context,
    data_description: DataDescription,
    module: ObjectModule,
    ptr_ty: types::Type,
    host: HostIds,
    fn_ids: HashMap<String, FuncId>,
    string_ids: HashMap<String, DataId>,
}

fn import_unary(
    module: &mut ObjectModule,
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

fn import_nullary(module: &mut ObjectModule, name: &str, ptr_ty: types::Type) -> Result<FuncId> {
    let mut sig = module.make_signature();
    sig.returns.push(AbiParam::new(ptr_ty));
    module
        .declare_function(name, Linkage::Import, &sig)
        .map_err(|e| Error::Compile {
            message: e.to_string(),
        })
}

fn import_binary(module: &mut ObjectModule, name: &str, ptr_ty: types::Type) -> Result<FuncId> {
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

/// #38 — three-pointer-arg import (e.g. `lyn_str_slice(Str, Int, Int)`).
fn import_ternary(module: &mut ObjectModule, name: &str, ptr_ty: types::Type) -> Result<FuncId> {
    let mut sig = module.make_signature();
    sig.params.push(AbiParam::new(ptr_ty));
    sig.params.push(AbiParam::new(ptr_ty));
    sig.params.push(AbiParam::new(ptr_ty));
    sig.returns.push(AbiParam::new(ptr_ty));
    module
        .declare_function(name, Linkage::Import, &sig)
        .map_err(|e| Error::Compile {
            message: e.to_string(),
        })
}


impl AotEngine {
    fn new() -> Result<Self> {
        let mut flag_builder = settings::builder();
        flag_builder
            .set("is_pic", "true")
            .map_err(|e| Error::Compile {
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

        let builder = ObjectBuilder::new(isa, "lyn", default_libcall_names()).map_err(|e| {
            Error::Compile {
                message: e.to_string(),
            }
        })?;
        let mut module = ObjectModule::new(builder);
        let ptr_ty = module.target_config().pointer_type();

        let box_unit = import_nullary(&mut module, "lyn_box_unit", ptr_ty)?;
        let list_new = import_nullary(&mut module, "lyn_list_new", ptr_ty)?;
        let qalloc = import_nullary(&mut module, "lyn_qalloc", ptr_ty)?;

        let box_int = import_unary(&mut module, "lyn_box_int", ptr_ty, true)?;
        let box_bool = import_unary(&mut module, "lyn_box_bool", ptr_ty, true)?;
        let box_str = import_unary(&mut module, "lyn_box_str", ptr_ty, true)?;
        let cstr_trust = import_unary(&mut module, "lyn_cstr_trust", ptr_ty, true)?;
        let unbox_int = import_unary(&mut module, "lyn_unbox_int", ptr_ty, true)?;
        let int_div = import_binary(&mut module, "lyn_int_div", ptr_ty)?;
        let unbox_bool = import_unary(&mut module, "lyn_unbox_bool", ptr_ty, true)?;
        let str_ptr = import_unary(&mut module, "lyn_str_ptr", ptr_ty, true)?;
        let list_len = import_unary(&mut module, "lyn_list_len", ptr_ty, true)?;
        let record_new = import_unary(&mut module, "lyn_record_new", ptr_ty, true)?;
        let str_int = import_unary(&mut module, "lyn_str_int", ptr_ty, true)?;
        // #38 — core Str builtins (host ABI already implements them; native
        // path uses the same functions).
        let str_len = import_unary(&mut module, "lyn_str_len", ptr_ty, true)?;
        let str_concat = import_binary(&mut module, "lyn_str_concat", ptr_ty)?;
        let str_slice = import_ternary(&mut module, "lyn_str_slice", ptr_ty)?;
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
                cstr_trust,
                box_unit,
                unbox_int,
                int_div,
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
                    let (link_name, linkage) = if f.name == "main" {
                        ("lyn_main", Linkage::Export)
                    } else {
                        (f.name.as_str(), Linkage::Local)
                    };
                    let id = self
                        .module
                        .declare_function(link_name, linkage, &sig)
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

        Ok(())
    }

    fn finish_bytes(self) -> Result<Vec<u8>> {
        let product = self.module.finish();
        let bytes = product.emit().map_err(|e| Error::Compile {
            message: format!("object emit: {e}"),
        })?;
        Ok(bytes)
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
            let ret = tx.compile_fn_body(&f.body)?;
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
    module: &'a mut ObjectModule,
    host: &'a HostIds,
    fn_ids: &'a HashMap<String, FuncId>,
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
        let id = *self.string_ids.get(s).ok_or_else(|| Error::Compile {
            message: format!("missing string data for {s:?}"),
        })?;
        let gv = self.module.declare_data_in_func(id, self.builder.func);
        let p = self.builder.ins().symbol_value(self.ptr_ty, gv);
        // #37: `.rodata` literals are static but absent from the host intern
        // arena — register the pointer (idempotent) so host cstr provenance
        // guards (`box_str`/`record_*`) accept it.
        Ok(self.call(self.host.cstr_trust, &[p]))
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

    /// F-LANG-01 / #35 — same tail-value rule as `native.rs`: a block's value
    /// is its last statement's value. Dense-if/match as fn body must return
    /// the branch value (not Unit), or AOT ELFs SIGSEGV on unbox/print.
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
                message: "for/return not in AOT yet — use --run/--vm/--native".into(),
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
            Expr::Float { .. } => Err(Error::Compile {
                message: "Float literals not supported in AOT yet".into(),
            }),
            Expr::Ascribe { expr, .. } => self.compile_cl_expr(expr),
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
                        message: "rem/&& not in AOT yet".into(),
                    }),
                    BinOp::Add | BinOp::Sub | BinOp::Mul | BinOp::Div | BinOp::Lt | BinOp::Le
                    | BinOp::Gt | BinOp::Ge => {
                        let l = self.call(self.host.unbox_int, &[lh]);
                        let r = self.call(self.host.unbox_int, &[rh]);
                        match op {
                            BinOp::Add => {
                                let n = self.builder.ins().iadd(l, r);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Sub => {
                                let n = self.builder.ins().isub(l, r);
                                Ok(self.call(self.host.box_int, &[n]))
                            }
                            BinOp::Mul => {
                                let n = self.builder.ins().imul(l, r);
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
                message: "closures/try/call-value/methods/mem-lit/ternary not in AOT yet".into(),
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
                    // #38 — core Str builtins (same host ABI as native).
                    "str_len" => Ok(self.call(self.host.str_len, &[arg_vs[0]])),
                    "str_concat" => {
                        Ok(self.call(self.host.str_concat, &[arg_vs[0], arg_vs[1]]))
                    }
                    "str_slice" => Ok(self.call(
                        self.host.str_slice,
                        &[arg_vs[0], arg_vs[1], arg_vs[2]],
                    )),
                    "qalloc" => Ok(self.call(self.host.qalloc, &[])),
                    "h" => Ok(self.call(self.host.q_h, &[arg_vs[0]])),
                    "x" => Ok(self.call(self.host.q_x, &[arg_vs[0]])),
                    "measure" => Ok(self.call(self.host.q_measure, &[arg_vs[0]])),
                    "read_file" => Ok(self.call(self.host.read_file, &[arg_vs[0]])),
                    "write_file" => Ok(self.call(self.host.write_file, &[arg_vs[0], arg_vs[1]])),
                    "http_get" => Ok(self.call(self.host.http_get, &[arg_vs[0]])),
                    _ => {
                        if let Some(id) = self.fn_ids.get(callee) {
                            let id = *id;
                            return Ok(self.call(id, &arg_vs));
                        }
                        // #38: a *known* builtin the AOT backend lacks gets an
                        // honest E400 with the workaround, not "undefined function".
                        if crate::stdlib::builtins().iter().any(|b| b.name == callee) {
                            return Err(Error::Compile {
                                message: format!(
                                    "`{callee}` is not supported by the AOT backend (supported: print, assert, str_int, str_len, str_concat, str_slice, len, get, push, qalloc/h/x/measure, read_file, write_file, http_get, spawn/task_await, web-UI kit) — use --run/--vm/--native"
                                ),
                            });
                        }
                        Err(Error::Compile {
                            message: format!("undefined function `{callee}`"),
                        })
                    }
                }
            }
        }
    }
}
