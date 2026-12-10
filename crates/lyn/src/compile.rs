//! AST → bytecode (etapa IR ejecutable). Estilo Crafting Interpreters VM.

use std::collections::HashMap;

use crate::ast::{BinOp, Expr, FnItem, Item, Module, Pattern, Stmt};
use crate::check;
use crate::error::{Error, Result};
use crate::debug::UNKNOWN_OFFSET;
use crate::vm::{Chunk, ClosureTmpl, Constant, Op, Program};

/// Type-check and compile a module to a bytecode program.
pub fn compile(module: &Module) -> Result<Program> {
    check::check(module)?;

    let mut fn_index: HashMap<&str, u16> = HashMap::new();
    let mut fns: Vec<&FnItem> = Vec::new();
    for item in &module.items {
        match item {
            Item::Fn(f) => {
                let idx = fns.len() as u16;
                if fn_index.insert(f.name.as_str(), idx).is_some() {
                    return Err(Error::Compile {
                        message: format!("duplicate function `{}`", f.name),
                    });
                }
                fns.push(f);
            }
            Item::Record(_) | Item::Enum(_) | Item::Import { .. } => {}
        }
    }

    let main = *fn_index.get("main").ok_or_else(|| Error::Compile {
        message: "no `main` function".into(),
    })?;

    let mut closures = Vec::new();
    let mut chunks = Vec::with_capacity(fns.len());
    for f in &fns {
        let mut chunk = compile_fn(f, &fn_index, &mut closures)?;
        optimize_chunk(&mut chunk);
        chunks.push(chunk);
    }

    let mut fn_asts = HashMap::new();
    for f in &fns {
        fn_asts.insert(f.name.clone(), (*f).clone());
    }
    let enum_items: Vec<crate::ast::EnumItem> = module
        .items
        .iter()
        .filter_map(|i| match i {
            Item::Enum(e) => Some(e.clone()),
            _ => None,
        })
        .collect();

    Ok(Program {
        chunks,
        main,
        closures,
        fn_asts,
        enum_items,
    })
}

pub fn compile_source(source: &str) -> Result<Program> {
    crate::process_cli::ensure_os_kit();
    let module = crate::parse(source)?;
    compile(&module)
}

pub(crate) fn compile_fn(
    f: &FnItem,
    fn_index: &HashMap<&str, u16>,
    closures: &mut Vec<ClosureTmpl>,
) -> Result<Chunk> {
    let mut cx = FnCompiler {
        chunk: Chunk {
            name: f.name.clone(),
            code: Vec::new(),
            constants: Vec::new(),
            line_table: Vec::new(),
        },
        locals: HashMap::new(),
        fn_index,
        body_spans: &f.body_spans,
        current_offset: UNKNOWN_OFFSET,
        closures,
        fuel_contract: f.contract.fuel.is_some(),
    };

    for p in &f.params {
        let slot = cx.locals.len() as u8;
        cx.locals.insert(p.name.clone(), slot);
    }

    cx.compile_fn_body(&f.body)?;
    cx.emit(Op::Return);
    Ok(cx.chunk)
}

/// Peephole: drop dead ops, fold int binops/cmps, tighten jumps.
pub fn optimize_chunk(chunk: &mut Chunk) {
    sync_line_table(chunk);
    // Pass 1: remove ConstUnit+Pop / GetLocal+Pop / Constant+Pop
    let mut i = 0usize;
    while i + 1 < chunk.code.len() {
        let dead_pair = matches!(
            (&chunk.code[i], &chunk.code[i + 1]),
            (Op::ConstUnit, Op::Pop)
                | (Op::GetLocal(_), Op::Pop)
                | (Op::Constant(_), Op::Pop)
        );
        if dead_pair {
            remove_ops(chunk, i, 2);
            continue;
        }
        i += 1;
    }
    // Pass 2: fold Constant; Constant; arith/cmp (int only)
    i = 0;
    while i + 2 < chunk.code.len() {
        let folded = fold_int_binop(chunk, i);
        if let Some(Folded::Int(n)) = folded {
            replace_triple_with_int(chunk, i, n);
            i += 1;
            continue;
        }
        if let Some(Folded::Bool(b)) = folded {
            replace_triple_with_bool(chunk, i, b);
            i += 1;
            continue;
        }
        i += 1;
    }
    // Pass 3: Jump to next → remove; Jump → Jump chain collapse
    i = 0;
    while i < chunk.code.len() {
        if let Op::Jump(t) = chunk.code[i] {
            let t = t as usize;
            if t == i + 1 {
                remove_ops(chunk, i, 1);
                continue;
            }
            if t != i {
                if let Some(Op::Jump(t2)) = chunk.code.get(t).cloned() {
                    if let Op::Jump(cur) = chunk.code[i] {
                        if t2 != cur {
                            chunk.code[i] = Op::Jump(t2);
                            continue;
                        }
                    }
                }
            }
        }
        if let Op::JumpIfFalse(t) = chunk.code[i] {
            let t = t as usize;
            if let Some(Op::Jump(t2)) = chunk.code.get(t).cloned() {
                if let Op::JumpIfFalse(cur) = chunk.code[i] {
                    if t2 != cur {
                        chunk.code[i] = Op::JumpIfFalse(t2);
                        continue;
                    }
                }
            }
        }
        i += 1;
    }
}

enum Folded {
    Int(i64),
    Bool(bool),
}

