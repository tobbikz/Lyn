//! Stack bytecode VM — full surface parity with tree-walk (`--run`).

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Expr, FnItem};
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::host;

#[derive(Debug, Clone, PartialEq)]
pub enum Constant {
    Str(String),
    Int(i64),
    Float(u64),
    Bool(bool),
    FnRef(String),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Op {
    Constant(u16),
    ConstUnit,
    GetLocal(u8),
    SetLocal(u8),
    Add,
    Sub,
    Mul,
    Div,
    Eq,
    Ne,
    Lt,
    Le,
    Gt,
    Ge,
    Jump(u16),
    JumpIfFalse(u16),
    Pop,
    Print,
    PageTitle,
    Heading,
    Text,
    SetBg,
    SetFg,
    SetAccent,
    Button,
    OnClick,
    Assert,
    /// Pop N elems (top = last); push List.
    MakeList(u8),
    /// Pop N field values (same order as `fields`); name + field name consts.
    MakeRecord {
        name: u16,
        fields: Vec<u16>,
    },
    GetField(u16),
    /// Pop record → Str(name)
    RecordName,
    /// Pop index, pop base → element.
    Index,
    Len,
    Get,
    Push,
    StrInt,
    StrFloat,
    Qalloc,
    H,
    X,
    Measure,
    ReadFile,
    WriteFile,
    HttpGet,
    StrLen,
    StrConcat,
    StrSlice,
    StrFormat,
    SleepMs,
    /// Pop value → completed Task id
    MakeTask,
    /// Pop ms Int → concurrent sleep Task
    SpawnSleep,
    /// Spawn user function (chunk idx, argc) on a thread
    SpawnFn(u16, u8),
    /// Pop Task → await join
    AwaitTask,
    Call(u16, u8),
    /// External kit builtin (name constant idx, argc).
    HostCall(u16, u8),
    /// Pop callable + argc args; call FnRef/Closure.
    CallValue(u8),
    /// Pop N capture values; push Closure from program template.
    MakeClosure(u16),
    /// Pop Result; Ok→payload, Err→return from fn.
    TryUnwrap,
    /// Pop end, pop start → List[Int] half-open range.
    Range,
    MapNew,
    MapSet,
    MapGet,
    MapHas,
    MapKeys,
    Abs,
    Min,
    Max,
    Clamp,
    ListSum,
    ListRev,
    ListMap,
    ListFilter,
    JsonParse,
    JsonStringify,
    Join,
    JoinAll,
    TimeoutMs,
    ChanNew,
    ChanSend,
    ChanRecv,
    ChanTryRecv,
    SelectMs,
    Select2Ms,
    /// Pop argc args + object; resolve `Type.method` and call.
    MethodCall(u16, u8),
    TuiOpen,
    TuiClose,
    TuiClear,
    TuiPut,
    TuiCols,
    TuiRows,
    TuiPresent,
    TuiPollKey,
    TuiPushKey,
    TuiLive,
    TuiTheme,
    TuiLayout,
    TuiMasthead,
    TuiStatus,
    TuiTitle,
    TuiTabs,
    TuiPane,
    TuiFocus,
    TuiHeaderRight,
    TuiSpinner,
    TuiSection,
    TuiListRow,
    TuiLine,
    TuiAside,
    TuiFooterBrand,
    TuiFooter,
    TuiModal,
    TuiModalClear,
    TuiModalOpen,
    TuiModalResults,
    TuiResultsGrid,
    NowMs,
    RandomSeed,
    RandomInt,
    ReaAvailable,
    ReaAnalyze,
    Return,
}

#[derive(Debug, Clone)]
pub struct ClosureTmpl {
    pub params: Vec<String>,
    pub body: Expr,
    pub capture_names: Vec<String>,
}

#[derive(Debug, Clone)]
pub struct Chunk {
    pub name: String,
    pub code: Vec<Op>,
    pub constants: Vec<Constant>,
    /// Parallel to `code`: source byte offset per opcode (`u32::MAX` = unknown).
    pub line_table: Vec<u32>,
}

#[derive(Debug, Clone)]
pub struct Program {
    pub chunks: Vec<Chunk>,
    pub main: u16,
    pub closures: Vec<ClosureTmpl>,
    pub fn_asts: HashMap<String, FnItem>,
    /// Enum decls for Wave4 runtime registry.
    pub enum_items: Vec<crate::ast::EnumItem>,
}

struct Frame {
    chunk: usize,
    ip: usize,
    locals: Vec<Value>,
}

/// Execute program; `print` writes to `out`.
pub fn execute(program: &Program, out: &mut dyn Write) -> Result<Value> {
    execute_with_hook(program, out, &mut |_, _, _| Ok(()))
}

/// Execute with a per-opcode hook `(chunk_idx, ip, op)` for debuggers.
pub fn execute_with_hook(
    program: &Program,
    out: &mut dyn Write,
    hook: &mut dyn FnMut(usize, usize, &Op) -> Result<()>,
) -> Result<Value> {
    host::reset();
    crate::check::install_wave4_enums(&program.enum_items);
    let main = program.main as usize;
    if main >= program.chunks.len() {
        return Err(Error::Runtime {
            message: "bad main index".into(),
        });
    }

    let mut stack: Vec<Value> = Vec::new();
    let mut frames = vec![Frame {
        chunk: main,
        ip: 0,
        locals: Vec::new(),
    }];

    loop {
        let (chunk_idx, ip, op) = {
            let frame = frames.last_mut().ok_or_else(|| Error::Runtime {
                message: "empty frame stack".into(),
            })?;
            let chunk = program.chunks.get(frame.chunk).ok_or_else(|| Error::Runtime {
                message: "bad chunk".into(),
            })?;
            if frame.ip >= chunk.code.len() {
                return Err(Error::Runtime {
                    message: format!("ip out of range in `{}`", chunk.name),
                });
            }
            let ip = frame.ip;
            let op = chunk.code[frame.ip].clone();
            frame.ip += 1;
            (frame.chunk, ip, op)
        };

        hook(chunk_idx, ip, &op)?;

        match op {
            Op::Constant(i) => {
                let c = program.chunks[chunk_idx]
                    .constants
                    .get(i as usize)
                    .ok_or_else(|| Error::Runtime {
                        message: "bad constant".into(),
                    })?;
                stack.push(match c {
                    Constant::Str(s) => Value::Str(s.clone()),
                    Constant::Int(n) => Value::Int(*n),
                    Constant::Float(bits) => Value::Float(f64::from_bits(*bits)),
                    Constant::Bool(b) => Value::Bool(*b),
                    Constant::FnRef(n) => Value::FnRef(n.clone()),
                });
            }
            Op::ConstUnit => stack.push(Value::Unit),
            Op::GetLocal(slot) => {
                let frame = frames.last().unwrap();
                let v = frame.locals.get(slot as usize).cloned().ok_or_else(|| {
                    Error::Runtime {
                        message: format!("get local {slot}"),
                    }
                })?;
                stack.push(v);
            }
            Op::SetLocal(slot) => {
                let v = pop(&mut stack)?;
                let frame = frames.last_mut().unwrap();
                let slot = slot as usize;
                if slot >= frame.locals.len() {
                    frame.locals.resize(slot + 1, Value::Unit);
                }
                frame.locals[slot] = v;
            }
            Op::Add | Op::Sub | Op::Mul | Op::Div => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(arith(&op, l, r)?);
            }
            Op::Eq => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(Value::Bool(l == r));
            }
            Op::Ne => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(Value::Bool(l != r));
            }
            Op::Lt | Op::Le | Op::Gt | Op::Ge => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(cmp(&op, l, r)?);
            }
            Op::Jump(target) => {
                frames.last_mut().unwrap().ip = target as usize;
            }
            Op::JumpIfFalse(target) => {
                let cond = pop(&mut stack)?;
                match cond {
                    Value::Bool(false) => frames.last_mut().unwrap().ip = target as usize,
                    Value::Bool(true) => {}
                    _ => {
                        return Err(Error::Runtime {
                            message: "JumpIfFalse non-Bool".into(),
                        });
                    }
                }
            }
            Op::Pop => {
                let _ = pop(&mut stack)?;
            }
            Op::Print
            | Op::PageTitle
            | Op::Heading
            | Op::Text
            | Op::SetBg
            | Op::SetFg
            | Op::SetAccent
            | Op::Button
            | Op::OnClick => {
                let v = pop(&mut stack)?;
                let msg = match &v {
                    Value::Str(s) => s.clone(),
                    _ => {
                        return Err(Error::Runtime {
                            message: "ui builtin expects Str".into(),
                        });
                    }
                };
                let line = match op {
                    Op::PageTitle => format!("title: {msg}"),
                    Op::Heading => format!("# {msg}"),
                    Op::SetBg => format!("style bg: {msg}"),
                    Op::SetFg => format!("style fg: {msg}"),
                    Op::SetAccent => format!("style accent: {msg}"),
                    Op::Button => format!("button: {msg}"),
                    Op::OnClick => format!("on_click: {msg}"),
                    Op::Text | Op::Print => msg,
                    _ => msg,
                };
                writeln!(out, "{line}").map_err(|e| Error::Runtime {
                    message: format!("io error: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::Assert => {
                let v = pop(&mut stack)?;
                match v {
                    Value::Bool(true) => stack.push(Value::Unit),
                    Value::Bool(false) => {
                        return Err(Error::Runtime {
                            message: "assert failed".into(),
                        });
                    }
                    _ => {
                        return Err(Error::Runtime {
                            message: "assert expects Bool".into(),
                        });
                    }
                }
            }
            Op::MakeList(n) => {
                let n = n as usize;
                if stack.len() < n {
                    return Err(Error::Runtime {
                        message: "stack underflow MakeList".into(),
                    });
                }
                let elems: Vec<Value> = stack.split_off(stack.len() - n);
                stack.push(Value::List(elems));
            }
            Op::MakeRecord { name, fields } => {
                let name = const_str(&program.chunks[chunk_idx], name)?;
                let n = fields.len();
                if stack.len() < n {
                    return Err(Error::Runtime {
                        message: "stack underflow MakeRecord".into(),
                    });
                }
                let vals: Vec<Value> = stack.split_off(stack.len() - n);
                let mut map = HashMap::new();
                for (i, fname_idx) in fields.iter().enumerate() {
                    let fname = const_str(&program.chunks[chunk_idx], *fname_idx)?;
                    map.insert(fname, vals[i].clone());
                }
                stack.push(Value::Record { name, fields: map });
            }
            Op::RecordName => {
                match pop(&mut stack)? {
                    Value::Record { name, .. } => stack.push(Value::Str(name)),
                    other => {
                        return Err(Error::Runtime {
                            message: format!("RecordName on non-record: {other}"),
                        });
                    }
                }
            }
            Op::GetField(idx) => {
                let fname = const_str(&program.chunks[chunk_idx], idx)?;
                let obj = pop(&mut stack)?;
                match obj {
                    Value::Record { fields, .. } => {
                        let v = fields.get(&fname).cloned().ok_or_else(|| Error::Runtime {
                            message: format!("missing field `{fname}`"),
                        })?;
                        stack.push(v);
                    }
                    _ => {
                        return Err(Error::Runtime {
                            message: "GetField on non-record".into(),
                        });
                    }
                }
            }
            Op::Index => {
                let index = pop(&mut stack)?;
                let base = pop(&mut stack)?;
                let Value::Int(i) = index else {
                    return Err(Error::Runtime {
                        message: "index not Int".into(),
                    });
                };
                let Value::List(xs) = base else {
                    return Err(Error::Runtime {
                        message: "index on non-list".into(),
                    });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("index {i} out of bounds (len {})", xs.len()),
                    });
                }
                stack.push(xs[i as usize].clone());
            }
            Op::Len => {
                let v = pop(&mut stack)?;
                match v {
                    Value::List(xs) => stack.push(Value::Int(xs.len() as i64)),
                    Value::Map(m) => stack.push(Value::Int(m.len() as i64)),
                    _ => {
                        return Err(Error::Runtime {
                            message: "len expects List or Map".into(),
                        });
                    }
                }
            }
            Op::Get => {
                let idx = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(xs), Value::Int(i)) = (list, idx) else {
                    return Err(Error::Runtime {
                        message: "get expects (List, Int)".into(),
                    });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("get: index {i} out of bounds (len {})", xs.len()),
                    });
                }
                stack.push(xs[i as usize].clone());
            }
            Op::Push => {
                let elem = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let Value::List(mut xs) = list else {
                    return Err(Error::Runtime {
                        message: "push expects List".into(),
                    });
                };
                xs.push(elem);
                stack.push(Value::List(xs));
            }
            Op::StrInt => {
                let v = pop(&mut stack)?;
                match v {
                    Value::Int(n) => stack.push(Value::Str(n.to_string())),
                    _ => {
                        return Err(Error::Runtime {
                            message: "str_int expects Int".into(),
                        });
                    }
                }
            }
            Op::StrFloat => {
                let v = pop(&mut stack)?;
                match v {
                    Value::Float(n) => stack.push(Value::Str(n.to_string())),
                    Value::Int(n) => stack.push(Value::Str((n as f64).to_string())),
                    _ => {
                        return Err(Error::Runtime {
                            message: "str_float expects Float".into(),
                        });
                    }
                }
            }
            Op::Qalloc => stack.push(Value::Int(crate::quantum::qalloc()?)),
            Op::H => {
                let q = expect_int(pop(&mut stack)?, "h")?;
                crate::quantum::h(q)?;
                stack.push(Value::Unit);
            }
            Op::X => {
                let q = expect_int(pop(&mut stack)?, "x")?;
                crate::quantum::x(q)?;
                stack.push(Value::Unit);
            }
            Op::Measure => {
                let q = expect_int(pop(&mut stack)?, "measure")?;
                stack.push(Value::Int(crate::quantum::measure(q)?));
            }
            Op::ReadFile => {
                let path = expect_str(pop(&mut stack)?, "read_file")?;
                let data = std::fs::read_to_string(&path).map_err(|e| Error::Runtime {
                    message: format!("read_file: {e}"),
                })?;
                stack.push(Value::Str(data));
            }
            Op::WriteFile => {
                let content = expect_str(pop(&mut stack)?, "write_file")?;
                let path = expect_str(pop(&mut stack)?, "write_file")?;
                std::fs::write(&path, &content).map_err(|e| Error::Runtime {
                    message: format!("write_file: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::HttpGet => {
                let url = expect_str(pop(&mut stack)?, "http_get")?;
                stack.push(Value::Str(host::http_get(&url)?));
            }
            Op::StrLen => {
                let s = expect_str(pop(&mut stack)?, "str_len")?;
                stack.push(Value::Int(s.chars().count() as i64));
            }
            Op::StrConcat => {
                let b = expect_str(pop(&mut stack)?, "str_concat")?;
                let a = expect_str(pop(&mut stack)?, "str_concat")?;
                stack.push(Value::Str(format!("{a}{b}")));
            }
            Op::StrFormat => {
                let a = expect_str(pop(&mut stack)?, "str_format")?;
                let fmt = expect_str(pop(&mut stack)?, "str_format")?;
                stack.push(Value::Str(fmt.replace("{0}", &a)));
            }
            Op::StrSlice => {
                let end = expect_int(pop(&mut stack)?, "str_slice")?;
                let start = expect_int(pop(&mut stack)?, "str_slice")?;
                let s = expect_str(pop(&mut stack)?, "str_slice")?;
                let chars: Vec<char> = s.chars().collect();
                let n = chars.len() as i64;
                let start = start.clamp(0, n) as usize;
                let end = end.clamp(0, n) as usize;
                if start > end {
                    return Err(Error::Runtime {
                        message: "str_slice: start > end".into(),
                    });
                }
                stack.push(Value::Str(chars[start..end].iter().collect()));
            }
            Op::SleepMs => {
                let ms = expect_int(pop(&mut stack)?, "sleep_ms")?.clamp(0, 60_000) as u64;
                std::thread::sleep(std::time::Duration::from_millis(ms));
                stack.push(Value::Unit);
            }
            Op::MakeTask => {
                let v = pop(&mut stack)?;
                let id = crate::task::from_value(v);
                stack.push(Value::Task(id));
            }
            Op::SpawnSleep => {
                let ms = expect_int(pop(&mut stack)?, "spawn sleep_ms")?.clamp(0, 60_000) as u64;
                stack.push(Value::Task(crate::task::spawn_sleep_ms(ms)));
            }
            Op::SpawnFn(idx, argc) => {
                let idx = idx as usize;
                let argc = argc as usize;
                if idx >= program.chunks.len() {
                    return Err(Error::Runtime {
                        message: "bad SpawnFn index".into(),
                    });
                }
                if stack.len() < argc {
                    return Err(Error::Runtime {
                        message: "stack underflow SpawnFn".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let prog = program.clone();
                let id = crate::task::spawn_work(move || {
                    let mut buf = Vec::new();
                    match execute_fn(&prog, idx, args, &mut buf) {
                        Ok(v) => Ok((v, buf)),
                        Err(e) => Err(e.to_string()),
                    }
                });
                stack.push(Value::Task(id));
            }
            Op::AwaitTask => {
                match pop(&mut stack)? {
                    Value::Task(id) => {
                        let (v, buf) = crate::task::await_task(id)?;
                        if !buf.is_empty() {
                            out.write_all(&buf).map_err(|e| Error::Runtime {
                                message: format!("io error: {e}"),
                            })?;
                        }
                        stack.push(v);
                    }
                    other => {
                        return Err(Error::Runtime {
                            message: format!("await on non-Task: {other}"),
                        });
                    }
                }
            }
            Op::Call(idx, argc) => {
                let idx = idx as usize;
                if idx >= program.chunks.len() {
                    return Err(Error::Runtime {
                        message: "bad call index".into(),
                    });
                }
                let argc = argc as usize;
                if stack.len() < argc {
                    return Err(Error::Runtime {
                        message: "stack underflow Call".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                frames.push(Frame {
                    chunk: idx,
                    ip: 0,
                    locals: args,
                });
            }

            Op::HostCall(name_i, argc) => {
                let argc = argc as usize;
                let name = const_str(&program.chunks[frames.last().unwrap().chunk], name_i)?;
                if stack.len() < argc {
                    return Err(Error::Runtime { message: "stack underflow HostCall".into() });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let v = crate::host_kits::require_host_call(&name, &args, out)?;
                stack.push(v);
            }

            Op::CallValue(argc) => {
                let argc = argc as usize;
                if stack.len() < argc + 1 {
                    return Err(Error::Runtime {
                        message: "stack underflow CallValue".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let callee = pop(&mut stack)?;
                match callee {
                    Value::FnRef(name) => {
                        let idx = program
                            .chunks
                            .iter()
                            .position(|c| c.name == name)
                            .ok_or_else(|| Error::Runtime {
                                message: format!("unknown fn `{name}`"),
                            })?;
                        frames.push(Frame {
                            chunk: idx,
                            ip: 0,
                            locals: args,
                        });
                    }
                    Value::Closure { .. } => {
                        let fns: HashMap<&str, &FnItem> = program
                            .fn_asts
                            .iter()
                            .map(|(k, v)| (k.as_str(), v))
                            .collect();
                        let v = crate::eval::eval_callable(&callee, &args, &fns, out)?;
                        stack.push(v);
                    }
                    other => {
                        return Err(Error::Runtime {
                            message: format!("CallValue on non-function {other}"),
                        });
                    }
                }
            }
            Op::MakeClosure(idx) => {
                let tmpl = program.closures.get(idx as usize).ok_or_else(|| {
                    Error::Runtime {
                        message: "bad closure template".into(),
                    }
                })?;
                let n = tmpl.capture_names.len();
                if stack.len() < n {
                    return Err(Error::Runtime {
                        message: "stack underflow MakeClosure".into(),
                    });
                }
                let caps: Vec<Value> = stack.split_off(stack.len() - n);
                let mut env = HashMap::new();
                for (name, v) in tmpl.capture_names.iter().zip(caps.into_iter()) {
                    env.insert(name.clone(), v);
                }
                stack.push(Value::Closure {
                    params: tmpl.params.clone(),
                    body: Box::new(tmpl.body.clone()),
                    env,
                });
            }
            Op::TryUnwrap => {
                let v = pop(&mut stack)?;
                match &v {
                    Value::Record { name, fields } if name == "Ok" => {
                        stack.push(fields.get("0").cloned().unwrap_or(Value::Unit));
                    }
                    Value::Record { name, .. } if name == "Err" => {
                        frames.pop();
                        if frames.is_empty() {
                            return Ok(v);
                        }
                        stack.push(v);
                    }
                    other => {
                        return Err(Error::Runtime {
                            message: format!("TryUnwrap on non-Result: {other}"),
                        });
                    }
                }
            }
            Op::Range => {
                let end = pop(&mut stack)?;
                let start = pop(&mut stack)?;
                let (Value::Int(a), Value::Int(b)) = (start, end) else {
                    return Err(Error::Runtime {
                        message: "range expects Int, Int".into(),
                    });
                };
                let mut xs = Vec::new();
                let mut i = a;
                while i < b {
                    xs.push(Value::Int(i));
                    i += 1;
                }
                stack.push(Value::List(xs));
            }
            Op::MapNew => stack.push(Value::Map(HashMap::new())),
            Op::MapSet => {
                let v = pop(&mut stack)?;
                let k = pop(&mut stack)?;
                let m = pop(&mut stack)?;
                let (Value::Map(mut map), Value::Str(key)) = (m, k) else {
                    return Err(Error::Runtime {
                        message: "map_set expects (Map, Str, V)".into(),
                    });
                };
                map.insert(key, v);
                stack.push(Value::Map(map));
            }
            Op::MapGet => {
                let k = pop(&mut stack)?;
                let m = pop(&mut stack)?;
                let (Value::Map(map), Value::Str(key)) = (m, k) else {
                    return Err(Error::Runtime {
                        message: "map_get expects (Map, Str)".into(),
                    });
                };
                stack.push(match map.get(&key) {
                    Some(v) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), v.clone());
                        Value::Record {
                            name: "Some".into(),
                            fields,
                        }
                    }
                    None => Value::Record {
                        name: "None".into(),
                        fields: HashMap::new(),
                    },
                });
            }
            Op::MapHas => {
                let k = pop(&mut stack)?;
                let m = pop(&mut stack)?;
                let (Value::Map(map), Value::Str(key)) = (m, k) else {
                    return Err(Error::Runtime {
                        message: "map_has expects (Map, Str)".into(),
                    });
                };
                stack.push(Value::Bool(map.contains_key(&key)));
            }
            Op::MapKeys => {
                let m = pop(&mut stack)?;
                let Value::Map(map) = m else {
                    return Err(Error::Runtime {
                        message: "map_keys expects Map".into(),
                    });
                };
                let mut keys: Vec<_> = map.keys().cloned().collect();
                keys.sort();
                stack.push(Value::List(keys.into_iter().map(Value::Str).collect()));
            }
            Op::Abs => {
                let Value::Int(n) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "abs expects Int".into(),
                    });
                };
                stack.push(Value::Int(n.saturating_abs()));
            }
            Op::Min => {
                let Value::Int(b) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "min expects Int".into(),
                    });
                };
                let Value::Int(a) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "min expects Int".into(),
                    });
                };
                stack.push(Value::Int(a.min(b)));
            }
            Op::Max => {
                let Value::Int(b) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "max expects Int".into(),
                    });
                };
                let Value::Int(a) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "max expects Int".into(),
                    });
                };
                stack.push(Value::Int(a.max(b)));
            }
            Op::Clamp => {
                let Value::Int(hi) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "clamp expects Int".into(),
                    });
                };
                let Value::Int(lo) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "clamp expects Int".into(),
                    });
                };
                let Value::Int(x) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "clamp expects Int".into(),
                    });
                };
                stack.push(Value::Int(x.clamp(lo, hi)));
            }
            Op::ListSum => {
                let Value::List(xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "list_sum expects List".into(),
                    });
                };
                let mut s = 0i64;
                for x in xs {
                    let Value::Int(n) = x else {
                        return Err(Error::Runtime {
                            message: "list_sum expects List[Int]".into(),
                        });
                    };
                    s = s.wrapping_add(n);
                }
                stack.push(Value::Int(s));
            }
            Op::ListRev => {
                let Value::List(mut xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "list_rev expects List".into(),
                    });
                };
                xs.reverse();
                stack.push(Value::List(xs));
            }
            Op::ListMap => {
                let f = pop(&mut stack)?;
                let Value::List(xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "list_map expects List".into(),
                    });
                };
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                let mut mapped = Vec::with_capacity(xs.len());
                for x in xs {
                    mapped.push(crate::eval::eval_callable(&f, &[x], &fns, out)?);
                }
                stack.push(Value::List(mapped));
            }
            Op::ListFilter => {
                let f = pop(&mut stack)?;
                let Value::List(xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "list_filter expects List".into(),
                    });
                };
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                let mut kept = Vec::new();
                for x in xs {
                    match crate::eval::eval_callable(&f, &[x.clone()], &fns, out)? {
                        Value::Bool(true) => kept.push(x),
                        Value::Bool(false) => {}
                        other => {
                            return Err(Error::Runtime {
                                message: format!("list_filter got {other}"),
                            });
                        }
                    }
                }
                stack.push(Value::List(kept));
            }
            Op::JsonParse => {
                let Value::Str(s) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "json_parse expects Str".into(),
                    });
                };
                let v: serde_json::Value = serde_json::from_str(&s).map_err(|e| Error::Runtime {
                    message: format!("json_parse: {e}"),
                })?;
                stack.push(crate::eval::json_to_value_pub(&v));
            }
            Op::JsonStringify => {
                let v = pop(&mut stack)?;
                let j = crate::eval::value_to_json_pub(&v)?;
                let s = serde_json::to_string(&j).map_err(|e| Error::Runtime {
                    message: format!("json_stringify: {e}"),
                })?;
                stack.push(Value::Str(s));
            }
            Op::Join => match pop(&mut stack)? {
                Value::Task(id) => {
                    let (v, buf) = crate::task::await_task(id)?;
                    if !buf.is_empty() {
                        out.write_all(&buf).map_err(|e| Error::Runtime {
                            message: format!("io error: {e}"),
                        })?;
                    }
                    stack.push(v);
                }
                other => {
                    return Err(Error::Runtime {
                        message: format!("join on non-Task: {other}"),
                    });
                }
            },
            Op::JoinAll => {
                let Value::List(xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "join_all expects List[Task]".into(),
                    });
                };
                let mut ids = Vec::with_capacity(xs.len());
                for x in xs {
                    let Value::Task(id) = x else {
                        return Err(Error::Runtime {
                            message: "join_all expects List[Task]".into(),
                        });
                    };
                    ids.push(id);
                }
                let (vals, buf) = crate::task::join_all(&ids)?;
                if !buf.is_empty() {
                    out.write_all(&buf).map_err(|e| Error::Runtime {
                        message: format!("io error: {e}"),
                    })?;
                }
                stack.push(Value::List(vals));
            }
            Op::TimeoutMs => {
                let ms = expect_int(pop(&mut stack)?, "timeout_ms")?.clamp(0, 60_000) as u64;
                let Value::Task(id) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "timeout_ms expects Task".into(),
                    });
                };
                match crate::task::await_timeout(id, ms)? {
                    Ok((v, buf)) => {
                        if !buf.is_empty() {
                            out.write_all(&buf).map_err(|e| Error::Runtime {
                                message: format!("io error: {e}"),
                            })?;
                        }
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), v);
                        stack.push(Value::Record {
                            name: "Ok".into(),
                            fields,
                        });
                    }
                    Err(()) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), Value::Str("timeout".into()));
                        stack.push(Value::Record {
                            name: "Err".into(),
                            fields,
                        });
                    }
                }
            }
            Op::ChanNew => stack.push(Value::Chan(crate::channel::chan_new())),
            Op::ChanSend => {
                let v = pop(&mut stack)?;
                let Value::Chan(id) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "chan_send expects Chan".into(),
                    });
                };
                crate::channel::chan_send(id, v)?;
                stack.push(Value::Unit);
            }
            Op::ChanRecv => {
                let Value::Chan(id) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "chan_recv expects Chan".into(),
                    });
                };
                stack.push(crate::channel::chan_recv(id)?);
            }
            Op::ChanTryRecv => {
                let Value::Chan(id) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "chan_try_recv expects Chan".into(),
                    });
                };
                stack.push(match crate::channel::chan_try_recv(id)? {
                    Some(v) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), v);
                        Value::Record {
                            name: "Some".into(),
                            fields,
                        }
                    }
                    None => Value::Record {
                        name: "None".into(),
                        fields: HashMap::new(),
                    },
                });
            }
            Op::SelectMs => {
                let Value::Chan(id) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "select_ms expects Chan".into(),
                    });
                };
                let ms = expect_int(pop(&mut stack)?, "select_ms")?.clamp(0, 60_000) as u64;
                stack.push(match crate::channel::select_ms(id, ms)? {
                    Some(v) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), v);
                        Value::Record {
                            name: "Some".into(),
                            fields,
                        }
                    }
                    None => Value::Record {
                        name: "None".into(),
                        fields: HashMap::new(),
                    },
                });
            }
            Op::Select2Ms => {
                let Value::Chan(b) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "select2_ms expects Chan".into(),
                    });
                };
                let Value::Chan(a) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "select2_ms expects Chan".into(),
                    });
                };
                let ms = expect_int(pop(&mut stack)?, "select2_ms")?.clamp(0, 60_000) as u64;
                stack.push(match crate::channel::select2_ms(a, b, ms)? {
                    Some((idx, v)) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), Value::List(vec![Value::Int(idx as i64), v]));
                        Value::Record {
                            name: "Some".into(),
                            fields,
                        }
                    }
                    None => Value::Record {
                        name: "None".into(),
                        fields: HashMap::new(),
                    },
                });
            }
            Op::MethodCall(method_i, argc) => {
                let argc = argc as usize;
                if stack.len() < argc + 1 {
                    return Err(Error::Runtime {
                        message: "stack underflow MethodCall".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let obj = pop(&mut stack)?;
                let method = const_str(&program.chunks[chunk_idx], method_i)?;
                let ty_name = match &obj {
                    Value::Record { name, .. } => {
                        if let Some(en) = crate::check::enum_of_variant(name) {
                            en
                        } else {
                            name.clone()
                        }
                    }
                    other => {
                        return Err(Error::Runtime {
                            message: format!("method call on non-record {other}"),
                        });
                    }
                };
                let callee = format!("{ty_name}.{method}");
                let idx = program
                    .chunks
                    .iter()
                    .position(|c| c.name == callee)
                    .ok_or_else(|| Error::Runtime {
                        message: format!("unknown method `{callee}`"),
                    })?;
                let mut locals = Vec::with_capacity(args.len() + 1);
                locals.push(obj);
                locals.extend(args);
                frames.push(Frame {
                    chunk: idx,
                    ip: 0,
                    locals,
                });
            }
            Op::TuiOpen => {
                let rows = expect_int(pop(&mut stack)?, "tui_open")?;
                let cols = expect_int(pop(&mut stack)?, "tui_open")?;
                crate::screen::open(cols, rows)?;
                stack.push(Value::Unit);
            }
            Op::TuiClose => {
                crate::screen::close();
                stack.push(Value::Unit);
            }
            Op::TuiClear => {
                crate::screen::clear()?;
                stack.push(Value::Unit);
            }
            Op::TuiPut => {
                let s = expect_str(pop(&mut stack)?, "tui_put")?;
                let y = expect_int(pop(&mut stack)?, "tui_put")?;
                let x = expect_int(pop(&mut stack)?, "tui_put")?;
                crate::screen::put(x, y, &s)?;
                stack.push(Value::Unit);
            }
            Op::TuiCols => stack.push(Value::Int(crate::screen::cols()?)),
            Op::TuiRows => stack.push(Value::Int(crate::screen::rows()?)),
            Op::TuiPresent => {
                crate::screen::present(out)?;
                stack.push(Value::Unit);
            }
            Op::TuiPollKey => {
                stack.push(match crate::screen::poll_key()? {
                    Some(s) => {
                        let mut fields = HashMap::new();
                        fields.insert("0".into(), Value::Str(s));
                        Value::Record {
                            name: "Some".into(),
                            fields,
                        }
                    }
                    None => Value::Record {
                        name: "None".into(),
                        fields: HashMap::new(),
                    },
                });
            }
            Op::TuiPushKey => {
                let s = expect_str(pop(&mut stack)?, "tui_push_key")?;
                crate::screen::push_key(s)?;
                stack.push(Value::Unit);
            }
            Op::TuiLive => {
                stack.push(Value::Int(if crate::screen::is_live() { 1 } else { 0 }));
            }
            Op::TuiTheme => {
                let name = expect_str(pop(&mut stack)?, "tui_theme")?;
                crate::tui::theme(&name);
                stack.push(Value::Unit);
            }
            Op::TuiLayout => {
                let name = expect_str(pop(&mut stack)?, "tui_layout")?;
                crate::tui::layout(&name);
                stack.push(Value::Unit);
            }
            Op::TuiMasthead => {
                let s = expect_str(pop(&mut stack)?, "tui_masthead")?;
                crate::tui::masthead(&s);
                stack.push(Value::Unit);
            }
            Op::TuiStatus => {
                let s = expect_str(pop(&mut stack)?, "tui_status")?;
                crate::tui::status(&s);
                stack.push(Value::Unit);
            }
            Op::TuiTitle => {
                let s = expect_str(pop(&mut stack)?, "tui_title")?;
                crate::tui::title(&s);
                stack.push(Value::Unit);
            }
            Op::TuiTabs => {
                let active = expect_int(pop(&mut stack)?, "tui_tabs")?;
                let labels = expect_str(pop(&mut stack)?, "tui_tabs")?;
                crate::tui::tabs(&labels, active);
                stack.push(Value::Unit);
            }
            Op::TuiPane => {
                let focused = expect_int(pop(&mut stack)?, "tui_pane")?;
                let title = expect_str(pop(&mut stack)?, "tui_pane")?;
                crate::tui::pane(&title, focused);
                stack.push(Value::Unit);
            }
            Op::TuiFocus => {
                let p = expect_int(pop(&mut stack)?, "tui_focus")?;
                crate::tui::focus(p);
                stack.push(Value::Unit);
            }
            Op::TuiHeaderRight => {
                let s = expect_str(pop(&mut stack)?, "tui_header_right")?;
                crate::tui::header_right(&s);
                stack.push(Value::Unit);
            }
            Op::TuiSpinner => stack.push(Value::Str(crate::tui::spinner())),
            Op::TuiSection => {
                let s = expect_str(pop(&mut stack)?, "tui_section")?;
                crate::tui::section(&s);
                stack.push(Value::Unit);
            }
            Op::TuiListRow => {
                let text = expect_str(pop(&mut stack)?, "tui_list_row")?;
                let sel = expect_int(pop(&mut stack)?, "tui_list_row")?;
                crate::tui::list_row(sel, &text);
                stack.push(Value::Unit);
            }
            Op::TuiLine => {
                let s = expect_str(pop(&mut stack)?, "tui_line")?;
                crate::tui::line(&s);
                stack.push(Value::Unit);
            }
            Op::TuiAside => {
                let s = expect_str(pop(&mut stack)?, "tui_aside")?;
                crate::tui::aside(&s);
                stack.push(Value::Unit);
            }
            Op::TuiFooterBrand => {
                let s = expect_str(pop(&mut stack)?, "tui_footer_brand")?;
                crate::tui::footer_brand(&s);
                stack.push(Value::Unit);
            }
            Op::TuiFooter => {
                let s = expect_str(pop(&mut stack)?, "tui_footer")?;
                crate::tui::footer(&s);
                stack.push(Value::Unit);
            }
            Op::TuiModal => {
                let body = expect_str(pop(&mut stack)?, "tui_modal")?;
                let title = expect_str(pop(&mut stack)?, "tui_modal")?;
                crate::tui::modal(&title, &body);
                stack.push(Value::Unit);
            }
            Op::TuiModalClear => {
                crate::tui::modal_clear();
                stack.push(Value::Unit);
            }
            Op::TuiModalOpen => stack.push(Value::Int(if crate::tui::modal_open() { 1 } else { 0 })),
            Op::TuiModalResults => {
                let title = expect_str(pop(&mut stack)?, "tui_modal_results")?;
                crate::tui::modal_results(&title);
                stack.push(Value::Unit);
            }
            Op::TuiResultsGrid => {
                crate::tui::results_grid();
                stack.push(Value::Unit);
            }
            Op::NowMs => stack.push(Value::Int(crate::screen::now_ms())),
            Op::RandomSeed => {
                let n = expect_int(pop(&mut stack)?, "random_seed")?;
                crate::screen::random_seed(n)?;
                stack.push(Value::Unit);
            }
            Op::RandomInt => {
                let hi = expect_int(pop(&mut stack)?, "random_int")?;
                let lo = expect_int(pop(&mut stack)?, "random_int")?;
                stack.push(Value::Int(crate::screen::random_int(lo, hi)?));
            }
            Op::ReaAvailable => stack.push(Value::Bool(crate::rea::available())),
            Op::ReaAnalyze => {
                let path = expect_str(pop(&mut stack)?, "rea_analyze")?;
                stack.push(Value::Str(crate::rea::analyze(&path)?));
            }
            Op::Return => {
                let ret = pop(&mut stack).unwrap_or(Value::Unit);
                frames.pop();
                if frames.is_empty() {
                    return Ok(ret);
                }
                stack.push(ret);
            }
        }
    }
}