fn fold_int_binop(chunk: &Chunk, i: usize) -> Option<Folded> {
    let (Op::Constant(a), Op::Constant(b), op) = (
        &chunk.code[i],
        &chunk.code[i + 1],
        &chunk.code[i + 2],
    ) else {
        return None;
    };
    let (Some(Constant::Int(x)), Some(Constant::Int(y))) = (
        chunk.constants.get(*a as usize),
        chunk.constants.get(*b as usize),
    ) else {
        return None;
    };
    match op {
        Op::Add => Some(Folded::Int(x.wrapping_add(*y))),
        Op::Sub => Some(Folded::Int(x.wrapping_sub(*y))),
        Op::Mul => Some(Folded::Int(x.wrapping_mul(*y))),
        Op::Div if *y != 0 => Some(Folded::Int(x.wrapping_div(*y))),
        Op::Eq => Some(Folded::Bool(x == y)),
        Op::Ne => Some(Folded::Bool(x != y)),
        Op::Lt => Some(Folded::Bool(x < y)),
        Op::Le => Some(Folded::Bool(x <= y)),
        Op::Gt => Some(Folded::Bool(x > y)),
        Op::Ge => Some(Folded::Bool(x >= y)),
        _ => None,
    }
}

fn replace_triple_with_int(chunk: &mut Chunk, i: usize, n: i64) {
    let idx = intern_int(chunk, n);
    chunk.code[i] = Op::Constant(idx);
    chunk.code.remove(i + 1);
    if i + 1 < chunk.line_table.len() {
        chunk.line_table.remove(i + 1);
    }
    chunk.code.remove(i + 1);
    if i + 1 < chunk.line_table.len() {
        chunk.line_table.remove(i + 1);
    }
    retarget_jumps(chunk, i + 1, -2);
}

fn replace_triple_with_bool(chunk: &mut Chunk, i: usize, b: bool) {
    let idx = intern_bool(chunk, b);
    chunk.code[i] = Op::Constant(idx);
    chunk.code.remove(i + 1);
    if i + 1 < chunk.line_table.len() {
        chunk.line_table.remove(i + 1);
    }
    chunk.code.remove(i + 1);
    if i + 1 < chunk.line_table.len() {
        chunk.line_table.remove(i + 1);
    }
    retarget_jumps(chunk, i + 1, -2);
}

fn intern_int(chunk: &mut Chunk, n: i64) -> u16 {
    if let Some(idx) = chunk
        .constants
        .iter()
        .position(|c| matches!(c, Constant::Int(v) if *v == n))
    {
        return idx as u16;
    }
    let idx = chunk.constants.len() as u16;
    chunk.constants.push(Constant::Int(n));
    idx
}

fn intern_bool(chunk: &mut Chunk, b: bool) -> u16 {
    if let Some(idx) = chunk
        .constants
        .iter()
        .position(|c| matches!(c, Constant::Bool(v) if *v == b))
    {
        return idx as u16;
    }
    let idx = chunk.constants.len() as u16;
    chunk.constants.push(Constant::Bool(b));
    idx
}

fn sync_line_table(chunk: &mut Chunk) {
    while chunk.line_table.len() < chunk.code.len() {
        chunk.line_table.push(UNKNOWN_OFFSET);
    }
    chunk.line_table.truncate(chunk.code.len());
}

fn remove_ops(chunk: &mut Chunk, at: usize, n: usize) {
    for _ in 0..n {
        if at < chunk.code.len() {
            chunk.code.remove(at);
        }
        if at < chunk.line_table.len() {
            chunk.line_table.remove(at);
        }
    }
    retarget_jumps(chunk, at, -(n as i32));
}

fn retarget_jumps(chunk: &mut Chunk, at: usize, delta: i32) {
    for op in &mut chunk.code {
        match op {
            Op::Jump(t) | Op::JumpIfFalse(t) => {
                if (*t as usize) >= at {
                    *t = ((*t as i32) + delta).max(0) as u16;
                }
            }
            _ => {}
        }
    }
}

struct FnCompiler<'a> {
    chunk: Chunk,
    locals: HashMap<String, u8>,
    fn_index: &'a HashMap<&'a str, u16>,
    body_spans: &'a [usize],
    current_offset: u32,
    closures: &'a mut Vec<ClosureTmpl>,
    /// #39: true when the function declares `@fuel` — statement boundaries
    /// emit `Op::FuelBurn` so the VM enforces the budget like the interpreter.
    fuel_contract: bool,
}

impl<'a> FnCompiler<'a> {
    fn emit(&mut self, op: Op) -> usize {
        self.chunk.code.push(op);
        self.chunk.line_table.push(self.current_offset);
        self.chunk.code.len() - 1
    }

    fn constant(&mut self, c: Constant) -> Result<u16> {
        if self.chunk.constants.len() >= u16::MAX as usize {
            return Err(Error::Compile {
                message: "too many constants".into(),
            });
        }
        let idx = self.chunk.constants.len() as u16;
        self.chunk.constants.push(c);
        Ok(idx)
    }

    /// Function body: last statement's value becomes the return value (tree-walk parity).
    fn compile_fn_body(&mut self, body: &[Stmt]) -> Result<()> {
        if body.is_empty() {
            self.emit(Op::ConstUnit);
            return Ok(());
        }
        for (i, stmt) in body.iter().enumerate() {
            if let Some(&off) = self.body_spans.get(i) {
                self.current_offset = off as u32;
            }
            let keep = i + 1 == body.len();
            self.compile_stmt(stmt, keep)?;
        }
        Ok(())
    }

    fn compile_block(&mut self, body: &[Stmt]) -> Result<()> {
        for stmt in body {
            self.compile_stmt(stmt, false)?;
        }
        Ok(())
    }

    /// Like `compile_block`, but the last statement's value stays on the stack.
    fn compile_block_value(&mut self, body: &[Stmt]) -> Result<()> {
        if body.is_empty() {
            self.emit(Op::ConstUnit);
            return Ok(());
        }
        let last = body.len() - 1;
        for (i, stmt) in body.iter().enumerate() {
            self.compile_stmt(stmt, i == last)?;
        }
        Ok(())
    }