fn execute_fn(
    program: &Program,
    fn_idx: usize,
    args: Vec<Value>,
    out: &mut dyn Write,
) -> Result<Value> {
    run_chunk_with_locals(program, fn_idx, args, out)
}

fn run_chunk_with_locals(
    program: &Program,
    chunk_idx: usize,
    locals: Vec<Value>,
    out: &mut dyn Write,
) -> Result<Value> {
    let mut stack: Vec<Value> = Vec::new();
    let mut frames = vec![Frame {
        chunk: chunk_idx,
        ip: 0,
        locals,
    }];
    loop {
        let op = {
            let frame = frames.last_mut().ok_or_else(|| Error::Runtime {
                message: "empty frame stack".into(),
            })?;
            let chunk = program.chunks.get(frame.chunk).ok_or_else(|| Error::Runtime {
                message: "bad chunk".into(),
            })?;
            if frame.ip >= chunk.code.len() {
                return Err(Error::Runtime {
                    message: format!("ip out of range in `{}`", chunk.name),
                });
            }
            let op = chunk.code[frame.ip].clone();
            frame.ip += 1;
            op
        };
        match op {
            Op::Constant(i) => {
                let chunk = &program.chunks[frames.last().unwrap().chunk];
                match &chunk.constants[i as usize] {
                    Constant::Str(s) => stack.push(Value::Str(s.clone())),
                    Constant::Int(n) => stack.push(Value::Int(*n)),
                    Constant::Float(bits) => stack.push(Value::Float(f64::from_bits(*bits))),
                    Constant::Bool(b) => stack.push(Value::Bool(*b)),
                    Constant::FnRef(n) => stack.push(Value::FnRef(n.clone())),
                }
            }
            Op::ConstUnit => stack.push(Value::Unit),
            Op::GetLocal(i) => {
                let v = frames.last().unwrap().locals.get(i as usize).cloned().ok_or_else(|| Error::Runtime {
                    message: "bad local".into(),
                })?;
                stack.push(v);
            }
            Op::SetLocal(i) => {
                let v = pop(&mut stack)?;
                let locals = &mut frames.last_mut().unwrap().locals;
                if locals.len() <= i as usize {
                    locals.resize(i as usize + 1, Value::Unit);
                }
                locals[i as usize] = v;
                stack.push(Value::Unit);
            }
            Op::Add | Op::Sub | Op::Mul | Op::Div => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(arith(&op, l, r)?);
            }
            Op::Eq => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(Value::Bool(l == r));
            }
            Op::Ne => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(Value::Bool(l != r));
            }
            Op::Lt | Op::Le | Op::Gt | Op::Ge => {
                let r = pop(&mut stack)?;
                let l = pop(&mut stack)?;
                stack.push(cmp(&op, l, r)?);
            }
            Op::Jump(t) => frames.last_mut().unwrap().ip = t as usize,
            Op::JumpIfFalse(t) => {
                match pop(&mut stack)? {
                    Value::Bool(false) => frames.last_mut().unwrap().ip = t as usize,
                    Value::Bool(true) => {}
                    _ => return Err(Error::Runtime { message: "JumpIfFalse not Bool".into() }),
                }
            }
            Op::Pop => { pop(&mut stack)?; }
            Op::Print | Op::PageTitle | Op::Heading | Op::Text | Op::SetBg | Op::SetFg
            | Op::SetAccent | Op::Button | Op::OnClick => {
                let prefix = match op {
                    Op::PageTitle => "title: ",
                    Op::Heading => "# ",
                    Op::SetBg => "style bg: ",
                    Op::SetFg => "style fg: ",
                    Op::SetAccent => "style accent: ",
                    Op::Button => "button: ",
                    Op::OnClick => "on_click: ",
                    _ => "",
                };
                let s = expect_str(pop(&mut stack)?, "print")?;
                writeln!(out, "{prefix}{s}").map_err(|e| Error::Runtime {
                    message: format!("io: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::Assert => {
                match pop(&mut stack)? {
                    Value::Bool(true) => stack.push(Value::Unit),
                    Value::Bool(false) => {
                        return Err(Error::Runtime { message: "assert failed".into() })
                    }
                    _ => return Err(Error::Runtime { message: "assert expects Bool".into() }),
                }
            }
            Op::MakeList(n) => {
                let n = n as usize;
                let mut elems = Vec::with_capacity(n);
                for _ in 0..n {
                    elems.push(pop(&mut stack)?);
                }
                elems.reverse();
                stack.push(Value::List(elems));
            }
            Op::MakeRecord { name, fields } => {
                let chunk_idx = frames.last().unwrap().chunk;
                let name = const_str(&program.chunks[chunk_idx], name)?;
                let n = fields.len();
                let vals: Vec<Value> = stack.split_off(stack.len() - n);
                let mut map = HashMap::new();
                for (i, fname_idx) in fields.iter().enumerate() {
                    let fname = const_str(&program.chunks[chunk_idx], *fname_idx)?;
                    map.insert(fname, vals[i].clone());
                }
                stack.push(Value::Record { name, fields: map });
            }
            Op::RecordName => {
                match pop(&mut stack)? {
                    Value::Record { name, .. } => stack.push(Value::Str(name)),
                    other => {
                        return Err(Error::Runtime {
                            message: format!("RecordName on non-record: {other}"),
                        });
                    }
                }
            }
            Op::GetField(i) => {
                let chunk = &program.chunks[frames.last().unwrap().chunk];
                let field = const_str(chunk, i)?;
                match pop(&mut stack)? {
                    Value::Record { fields, .. } => {
                        stack.push(fields.get(&field).cloned().ok_or_else(|| Error::Runtime {
                            message: format!("missing field `{field}`"),
                        })?);
                    }
                    _ => return Err(Error::Runtime { message: "GetField on non-record".into() }),
                }
            }
            Op::Index => {
                let index = pop(&mut stack)?;
                let base = pop(&mut stack)?;
                let Value::Int(i) = index else {
                    return Err(Error::Runtime { message: "index not Int".into() });
                };
                let Value::List(xs) = base else {
                    return Err(Error::Runtime { message: "index on non-list".into() });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("index {i} out of bounds (len {})", xs.len()),
                    });
                }
                stack.push(xs[i as usize].clone());
            }
            Op::Len => {
                match pop(&mut stack)? {
                    Value::List(xs) => stack.push(Value::Int(xs.len() as i64)),
                    Value::Map(m) => stack.push(Value::Int(m.len() as i64)),
                    _ => return Err(Error::Runtime { message: "len expects List or Map".into() }),
                }
            }
            Op::Get => {
                let idx = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(xs), Value::Int(i)) = (list, idx) else {
                    return Err(Error::Runtime { message: "get expects List, Int".into() });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("get: index {i} out of bounds (len {})", xs.len()),
                    });
                }
                stack.push(xs[i as usize].clone());
            }
            Op::Push => {
                let v = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let Value::List(mut xs) = list else {
                    return Err(Error::Runtime { message: "push expects List".into() });
                };
                xs.push(v);
                stack.push(Value::List(xs));
            }
            Op::StrInt => {
                match pop(&mut stack)? {
                    Value::Int(n) => stack.push(Value::Str(n.to_string())),
                    _ => return Err(Error::Runtime { message: "str_int expects Int".into() }),
                }
            }
            Op::StrFloat => {
                match pop(&mut stack)? {
                    Value::Float(n) => stack.push(Value::Str(n.to_string())),
                    Value::Int(n) => stack.push(Value::Str((n as f64).to_string())),
                    _ => {
                        return Err(Error::Runtime {
                            message: "str_float expects Float".into(),
                        });
                    }
                }
            }
            Op::Qalloc => stack.push(Value::Int(crate::quantum::qalloc()?)),
            Op::H => {
                let q = expect_int(pop(&mut stack)?, "h")?;
                crate::quantum::h(q)?;
                stack.push(Value::Unit);
            }
            Op::X => {
                let q = expect_int(pop(&mut stack)?, "x")?;
                crate::quantum::x(q)?;
                stack.push(Value::Unit);
            }
            Op::Measure => {
                let q = expect_int(pop(&mut stack)?, "measure")?;
                stack.push(Value::Int(crate::quantum::measure(q)?));
            }
            Op::ReadFile => {
                let path = expect_str(pop(&mut stack)?, "read_file")?;
                let data = std::fs::read_to_string(path).map_err(|e| Error::Runtime {
                    message: format!("read_file: {e}"),
                })?;
                stack.push(Value::Str(data));
            }
            Op::WriteFile => {
                let content = expect_str(pop(&mut stack)?, "write_file")?;
                let path = expect_str(pop(&mut stack)?, "write_file")?;
                std::fs::write(path, content).map_err(|e| Error::Runtime {
                    message: format!("write_file: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::HttpGet => {
                let url = expect_str(pop(&mut stack)?, "http_get")?;
                stack.push(Value::Str(host::http_get(&url)?));
            }
            Op::StrLen => {
                let s = expect_str(pop(&mut stack)?, "str_len")?;
                stack.push(Value::Int(s.chars().count() as i64));
            }
            Op::StrConcat => {
                let b = expect_str(pop(&mut stack)?, "str_concat")?;
                let a = expect_str(pop(&mut stack)?, "str_concat")?;
                stack.push(Value::Str(format!("{a}{b}")));
            }
            Op::StrFormat => {
                let a = expect_str(pop(&mut stack)?, "str_format")?;
                let fmt = expect_str(pop(&mut stack)?, "str_format")?;
                stack.push(Value::Str(fmt.replace("{0}", &a)));
            }
            Op::StrSlice => {
                let end = expect_int(pop(&mut stack)?, "str_slice")?;
                let start = expect_int(pop(&mut stack)?, "str_slice")?;
                let s = expect_str(pop(&mut stack)?, "str_slice")?;
                let chars: Vec<char> = s.chars().collect();
                let n = chars.len() as i64;
                let start = start.clamp(0, n) as usize;
                let end = end.clamp(0, n) as usize;
                if start > end {
                    return Err(Error::Runtime { message: "str_slice: start > end".into() });
                }
                stack.push(Value::Str(chars[start..end].iter().collect()));
            }
            Op::SleepMs => {
                let ms = expect_int(pop(&mut stack)?, "sleep_ms")?.clamp(0, 60_000) as u64;
                std::thread::sleep(std::time::Duration::from_millis(ms));
                stack.push(Value::Unit);
            }
            Op::MakeTask => {
                let v = pop(&mut stack)?;
                stack.push(Value::Task(crate::task::from_value(v)));
            }
            Op::SpawnSleep => {
                let ms = expect_int(pop(&mut stack)?, "spawn sleep")?.clamp(0, 60_000) as u64;
                stack.push(Value::Task(crate::task::spawn_sleep_ms(ms)));
            }
            Op::SpawnFn(idx, argc) => {
                // Nested spawn: same as top-level — clone program, spawn_work, return Task.
                let idx = idx as usize;
                let argc = argc as usize;
                if idx >= program.chunks.len() {
                    return Err(Error::Runtime {
                        message: "bad SpawnFn index".into(),
                    });
                }
                if stack.len() < argc {
                    return Err(Error::Runtime {
                        message: "stack underflow SpawnFn".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let prog = program.clone();
                let id = crate::task::spawn_work(move || {
                    let mut buf = Vec::new();
                    match execute_fn(&prog, idx, args, &mut buf) {
                        Ok(v) => Ok((v, buf)),
                        Err(e) => Err(e.to_string()),
                    }
                });
                stack.push(Value::Task(id));
            }
            Op::AwaitTask => {
                match pop(&mut stack)? {
                    Value::Task(id) => {
                        let (v, buf) = crate::task::await_task(id)?;
                        out.write_all(&buf).ok();
                        stack.push(v);
                    }
                    other => {
                        return Err(Error::Runtime {
                            message: format!("await on non-Task: {other}"),
                        });
                    }
                }
            }
            Op::Call(idx, argc) => {
                let idx = idx as usize;
                let argc = argc as usize;
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                frames.push(Frame {
                    chunk: idx,
                    ip: 0,
                    locals: args,
                });
            }

            Op::HostCall(name_i, argc) => {
                let argc = argc as usize;
                let name = const_str(&program.chunks[frames.last().unwrap().chunk], name_i)?;
                if stack.len() < argc {
                    return Err(Error::Runtime { message: "stack underflow HostCall".into() });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                let v = crate::host_kits::require_host_call(&name, &args, out)?;
                stack.push(v);
            }

            Op::CallValue(_)
            | Op::MakeClosure(_)
            | Op::TryUnwrap
            | Op::Range
            | Op::MapNew
            | Op::MapSet
            | Op::MapGet
            | Op::MapHas
            | Op::MapKeys
            | Op::Abs
            | Op::Min
            | Op::Max
            | Op::Clamp
            | Op::ListSum
            | Op::ListRev
            | Op::ListMap
            | Op::ListFilter
            | Op::JsonParse
            | Op::JsonStringify
            | Op::Join
            | Op::JoinAll
            | Op::TimeoutMs
            | Op::ChanNew
            | Op::ChanSend
            | Op::ChanRecv
            | Op::ChanTryRecv
            | Op::SelectMs
            | Op::Select2Ms
            | Op::MethodCall(_, _)
            | Op::TuiOpen
            | Op::TuiClose
            | Op::TuiClear
            | Op::TuiPut
            | Op::TuiCols
            | Op::TuiRows
            | Op::TuiPresent
            | Op::TuiPollKey
            | Op::TuiPushKey
            | Op::TuiLive
            | Op::TuiTheme
            | Op::TuiLayout
            | Op::TuiMasthead
            | Op::TuiStatus
            | Op::TuiTitle
            | Op::TuiTabs
            | Op::TuiPane
            | Op::TuiFocus
            | Op::TuiHeaderRight
            | Op::TuiSpinner
            | Op::TuiSection
            | Op::TuiListRow
            | Op::TuiLine
            | Op::TuiAside
            | Op::TuiFooterBrand
            | Op::TuiFooter
            | Op::TuiModal
            | Op::TuiModalClear
            | Op::TuiModalOpen
            | Op::TuiModalResults
            | Op::TuiResultsGrid
            | Op::NowMs
            | Op::RandomSeed
            | Op::RandomInt
            | Op::ReaAvailable
            | Op::ReaAnalyze => {
                return Err(Error::Runtime {
                    message: "op not supported inside spawn helper".into(),
                });
            }
            Op::Return => {
                let ret = pop(&mut stack).unwrap_or(Value::Unit);
                frames.pop();
                if frames.is_empty() {
                    return Ok(ret);
                }
                stack.push(ret);
            }
        }
    }
}

fn const_str(chunk: &Chunk, idx: u16) -> Result<String> {
    match chunk.constants.get(idx as usize) {
        Some(Constant::Str(s)) => Ok(s.clone()),
        _ => Err(Error::Runtime {
            message: "expected string constant".into(),
        }),
    }
}

fn expect_int(v: Value, ctx: &str) -> Result<i64> {
    match v {
        Value::Int(n) => Ok(n),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Int/Qubit"),
        }),
    }
}

fn expect_str(v: Value, ctx: &str) -> Result<String> {
    match v {
        Value::Str(s) => Ok(s),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Str"),
        }),
    }
}