    fn compile_stmt(&mut self, stmt: &Stmt, keep_value: bool) -> Result<()> {
        // #39: one fuel burn per statement at EVERY block level (mirrors the
        // interpreter's `burn_fuel("statement")` in each `eval_block` loop,
        // including nested if/while bodies) so `--vm` enforces `@fuel` like
        // tree-walk eval. Only functions declaring `@fuel` emit the op.
        if self.fuel_contract {
            self.emit(Op::FuelBurn);
        }
        match stmt {
            Stmt::Let { name, value } => {
                self.compile_expr(value)?;
                if self.locals.len() >= 256 {
                    return Err(Error::Compile {
                        message: "too many locals".into(),
                    });
                }
                let slot = self.locals.len() as u8;
                if self.locals.insert(name.clone(), slot).is_some() {
                    return Err(Error::Compile {
                        message: format!("duplicate local `{name}`"),
                    });
                }
                self.emit(Op::SetLocal(slot));
                if keep_value {
                    self.emit(Op::ConstUnit);
                }
                Ok(())
            }
            Stmt::Assign { name, value } => {
                let slot = *self.locals.get(name).ok_or_else(|| Error::Compile {
                    message: format!("assign undefined `{name}`"),
                })?;
                self.compile_expr(value)?;
                self.emit(Op::SetLocal(slot));
                if keep_value {
                    self.emit(Op::ConstUnit);
                }
                Ok(())
            }
            Stmt::If {
                cond,
                then_body,
                else_body,
            } => {
                self.compile_expr(cond)?;
                let else_jump = self.emit(Op::JumpIfFalse(0));
                if keep_value {
                    self.compile_block_value(then_body)?;
                } else {
                    self.compile_block(then_body)?;
                }
                let end_jump = self.emit(Op::Jump(0));
                self.patch_jump(else_jump)?;
                if keep_value {
                    self.compile_block_value(else_body)?;
                } else {
                    self.compile_block(else_body)?;
                }
                self.patch_jump(end_jump)?;
                Ok(())
            }
            Stmt::While { cond, body } => {
                let loop_start = self.chunk.code.len();
                self.compile_expr(cond)?;
                let exit_jump = self.emit(Op::JumpIfFalse(0));
                self.compile_block(body)?;
                self.emit(Op::Jump(loop_start as u16));
                self.patch_jump(exit_jump)?;
                if keep_value {
                    self.emit(Op::ConstUnit);
                }
                Ok(())
            }
            Stmt::For { name, iter, body } => {
                // Desugar: let __it = iter; let __i = 0; while __i < len(__it) { let name = get(__it,__i); body; __i = __i + 1 }
                self.compile_expr(iter)?;
                let it_slot = self.alloc_local(&format!("__it_{}", self.locals.len()))?;
                self.emit(Op::SetLocal(it_slot));
                let zero = self.constant(Constant::Int(0))?;
                self.emit(Op::Constant(zero));
                let i_slot = self.alloc_local(&format!("__i_{}", self.locals.len()))?;
                self.emit(Op::SetLocal(i_slot));
                let loop_start = self.chunk.code.len();
                self.emit(Op::GetLocal(i_slot));
                self.emit(Op::GetLocal(it_slot));
                self.emit(Op::Len);
                self.emit(Op::Lt);
                let exit_jump = self.emit(Op::JumpIfFalse(0));
                self.emit(Op::GetLocal(it_slot));
                self.emit(Op::GetLocal(i_slot));
                self.emit(Op::Get);
                let x_slot = self.alloc_local(name)?;
                self.emit(Op::SetLocal(x_slot));
                self.compile_block(body)?;
                self.emit(Op::GetLocal(i_slot));
                let one = self.constant(Constant::Int(1))?;
                self.emit(Op::Constant(one));
                self.emit(Op::Add);
                self.emit(Op::SetLocal(i_slot));
                self.emit(Op::Jump(loop_start as u16));
                self.patch_jump(exit_jump)?;
                if keep_value {
                    self.emit(Op::ConstUnit);
                }
                Ok(())
            }
            Stmt::Return { value } => {
                self.compile_expr(value)?;
                self.emit(Op::Return);
                Ok(())
            }
            Stmt::Match { scrutinee, arms } => {
                self.compile_expr(scrutinee)?;
                let slot = self.alloc_local(&format!("__match_{}", self.locals.len()))?;
                self.emit(Op::SetLocal(slot));
                let mut end_jumps = Vec::new();
                for arm in arms {
                    let mut fails = Vec::new();
                    self.emit_pattern_guards(&arm.pattern, slot, &mut fails)?;
                    self.emit_pattern_binds(&arm.pattern, slot)?;
                    if keep_value {
                        self.compile_block_value(&arm.body)?;
                    } else {
                        self.compile_block(&arm.body)?;
                    }
                    end_jumps.push(self.emit(Op::Jump(0)));
                    for j in fails {
                        self.patch_jump(j)?;
                    }
                }
                for j in end_jumps {
                    self.patch_jump(j)?;
                }
                Ok(())
            }
            Stmt::Expr { expr } => {
                self.compile_expr(expr)?;
                if !keep_value {
                    self.emit(Op::Pop);
                }
                Ok(())
            }
        }
    }

    fn patch_jump(&mut self, at: usize) -> Result<()> {
        let target = self.chunk.code.len();
        if target > u16::MAX as usize {
            return Err(Error::Compile {
                message: "jump too far".into(),
            });
        }
        match &mut self.chunk.code[at] {
            Op::Jump(t) | Op::JumpIfFalse(t) => *t = target as u16,
            _ => {
                return Err(Error::Compile {
                    message: "not a jump".into(),
                });
            }
        }
        Ok(())
    }

    fn compile_expr(&mut self, expr: &Expr) -> Result<()> {
        match expr {
            Expr::Str { value } => {
                let i = self.constant(Constant::Str(value.clone()))?;
                self.emit(Op::Constant(i));
            }
            Expr::Int { value } => {
                let i = self.constant(Constant::Int(*value))?;
                self.emit(Op::Constant(i));
            }
            Expr::Float { bits } => {
                let i = self.constant(Constant::Float(*bits))?;
                self.emit(Op::Constant(i));
            }
            Expr::Ascribe { expr, .. } => {
                self.compile_expr(expr)?;
            }
            Expr::Bool { value } => {
                let i = self.constant(Constant::Bool(*value))?;
                self.emit(Op::Constant(i));
            }
            Expr::If {
                cond,
                then,
                else_,
            } => {
                // Ternary (#407): cond; JIF→else; then; JUMP→end; else:; end:
                self.compile_expr(cond)?;
                let j_else = self.emit(Op::JumpIfFalse(0));
                self.compile_expr(then)?;
                let j_end = self.emit(Op::Jump(0));
                self.patch_jump(j_else)?;
                self.compile_expr(else_)?;
                self.patch_jump(j_end)?;
            }
            Expr::Name { name } => {
                if let Some(&slot) = self.locals.get(name) {
                    self.emit(Op::GetLocal(slot));
                } else if self.fn_index.contains_key(name.as_str()) {
                    let i = self.constant(Constant::FnRef(name.clone()))?;
                    self.emit(Op::Constant(i));
                } else if check::is_enum_variant(name) {
                    self.compile_variant(name, 0)?;
                } else {
                    return Err(Error::Compile {
                        message: format!("undefined `{name}`"),
                    });
                }
            }
            Expr::Binary { op, left, right } => {
                if matches!(op, BinOp::And) {
                    // Short-circuit (#25): left; JIF→Lf; right; JUMP→end; Lf: false; end:
                    self.compile_expr(left)?;
                    let j_false = self.emit(Op::JumpIfFalse(0));
                    self.compile_expr(right)?;
                    let j_end = self.emit(Op::Jump(0));
                    self.patch_jump(j_false)?;
                    let i = self.constant(Constant::Bool(false))?;
                    self.emit(Op::Constant(i));
                    self.patch_jump(j_end)?;
                    return Ok(());
                }
                self.compile_expr(left)?;
                self.compile_expr(right)?;
                self.emit(match op {
                    BinOp::Add => Op::Add,
                    BinOp::Sub => Op::Sub,
                    BinOp::Mul => Op::Mul,
                    BinOp::Div => Op::Div,
                    BinOp::Rem => Op::Rem,
                    BinOp::Eq => Op::Eq,
                    BinOp::Ne => Op::Ne,
                    BinOp::Lt => Op::Lt,
                    BinOp::Le => Op::Le,
                    BinOp::Gt => Op::Gt,
                    BinOp::Ge => Op::Ge,
                    BinOp::And => unreachable!(),
                });
            }
            Expr::MemLit { hash } => {
                let i = self.constant(Constant::Str(hash.clone()))?;
                self.emit(Op::MemLit(i));
            }
            Expr::List { elems } => {
                if elems.len() > 255 {
                    return Err(Error::Compile {
                        message: "list too long".into(),
                    });
                }
                for e in elems {
                    self.compile_expr(e)?;
                }
                self.emit(Op::MakeList(elems.len() as u8));
            }
            Expr::RecordLit { name, fields, .. } => {
                let name_i = self.constant(Constant::Str(name.clone()))?;
                let mut field_is = Vec::new();
                for f in fields {
                    field_is.push(self.constant(Constant::Str(f.name.clone()))?);
                    self.compile_expr(&f.value)?;
                }
                self.emit(Op::MakeRecord {
                    name: name_i,
                    fields: field_is,
                });
            }
            Expr::Field { object, field } => {
                self.compile_expr(object)?;
                let i = self.constant(Constant::Str(field.clone()))?;
                self.emit(Op::GetField(i));
            }
            Expr::Index { base, index } => {
                self.compile_expr(base)?;
                self.compile_expr(index)?;
                self.emit(Op::Index);
            }
            Expr::Spawn { callee, args, .. } => {
                for a in args {
                    self.compile_expr(a)?;
                }
                if callee == "sleep_ms" {
                    self.emit(Op::SpawnSleep);
                } else if let Some(&idx) = self.fn_index.get(callee.as_str()) {
                    self.emit(Op::SpawnFn(idx, args.len() as u8));
                } else {
                    self.compile_call_op(callee, args.len())?;
                    self.emit(Op::MakeTask);
                }
            }
            Expr::Await { inner } => {
                self.compile_expr(inner)?;
                self.emit(Op::AwaitTask);
            }
            Expr::Call { callee, args, .. } => {
                if let Some(&slot) = self.locals.get(callee) {
                    self.emit(Op::GetLocal(slot));
                    for a in args {
                        self.compile_expr(a)?;
                    }
                    self.emit(Op::CallValue(args.len() as u8));
                } else {
                    for a in args {
                        self.compile_expr(a)?;
                    }
                    if matches!(callee.as_str(), "Some" | "None" | "Ok" | "Err")
                        || check::is_enum_variant(callee)
                    {
                        self.compile_variant(callee, args.len())?;
                    } else if callee == "range" {
                        self.emit(Op::Range);
                    } else {
                        self.compile_call_op(callee, args.len())?;
                    }
                }
            }
            Expr::MethodCall {
                object,
                method,
                args,
            } => {
                if let Some(prefix) = expr_qual_path(object) {
                    let callee = format!("{prefix}.{method}");
                    if self.fn_index.contains_key(callee.as_str()) {
                        for a in args {
                            self.compile_expr(a)?;
                        }
                        self.compile_call_op(&callee, args.len())?;
                        return Ok(());
                    }
                }
                self.compile_expr(object)?;
                for a in args {
                    self.compile_expr(a)?;
                }
                let mi = self.constant(Constant::Str(method.clone()))?;
                self.emit(Op::MethodCall(mi, args.len() as u8));
            }
            Expr::CallValue { callee, args } => {
                self.compile_expr(callee)?;
                for a in args {
                    self.compile_expr(a)?;
                }
                self.emit(Op::CallValue(args.len() as u8));
            }
            Expr::Closure { params, body } => {
                let mut capture_names = Vec::new();
                free_vars(body, params, &mut capture_names);
                capture_names.retain(|n| self.locals.contains_key(n));
                for n in &capture_names {
                    let slot = self.locals[n];
                    self.emit(Op::GetLocal(slot));
                }
                let idx = self.closures.len() as u16;
                self.closures.push(ClosureTmpl {
                    params: params.clone(),
                    body: *body.clone(),
                    capture_names: capture_names.clone(),
                });
                self.emit(Op::MakeClosure(idx));
            }
            Expr::Try { inner } => {
                self.compile_expr(inner)?;
                self.emit(Op::TryUnwrap);
            }
        }
        Ok(())
    }