fn pop(stack: &mut Vec<Value>) -> Result<Value> {
    stack.pop().ok_or_else(|| Error::Runtime {
        message: "stack underflow".into(),
    })
}

fn arith(op: &Op, left: Value, right: Value) -> Result<Value> {
    match (&left, &right) {
        (Value::Int(a), Value::Int(b)) => Ok(Value::Int(match op {
            Op::Add => a + b,
            Op::Sub => a - b,
            Op::Mul => a * b,
            Op::Div => {
                if *b == 0 {
                    return Err(Error::Runtime {
                        message: "division by zero".into(),
                    });
                }
                if *a == i64::MIN && *b == -1 {
                    return Err(Error::Runtime {
                        message: "integer overflow in division".into(),
                    });
                }
                a / b
            }
            _ => unreachable!(),
        })),
        (Value::Float(_), Value::Float(_))
        | (Value::Float(_), Value::Int(_))
        | (Value::Int(_), Value::Float(_)) => {
            let (a, b) = match (&left, &right) {
                (Value::Float(a), Value::Float(b)) => (*a, *b),
                (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
                (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
                _ => unreachable!(),
            };
            Ok(Value::Float(match op {
                Op::Add => a + b,
                Op::Sub => a - b,
                Op::Mul => a * b,
                Op::Div => {
                    if b == 0.0 {
                        return Err(Error::Runtime {
                            message: "division by zero".into(),
                        });
                    }
                    a / b
                }
                _ => unreachable!(),
            }))
        }
        _ => Err(Error::Runtime {
            message: "arithmetic on non-numeric".into(),
        }),
    }
}

fn cmp(op: &Op, left: Value, right: Value) -> Result<Value> {
    let (a, b) = match (&left, &right) {
        (Value::Int(a), Value::Int(b)) => (*a as f64, *b as f64),
        (Value::Float(a), Value::Float(b)) => (*a, *b),
        (Value::Float(a), Value::Int(b)) => (*a, *b as f64),
        (Value::Int(a), Value::Float(b)) => (*a as f64, *b),
        _ => {
            return Err(Error::Runtime {
                message: "compare on non-numeric".into(),
            });
        }
    };
    Ok(Value::Bool(match op {
        Op::Lt => a < b,
        Op::Le => a <= b,
        Op::Gt => a > b,
        Op::Ge => a >= b,
        _ => unreachable!(),
    }))
}

pub fn run_vm_source(source: &str, out: &mut dyn Write) -> Result<Value> {
    let program = crate::compile::compile_source(source)?;
    execute(&program, out)
}

/// Compile + run a path (resolves `import` via `load_path`).
pub fn run_vm_path(path: &std::path::Path, out: &mut dyn Write) -> Result<Value> {
    let module = crate::load::load_path(path)?;
    let program = crate::compile::compile(&module)?;
    execute(&program, out)
}

pub fn run_vm_to_string(source: &str) -> Result<(Value, String)> {
    let mut buf = Vec::new();
    let v = run_vm_source(source, &mut buf)?;
    let s = String::from_utf8(buf).map_err(|e| Error::Runtime {
        message: format!("utf8: {e}"),
    })?;
    Ok((v, s))
}