    fn alloc_local(&mut self, name: &str) -> Result<u8> {
        if let Some(&s) = self.locals.get(name) {
            return Ok(s);
        }
        if self.locals.len() >= 256 {
            return Err(Error::Compile {
                message: "too many locals".into(),
            });
        }
        let slot = self.locals.len() as u8;
        self.locals.insert(name.to_string(), slot);
        Ok(slot)
    }

    fn emit_pattern_guards(
        &mut self,
        pattern: &Pattern,
        slot: u8,
        fails: &mut Vec<usize>,
    ) -> Result<()> {
        match pattern {
            Pattern::Wild | Pattern::Bind { .. } => Ok(()),
            Pattern::Int { value } => {
                self.emit(Op::GetLocal(slot));
                let i = self.constant(Constant::Int(*value))?;
                self.emit(Op::Constant(i));
                self.emit(Op::Eq);
                fails.push(self.emit(Op::JumpIfFalse(0)));
                Ok(())
            }
            Pattern::Bool { value } => {
                self.emit(Op::GetLocal(slot));
                let i = self.constant(Constant::Bool(*value))?;
                self.emit(Op::Constant(i));
                self.emit(Op::Eq);
                fails.push(self.emit(Op::JumpIfFalse(0)));
                Ok(())
            }
            Pattern::Str { value } => {
                self.emit(Op::GetLocal(slot));
                let i = self.constant(Constant::Str(value.clone()))?;
                self.emit(Op::Constant(i));
                self.emit(Op::Eq);
                fails.push(self.emit(Op::JumpIfFalse(0)));
                Ok(())
            }
            Pattern::Ctor { name, args } => {
                self.emit(Op::GetLocal(slot));
                self.emit(Op::RecordName);
                let i = self.constant(Constant::Str(name.clone()))?;
                self.emit(Op::Constant(i));
                self.emit(Op::Eq);
                fails.push(self.emit(Op::JumpIfFalse(0)));
                for (k, inner) in args.iter().enumerate() {
                    let tmp = self.alloc_local(&format!("__ctor_{slot}_{k}_{}", fails.len()))?;
                    self.emit(Op::GetLocal(slot));
                    let fi = self.constant(Constant::Str(k.to_string()))?;
                    self.emit(Op::GetField(fi));
                    self.emit(Op::SetLocal(tmp));
                    self.emit_pattern_guards(inner, tmp, fails)?;
                }
                Ok(())
            }
            Pattern::Record { name, fields } => {
                self.emit(Op::GetLocal(slot));
                self.emit(Op::RecordName);
                let i = self.constant(Constant::Str(name.clone()))?;
                self.emit(Op::Constant(i));
                self.emit(Op::Eq);
                fails.push(self.emit(Op::JumpIfFalse(0)));
                for (k, f) in fields.iter().enumerate() {
                    let tmp = self.alloc_local(&format!("__rf_{slot}_{k}"))?;
                    self.emit(Op::GetLocal(slot));
                    let fi = self.constant(Constant::Str(f.name.clone()))?;
                    self.emit(Op::GetField(fi));
                    self.emit(Op::SetLocal(tmp));
                    self.emit_pattern_guards(&f.pattern, tmp, fails)?;
                }
                Ok(())
            }
        }
    }

    fn emit_pattern_binds(&mut self, pattern: &Pattern, slot: u8) -> Result<()> {
        match pattern {
            Pattern::Wild | Pattern::Int { .. } | Pattern::Bool { .. } | Pattern::Str { .. } => {
                Ok(())
            }
            Pattern::Bind { name } => {
                let b = self.alloc_local(name)?;
                self.emit(Op::GetLocal(slot));
                self.emit(Op::SetLocal(b));
                Ok(())
            }
            Pattern::Ctor { args, .. } => {
                for (k, inner) in args.iter().enumerate() {
                    let tmp = self.alloc_local(&format!("__ctorb_{slot}_{k}"))?;
                    self.emit(Op::GetLocal(slot));
                    let fi = self.constant(Constant::Str(k.to_string()))?;
                    self.emit(Op::GetField(fi));
                    self.emit(Op::SetLocal(tmp));
                    self.emit_pattern_binds(inner, tmp)?;
                }
                Ok(())
            }
            Pattern::Record { fields, .. } => {
                for (k, f) in fields.iter().enumerate() {
                    let tmp = self.alloc_local(&format!("__rfb_{slot}_{k}"))?;
                    self.emit(Op::GetLocal(slot));
                    let fi = self.constant(Constant::Str(f.name.clone()))?;
                    self.emit(Op::GetField(fi));
                    self.emit(Op::SetLocal(tmp));
                    self.emit_pattern_binds(&f.pattern, tmp)?;
                }
                Ok(())
            }
        }
    }

    fn compile_variant(&mut self, name: &str, argc: usize) -> Result<()> {
        let name_i = self.constant(Constant::Str(name.to_string()))?;
        let mut fields = Vec::new();
        for i in 0..argc {
            fields.push(self.constant(Constant::Str(i.to_string()))?);
        }
        self.emit(Op::MakeRecord {
            name: name_i,
            fields,
        });
        Ok(())
    }

    fn compile_call_op(&mut self, callee: &str, argc: usize) -> Result<()> {
        let canon = crate::stdlib::canonicalize(callee);
        let callee = canon.as_str();
        let op = match callee {
            "print" => Some(Op::Print),
            "page_title" => Some(Op::PageTitle),
            "heading" => Some(Op::Heading),
            "text" => Some(Op::Text),
            "set_bg" => Some(Op::SetBg),
            "set_fg" => Some(Op::SetFg),
            "set_accent" => Some(Op::SetAccent),
            "button" => Some(Op::Button),
            "on_click" => Some(Op::OnClick),
            "assert" => Some(Op::Assert),
            "len" => Some(Op::Len),
            "get" => Some(Op::Get),
            "push" => Some(Op::Push),
            "list_set" => Some(Op::ListSet),
            "list_pop" => Some(Op::ListPop),
            "list_slice" => Some(Op::ListSlice),
            "tensor" => Some(Op::Tensor),
            "tensor_shape" => Some(Op::TensorShape),
            "tensor_rank" => Some(Op::TensorRank),
            "tensor_numel" => Some(Op::TensorNumel),
            "tensor_get" => Some(Op::TensorGet),
            "tensor_reshape" => Some(Op::TensorReshape),
            "tensor_add" => Some(Op::TensorAdd),
            "jvp" => Some(Op::Jvp),
            "grad" => Some(Op::Grad),
            "verified" => Some(Op::EpiWrap(0)),
            "infer" | "assume" => Some(Op::EpiWrap(1)),
            "taint" => Some(Op::EpiWrap(2)),
            "epi_unwrap" => Some(Op::EpiUnwrap),
            "verify_gate" => Some(Op::VerifyGate),
            "intent" => Some(Op::Intent),
            "intent_ok" => Some(Op::IntentOk),
            "intent_wire" => Some(Op::IntentWire),
            "intent_parse" => Some(Op::IntentParse),
            "intent_offer" => Some(Op::IntentOffer),
            "intent_clear_offers" => Some(Op::IntentClearOffers),
            "intent_offers_len" => Some(Op::IntentOffersLen),
            "intent_route" => Some(Op::IntentRoute),
            "task_contract" => Some(Op::TaskContract),
            "task_contract_ok" => Some(Op::TaskContractOk),
            "intent_from_task" => Some(Op::IntentFromTask),
            "run_task" => Some(Op::RunTask),
            "try_task" => Some(Op::TryTask),
            "handshake_hello" => Some(Op::HandshakeHello),
            "handshake_ack" => Some(Op::HandshakeAck),
            "handshake_nack" => Some(Op::HandshakeNack),
            "handshake_ok" => Some(Op::HandshakeOk),
            "handshake_done" => Some(Op::HandshakeDone),
            "handshake_wire" => Some(Op::HandshakeWire),
            "handshake_parse" => Some(Op::HandshakeParse),
            "handshake_negotiate" => Some(Op::HandshakeNegotiate),
            "provenance" => Some(Op::Provenance),
            "provenance_ok" => Some(Op::ProvenanceOk),
            "provenance_hash" => Some(Op::ProvenanceHash),
            "provenance_wire" => Some(Op::ProvenanceWire),
            "provenance_parse" => Some(Op::ProvenanceParse),
            "provenance_extend" => Some(Op::ProvenanceExtend),
            "quota_set" => Some(Op::QuotaSet),
            "quota_clear" => Some(Op::QuotaClear),
            "quota_left" => Some(Op::QuotaLeft),
            "recursion_limit" => Some(Op::RecursionLimit),
            "recursion_limit_clear" => Some(Op::RecursionLimitClear),
            "recursion_depth" => Some(Op::RecursionDepth),
            "recursion_limit_get" => Some(Op::RecursionLimitGet),
            "mem_put" => Some(Op::MemPut),
            "mem_put_acl" => Some(Op::MemPutAcl),
            "mem_get" => Some(Op::MemGet),
            "mem_hash" => Some(Op::MemHash),
            "mem_acl" => Some(Op::MemAcl),
            "mem_has" => Some(Op::MemHas),
            "mem_ref" => Some(Op::MemRef),
            "fork_world" => Some(Op::ForkWorld),
            "commit_world" => Some(Op::CommitWorld),
            "abort_world" => Some(Op::AbortWorld),
            "world_depth" => Some(Op::WorldDepth),
            "world_stash" => Some(Op::WorldStash),
            "world_has_stash" => Some(Op::WorldHasStash),
            "world_drop_stash" => Some(Op::WorldDropStash),
            "merge_world" => Some(Op::MergeWorld),
            "sandbox_active" => Some(Op::SandboxActive),
            "sandbox_has" => Some(Op::SandboxHas),
            "sandbox_grant" => Some(Op::SandboxGrant),
            "sandbox_revoke" => Some(Op::SandboxRevoke),
            "sandbox_enter" => Some(Op::SandboxEnter),
            "sandbox_leave" => Some(Op::SandboxLeave),
            "sandbox_depth" => Some(Op::SandboxDepth),
            "fuse_answers" => Some(Op::FuseAnswers),
            "fuse_intents" => Some(Op::FuseIntents),
            "clock_now" => Some(Op::ClockNow),
            "clock_tick" => Some(Op::ClockTick),
            "clock_merge" => Some(Op::ClockMerge),
            "happens_before" => Some(Op::HappensBefore),
            "introspect" => Some(Op::Introspect),
            "lod_set" => Some(Op::LodSet),
            "lod_get" => Some(Op::LodGet),
            "lod_pick" => Some(Op::LodPick),
            "skill_register" => Some(Op::SkillRegister),
            "skill_has" => Some(Op::SkillHas),
            "skill_version" => Some(Op::SkillVersion),
            "skill_caps" => Some(Op::SkillCaps),
            "skill_len" => Some(Op::SkillLen),
            "scar_record" => Some(Op::ScarRecord),
            "scar_has" => Some(Op::ScarHas),
            "scar_why" => Some(Op::ScarWhy),
            "scar_clear" => Some(Op::ScarClear),
            "scar_len" => Some(Op::ScarLen),
            "constitution_set" => Some(Op::ConstitutionSet),
            "constitution_seal" => Some(Op::ConstitutionSeal),
            "constitution_sealed" => Some(Op::ConstitutionSealed),
            "constitution_has" => Some(Op::ConstitutionHas),
            "constitution_get" => Some(Op::ConstitutionGet),
            "constitution_ok" => Some(Op::ConstitutionOk),
            "constitution_len" => Some(Op::ConstitutionLen),
            "resource_compute" => Some(Op::ResourceCompute),
            "resource_compute_clear" => Some(Op::ResourceComputeClear),
            "entropy_set" => Some(Op::EntropySet),
            "entropy_clear" => Some(Op::EntropyClear),
            "entropy_left" => Some(Op::EntropyLeft),
            "entropy_used" => Some(Op::EntropyUsed),
            "stagnation_limit" => Some(Op::StagnationLimit),
            "stagnation_observe" => Some(Op::StagnationObserve),
            "stagnation_streak" => Some(Op::StagnationStreak),
            "stagnation_clear" => Some(Op::StagnationClear),
            "stagnation_limit_get" => Some(Op::StagnationLimitGet),
            "checkpoint" => Some(Op::Checkpoint),
            "checkpoint_has" => Some(Op::CheckpointHas),
            "rewind" => Some(Op::Rewind),
            "checkpoint_len" => Some(Op::CheckpointLen),
            "label" => Some(Op::Label),
            "label_of" => Some(Op::LabelOf),
            "label_unwrap" => Some(Op::LabelUnwrap),
            "label_ok" => Some(Op::LabelOk),
            "label_flows" => Some(Op::LabelFlows),
            "audit_append" => Some(Op::AuditAppend),
            "audit_root" => Some(Op::AuditRoot),
            "audit_len" => Some(Op::AuditLen),
            "audit_verify" => Some(Op::AuditVerify),
            "audit_reload" => Some(Op::AuditReload),
            "cap_block_enter" => Some(Op::CapBlockEnter),
            "cap_block_leave" => Some(Op::CapBlockLeave),
            "state_checkpoint" => Some(Op::StateCheckpoint),
            "state_cap" => Some(Op::StateCap),
            "state_len" => Some(Op::StateLen),
            "state_at" => Some(Op::StateAt),
            "state_rewind" => Some(Op::StateRewind),
            "rep_record" => Some(Op::RepRecord),
            "rep_score" => Some(Op::RepScore),
            "rep_calibration" => Some(Op::RepCalibration),
            "rep_has" => Some(Op::RepHas),
            "rep_len" => Some(Op::RepLen),
            "degrade_set" => Some(Op::DegradeSet),
            "degrade_mode" => Some(Op::DegradeMode),
            "degrade_mode_get" => Some(Op::DegradeModeGet),
            "degrade_route" => Some(Op::DegradeRoute),
            "degrade_len" => Some(Op::DegradeLen),
            "foreign" => Some(Op::Foreign),
            "boundary_admit" => Some(Op::BoundaryAdmit),
            "is_foreign" => Some(Op::IsForeign),
            "intent_offer_lat" => Some(Op::IntentOfferLat),
            "intent_route_fast" => Some(Op::IntentRouteFast),
            "str_int" => Some(Op::StrInt),
            "str_float" => Some(Op::StrFloat),
            "qalloc" => Some(Op::Qalloc),
            "h" => Some(Op::H),
            "x" => Some(Op::X),
            "y" => Some(Op::Y),
            "z" => Some(Op::Z),
            "s" => Some(Op::SGate),
            "t" => Some(Op::TGate),
            "rx" => Some(Op::Rx),
            "ry" => Some(Op::Ry),
            "rz" => Some(Op::Rz),
            "cnot" | "cx" => Some(Op::Cnot),
            "cz" => Some(Op::Cz),
            "swap" => Some(Op::Swap),
            "toffoli" | "ccx" => Some(Op::Toffoli),
            "quantum_reset" => Some(Op::QuantumReset),
            "quantum_barrier" => Some(Op::QuantumBarrier),
            "measure" => Some(Op::Measure),
            "measure_shots" => Some(Op::MeasureShots),
            "measure_inferred" => Some(Op::MeasureInferred),
            "quantum_gate_count" => Some(Op::QuantumGateCount),
            "quantum_depth" => Some(Op::QuantumDepth),
            "quantum_fidelity" => Some(Op::QuantumFidelity),
            "quantum_dump" => Some(Op::QuantumDump),
            "quantum_bloch" => Some(Op::QuantumBloch),
            "read_file" => Some(Op::ReadFile),
            "write_file" => Some(Op::WriteFile),
            "http_get" => Some(Op::HttpGet),
            "str_len" => Some(Op::StrLen),
            "str_concat" => Some(Op::StrConcat),
            "str_slice" => Some(Op::StrSlice),
            "str_format" => Some(Op::StrFormat),
            "sleep_ms" => Some(Op::SleepMs),
            "map_new" => Some(Op::MapNew),
            "map_set" => Some(Op::MapSet),
            "map_get" => Some(Op::MapGet),
            "map_has" => Some(Op::MapHas),
            "map_keys" => Some(Op::MapKeys),
            "abs" => Some(Op::Abs),
            "min" => Some(Op::Min),
            "max" => Some(Op::Max),
            "clamp" => Some(Op::Clamp),
            "list_sum" => Some(Op::ListSum),
            "list_rev" => Some(Op::ListRev),
            "list_map" => Some(Op::ListMap),
            "list_filter" => Some(Op::ListFilter),
            "json_parse" => Some(Op::JsonParse),
            "json_stringify" => Some(Op::JsonStringify),
            "join" => Some(Op::Join),
            "join_all" => Some(Op::JoinAll),
            "timeout_ms" => Some(Op::TimeoutMs),
            "chan_new" => Some(Op::ChanNew),
            "chan_send" => Some(Op::ChanSend),
            "chan_recv" => Some(Op::ChanRecv),
            "chan_try_recv" => Some(Op::ChanTryRecv),
            "select_ms" => Some(Op::SelectMs),
            "select2_ms" => Some(Op::Select2Ms),
            "tui_open" => Some(Op::TuiOpen),
            "tui_close" => Some(Op::TuiClose),
            "tui_clear" => Some(Op::TuiClear),
            "tui_put" => Some(Op::TuiPut),
            "tui_cols" => Some(Op::TuiCols),
            "tui_rows" => Some(Op::TuiRows),
            "tui_present" => Some(Op::TuiPresent),
            "tui_poll_key" => Some(Op::TuiPollKey),
            "tui_push_key" => Some(Op::TuiPushKey),
            "tui_live" => Some(Op::TuiLive),
            "tui_theme" => Some(Op::TuiTheme),
            "tui_layout" => Some(Op::TuiLayout),
            "tui_masthead" => Some(Op::TuiMasthead),
            "tui_status" => Some(Op::TuiStatus),
            "tui_title" => Some(Op::TuiTitle),
            "tui_tabs" => Some(Op::TuiTabs),
            "tui_pane" => Some(Op::TuiPane),
            "tui_focus" => Some(Op::TuiFocus),
            "tui_header_right" => Some(Op::TuiHeaderRight),
            "tui_spinner" => Some(Op::TuiSpinner),
            "tui_scan" => Some(Op::TuiScan),
            "tui_scan_line" => Some(Op::TuiScanLine),
            "tui_scan_indented" => Some(Op::TuiScanIndented),
            "tui_request_animate" => Some(Op::TuiRequestAnimate),
            "tui_animating" => Some(Op::TuiAnimating),
            "tui_studio_split" => Some(Op::TuiStudioSplit),
            "tui_studio_top" => Some(Op::TuiStudioTop),
            "tui_section" => Some(Op::TuiSection),
            "tui_list_row" => Some(Op::TuiListRow),
            "tui_line" => Some(Op::TuiLine),
            "tui_sql_line" => Some(Op::TuiSqlLine),
            "tui_sql_edit_line" => Some(Op::TuiSqlEditLine),
            "tui_aside" => Some(Op::TuiAside),
            "tui_footer_brand" => Some(Op::TuiFooterBrand),
            "tui_footer" => Some(Op::TuiFooter),
            "tui_modal" => Some(Op::TuiModal),
            "tui_modal_clear" => Some(Op::TuiModalClear),
            "tui_modal_open" => Some(Op::TuiModalOpen),
            "tui_modal_results" => Some(Op::TuiModalResults),
            "tui_results_grid" => Some(Op::TuiResultsGrid),
            "now_ms" => Some(Op::NowMs),
            "random_seed" => Some(Op::RandomSeed),
            "random_int" => Some(Op::RandomInt),
            "rea_available" => Some(Op::ReaAvailable),
            "rea_analyze" => Some(Op::ReaAnalyze),
            "stats_available" => Some(Op::StatsAvailable),
            "ml_available" => Some(Op::MlAvailable),
            _ => None,
        };
        if let Some(op) = op {
            self.emit(op);
        } else if crate::host_kits::has_kit_builtin(callee) {
            let name_i = self.constant(crate::vm::Constant::Str(callee.to_string()))?;
            self.emit(Op::HostCall(name_i, argc as u8));
        } else if crate::batch::is_batch_builtin(callee)
            || crate::tool_stream::is_builtin(callee)
            || crate::tensor_dsl::is_builtin(callee)
        {
            // #35: tool_stream / tensor_dsl are statically-dispatched modules
            // (not kits) — the VM must route them like batch builtins or
            // `--vm`/`--parity` fails closed on them.
            let name_i = self.constant(crate::vm::Constant::Str(callee.to_string()))?;
            self.emit(Op::RuntimeBuiltin(name_i, argc as u8));
        } else if let Some(&idx) = self.fn_index.get(callee) {
            self.emit(Op::Call(idx, argc as u8));
        } else {
            return Err(Error::Compile {
                message: format!("undefined function `{callee}`"),
            });
        }
        Ok(())
    }
}

fn expr_qual_path(expr: &Expr) -> Option<String> {
    match expr {
        Expr::Name { name } => Some(name.clone()),
        Expr::Field { object, field } => {
            let prefix = expr_qual_path(object)?;
            Some(format!("{prefix}.{field}"))
        }
        _ => None,
    }
}

fn free_vars(expr: &Expr, bound: &[String], out: &mut Vec<String>) {
    match expr {
        Expr::Name { name } => {
            if !bound.contains(name) && !out.contains(name) {
                out.push(name.clone());
            }
        }
        Expr::List { elems } => {
            for e in elems {
                free_vars(e, bound, out);
            }
        }
        Expr::RecordLit { fields, .. } => {
            for f in fields {
                free_vars(&f.value, bound, out);
            }
        }
        Expr::Field { object, .. } => free_vars(object, bound, out),
        Expr::Index { base, index } => {
            free_vars(base, bound, out);
            free_vars(index, bound, out);
        }
        Expr::Call { args, .. } | Expr::Spawn { args, .. } => {
            for a in args {
                free_vars(a, bound, out);
            }
        }
        Expr::CallValue { callee, args } => {
            free_vars(callee, bound, out);
            for a in args {
                free_vars(a, bound, out);
            }
        }
        Expr::MethodCall { object, args, .. } => {
            free_vars(object, bound, out);
            for a in args {
                free_vars(a, bound, out);
            }
        }
        Expr::Closure { params, body } => {
            let mut b = bound.to_vec();
            b.extend(params.iter().cloned());
            free_vars(body, &b, out);
        }
        Expr::Try { inner } | Expr::Await { inner } | Expr::Ascribe { expr: inner, .. } => {
            free_vars(inner, bound, out)
        }
        Expr::If {
            cond,
            then,
            else_,
        } => {
            free_vars(cond, bound, out);
            free_vars(then, bound, out);
            free_vars(else_, bound, out);
        }
        Expr::Binary { left, right, .. } => {
            free_vars(left, bound, out);
            free_vars(right, bound, out);
        }
        Expr::Str { .. }
        | Expr::Int { .. }
        | Expr::Float { .. }
        | Expr::Bool { .. }
        | Expr::MemLit { .. } => {}
    }
}
