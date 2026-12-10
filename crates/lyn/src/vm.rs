//! Stack bytecode VM — full surface parity with tree-walk (`--run`).

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{EpistemicTag, Expr, FnItem};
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
    /// Integer/float remainder `a % b` (#25).
    Rem,
    /// Decrement the current frame's `@fuel` budget by one statement (#39).
    FuelBurn,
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
    /// #28 — persistent list mutators (copy-on-write).
    ListSet,
    ListPop,
    ListSlice,
    Tensor,
    TensorShape,
    TensorRank,
    TensorNumel,
    TensorGet,
    TensorReshape,
    TensorAdd,
    /// F-ML-03 — pop v, x, f → List[Float] `[y, dy]`
    Jvp,
    /// F-ML-03 — pop x, f → Float dy
    Grad,
    /// F-HF-01 epistemic wrap: 0=Verified 1=Inferred 2=Tainted
    EpiWrap(u8),
    EpiUnwrap,
    VerifyGate,
    /// F-AG-07 Intent wire
    Intent,
    IntentOk,
    IntentWire,
    IntentParse,
    MemPut,
    MemPutAcl,
    MemGet,
    MemHash,
    MemAcl,
    MemHas,
    MemRef,
    /// Push MemRef from constant hash string index.
    MemLit(u16),
    ForkWorld,
    CommitWorld,
    AbortWorld,
    WorldDepth,
    IntentOffer,
    IntentClearOffers,
    IntentOffersLen,
    IntentRoute,
    TaskContract,
    TaskContractOk,
    IntentFromTask,
    RunTask,
    TryTask,
    HandshakeHello,
    HandshakeAck,
    HandshakeNack,
    HandshakeOk,
    HandshakeDone,
    HandshakeWire,
    HandshakeParse,
    HandshakeNegotiate,
    Provenance,
    ProvenanceOk,
    ProvenanceHash,
    ProvenanceWire,
    ProvenanceParse,
    ProvenanceExtend,
    QuotaSet,
    QuotaClear,
    QuotaLeft,
    RecursionLimit,
    RecursionLimitClear,
    RecursionDepth,
    RecursionLimitGet,
    WorldStash,
    WorldHasStash,
    WorldDropStash,
    MergeWorld,
    SandboxActive,
    SandboxHas,
    SandboxGrant,
    SandboxRevoke,
    SandboxEnter,
    SandboxLeave,
    SandboxDepth,
    FuseAnswers,
    FuseIntents,
    ClockNow,
    ClockTick,
    ClockMerge,
    HappensBefore,
    Introspect,
    LodSet,
    LodGet,
    LodPick,
    SkillRegister,
    SkillHas,
    SkillVersion,
    SkillCaps,
    SkillLen,
    ScarRecord,
    ScarHas,
    ScarWhy,
    ScarClear,
    ScarLen,
    ConstitutionSet,
    ConstitutionSeal,
    ConstitutionSealed,
    ConstitutionHas,
    ConstitutionGet,
    ConstitutionOk,
    ConstitutionLen,
    ResourceCompute,
    ResourceComputeClear,
    EntropySet,
    EntropyClear,
    EntropyLeft,
    EntropyUsed,
    StagnationLimit,
    StagnationObserve,
    StagnationStreak,
    StagnationClear,
    StagnationLimitGet,
    Checkpoint,
    CheckpointHas,
    Rewind,
    CheckpointLen,
    Label,
    LabelOf,
    LabelUnwrap,
    LabelOk,
    LabelFlows,
    AuditAppend,
    AuditRoot,
    AuditLen,
    AuditVerify,
    AuditReload,
    CapBlockEnter,
    CapBlockLeave,
    StateCheckpoint,
    StateCap,
    StateLen,
    StateAt,
    StateRewind,
    RepRecord,
    RepScore,
    RepCalibration,
    RepHas,
    RepLen,
    DegradeSet,
    DegradeMode,
    DegradeModeGet,
    DegradeRoute,
    DegradeLen,
    Foreign,
    BoundaryAdmit,
    IsForeign,
    IntentOfferLat,
    IntentRouteFast,
    StrInt,
    StrFloat,
    Qalloc,
    H,
    X,
    Y,
    Z,
    SGate,
    TGate,
    Rx,
    Ry,
    Rz,
    Cnot,
    Cz,
    Swap,
    Toffoli,
    QuantumReset,
    QuantumBarrier,
    Measure,
    MeasureShots,
    MeasureInferred,
    QuantumGateCount,
    QuantumDepth,
    QuantumFidelity,
    QuantumDump,
    QuantumBloch,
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
    /// Batch FEATURES builtins via `batch::dispatch` (name constant idx, argc).
    RuntimeBuiltin(u16, u8),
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
    TuiScan,
    TuiScanLine,
    TuiScanIndented,
    TuiRequestAnimate,
    TuiAnimating,
    TuiStudioSplit,
    TuiStudioTop,
    TuiSection,
    TuiListRow,
    TuiLine,
    TuiSqlLine,
    TuiSqlEditLine,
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
    StatsAvailable,
    MlAvailable,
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
    /// Remaining `@fuel` for this call frame (#39; None = unlimited).
    fuel: Option<i64>,
}

/// #39: build parameter bindings (+ optional `ret`) for `@pre`/`@post` evaluation.
fn contract_bindings(
    program: &Program,
    chunk_idx: usize,
    args: &[Value],
    ret: Option<Value>,
) -> HashMap<String, Value> {
    let mut bindings = HashMap::new();
    if let Some(f) = program.fn_asts.get(&program.chunks[chunk_idx].name) {
        for (p, v) in f.params.iter().zip(args.iter()) {
            bindings.insert(p.name.clone(), v.clone());
        }
        if let Some(r) = ret {
            bindings.insert("ret".into(), r);
        }
    }
    bindings
}

/// #39: enforce one contract expression with the interpreter's exact E503 semantics.
fn contract_check(
    program: &Program,
    fname: &str,
    which: &str,
    expr: &crate::ast::Expr,
    bindings: HashMap<String, Value>,
    out: &mut dyn Write,
) -> Result<()> {
    let v = crate::eval::eval_contract_expr(expr, &bindings, &program.fn_asts, out)?;
    match v {
        Value::Bool(true) => Ok(()),
        Value::Bool(false) => Err(Error::Runtime {
            message: format!("E503: `@{which}` failed in `{fname}`"),
        }),
        other => Err(Error::Runtime {
            message: format!("E503: `@{which}` in `{fname}` returned non-Bool {other}"),
        }),
    }
}

/// #39: enforce `@pre`, then push the call frame with `@fuel` inheritance
/// (a frame without its own budget inherits the caller's remaining fuel,
/// mirroring the interpreter's thread-local contract-fuel semantics).
fn push_call_frame(
    program: &Program,
    frames: &mut Vec<Frame>,
    idx: usize,
    locals: Vec<Value>,
    out: &mut dyn Write,
) -> Result<()> {
    let fname = program.chunks[idx].name.clone();
    let contract = program.fn_asts.get(&fname).map(|f| f.contract.clone());
    if let Some(c) = &contract {
        if let Some(pre) = &c.pre {
            let b = contract_bindings(program, idx, &locals, None);
            contract_check(program, &fname, "pre", pre, b, out)?;
        }
    }
    crate::quota::enter(&fname)?;
    let parent_fuel = frames.last().and_then(|f| f.fuel);
    let fuel = contract.as_ref().and_then(|c| c.fuel).or(parent_fuel);
    frames.push(Frame {
        chunk: idx,
        ip: 0,
        locals,
        fuel,
    });
    Ok(())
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
    crate::mem::reset();
    crate::intent_auction::reset();
    crate::quota::reset();
    crate::sandbox::reset();
    crate::clock::reset();
    crate::lod::reset();
    crate::skill::reset();
    crate::scar::reset();
    crate::constitution::reset();
    crate::resource::reset();
    crate::stagnation::reset();
    crate::checkpoint::reset();
    crate::audit::reset();
    crate::state_hist::reset();
    crate::reputation::reset();
    crate::degrade::reset();
    crate::batch::reset();
    host::reset();
    crate::check::install_wave4_enums(&program.enum_items);
    let main = program.main as usize;
    if main >= program.chunks.len() {
        return Err(Error::Runtime {
            message: "bad main index".into(),
        });
    }
    if let Some(main_fn) = program.fn_asts.get("main") {
        crate::sandbox::grant_effects(&main_fn.effects);
    }

    let mut stack: Vec<Value> = Vec::new();
    let mut frames = vec![Frame {
        chunk: main,
        ip: 0,
        locals: Vec::new(),
        // #39: main's own `@fuel` budget (if declared).
        fuel: program
            .fn_asts
            .get("main")
            .and_then(|f| f.contract.fuel),
    }];
    crate::quota::enter(&program.chunks[main].name)?;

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
            Op::Add | Op::Sub | Op::Mul | Op::Div | Op::Rem => {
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
                    Value::Tensor { data, .. } => stack.push(Value::Int(data.len() as i64)),
                    _ => {
                        return Err(Error::Runtime {
                            message: "len expects List, Map, or Tensor".into(),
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
            Op::ListSet => {
                let v = pop(&mut stack)?;
                let idx = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(mut xs), Value::Int(i)) = (list, idx) else {
                    return Err(Error::Runtime {
                        message: "list_set expects (List, Int, T)".into(),
                    });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("list_set: index {i} out of bounds (len {})", xs.len()),
                    });
                }
                xs[i as usize] = v;
                stack.push(Value::List(xs));
            }
            Op::ListPop => {
                let Value::List(mut xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime {
                        message: "list_pop expects List".into(),
                    });
                };
                if xs.is_empty() {
                    return Err(Error::Runtime {
                        message: "list_pop: empty list".into(),
                    });
                }
                xs.pop();
                stack.push(Value::List(xs));
            }
            Op::ListSlice => {
                let end = pop(&mut stack)?;
                let start = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(xs), Value::Int(s), Value::Int(e)) = (list, start, end) else {
                    return Err(Error::Runtime {
                        message: "list_slice expects (List, Int, Int)".into(),
                    });
                };
                let n = xs.len() as i64;
                let s = s.clamp(0, n) as usize;
                let e = e.clamp(0, n) as usize;
                if s > e {
                    return Err(Error::Runtime {
                        message: "list_slice: start > end".into(),
                    });
                }
                stack.push(Value::List(xs[s..e].to_vec()));
            }
            Op::Tensor => {
                let v = pop(&mut stack)?;
                let Value::List(xs) = v else {
                    return Err(Error::Runtime {
                        message: "tensor expects List".into(),
                    });
                };
                let n = xs.len() as i64;
                stack.push(Value::Tensor {
                    shape: vec![n],
                    data: xs,
                });
            }
            Op::TensorShape => {
                let v = pop(&mut stack)?;
                let Value::Tensor { shape, .. } = v else {
                    return Err(Error::Runtime {
                        message: "tensor_shape expects Tensor".into(),
                    });
                };
                stack.push(Value::List(shape.into_iter().map(Value::Int).collect()));
            }
            Op::TensorRank => {
                let v = pop(&mut stack)?;
                let Value::Tensor { shape, .. } = v else {
                    return Err(Error::Runtime {
                        message: "tensor_rank expects Tensor".into(),
                    });
                };
                stack.push(Value::Int(shape.len() as i64));
            }
            Op::TensorNumel => {
                let v = pop(&mut stack)?;
                let Value::Tensor { data, .. } = v else {
                    return Err(Error::Runtime {
                        message: "tensor_numel expects Tensor".into(),
                    });
                };
                stack.push(Value::Int(data.len() as i64));
            }
            Op::TensorGet => {
                let idx = pop(&mut stack)?;
                let ten = pop(&mut stack)?;
                let (Value::Tensor { data, .. }, Value::Int(i)) = (ten, idx) else {
                    return Err(Error::Runtime {
                        message: "tensor_get expects (Tensor, Int)".into(),
                    });
                };
                if i < 0 || i as usize >= data.len() {
                    return Err(Error::Runtime {
                        message: format!("tensor_get index {i} out of bounds (len {})", data.len()),
                    });
                }
                stack.push(data[i as usize].clone());
            }
            Op::TensorReshape => {
                let shape_v = pop(&mut stack)?;
                let ten = pop(&mut stack)?;
                let (Value::Tensor { data, .. }, Value::List(shape_vals)) = (ten, shape_v) else {
                    return Err(Error::Runtime {
                        message: "tensor_reshape expects (Tensor, List[Int])".into(),
                    });
                };
                let mut shape = Vec::with_capacity(shape_vals.len());
                let mut prod: i64 = 1;
                for v in shape_vals {
                    let Value::Int(d) = v else {
                        return Err(Error::Runtime {
                            message: "tensor_reshape shape must be List[Int]".into(),
                        });
                    };
                    if d < 0 {
                        return Err(Error::Runtime {
                            message: "tensor_reshape dims must be >= 0".into(),
                        });
                    }
                    prod = prod.saturating_mul(d);
                    shape.push(d);
                }
                if prod as usize != data.len() {
                    return Err(Error::Runtime {
                        message: format!(
                            "tensor_reshape numel mismatch: shape product {prod} vs data {}",
                            data.len()
                        ),
                    });
                }
                stack.push(Value::Tensor { shape, data });
            }
            Op::TensorAdd => {
                let b = pop(&mut stack)?;
                let a = pop(&mut stack)?;
                let (Value::Tensor { shape: sa, data: da }, Value::Tensor { shape: sb, data: db }) =
                    (a, b)
                else {
                    return Err(Error::Runtime {
                        message: "tensor_add expects (Tensor, Tensor)".into(),
                    });
                };
                if sa != sb {
                    return Err(Error::Runtime {
                        message: format!("tensor_add shape mismatch {sa:?} vs {sb:?}"),
                    });
                }
                let mut out_data = Vec::with_capacity(da.len());
                for (x, y) in da.iter().zip(db.iter()) {
                    match (x, y) {
                        (Value::Int(i), Value::Int(j)) => out_data.push(Value::Int(i.wrapping_add(*j))),
                        (Value::Float(i), Value::Float(j)) => out_data.push(Value::Float(i + j)),
                        (Value::Int(i), Value::Float(j)) => out_data.push(Value::Float(*i as f64 + j)),
                        (Value::Float(i), Value::Int(j)) => out_data.push(Value::Float(i + *j as f64)),
                        _ => {
                            return Err(Error::Runtime {
                                message: "tensor_add expects Int/Float elems".into(),
                            });
                        }
                    }
                }
                stack.push(Value::Tensor {
                    shape: sa,
                    data: out_data,
                });
            }
            Op::Jvp => {
                let v = pop(&mut stack)?;
                let x = pop(&mut stack)?;
                let f = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                stack.push(crate::eval::jvp(&f, &x, &v, &fns, out)?);
            }
            Op::Grad => {
                let x = pop(&mut stack)?;
                let f = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                stack.push(crate::eval::grad(&f, &x, &fns, out)?);
            }
            Op::EpiWrap(tag) => {
                let v = pop(&mut stack)?;
                let tag = match tag {
                    0 => EpistemicTag::Verified,
                    1 => EpistemicTag::Inferred,
                    _ => EpistemicTag::Tainted,
                };
                stack.push(Value::Epistemic {
                    tag,
                    value: Box::new(v),
                });
            }
            Op::EpiUnwrap => {
                let v = pop(&mut stack)?;
                let Value::Epistemic { value, .. } = v else {
                    return Err(Error::Runtime {
                        message: "epi_unwrap expects epistemic value".into(),
                    });
                };
                stack.push(*value);
            }
            Op::VerifyGate => {
                let v = pop(&mut stack)?;
                let Value::Epistemic { value, .. } = v else {
                    return Err(Error::Runtime {
                        message: "verify_gate expects epistemic value".into(),
                    });
                };
                stack.push(Value::Epistemic {
                    tag: EpistemicTag::Verified,
                    value,
                });
            }
            Op::Intent => {
                let fuel = pop(&mut stack)?;
                let body = pop(&mut stack)?;
                let reply = pop(&mut stack)?;
                let conf = pop(&mut stack)?;
                let kind = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent".into()),
                    &[kind, conf, reply, body, fuel],
                    &fns,
                    out,
                )?);
            }
            Op::IntentOk => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_ok".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::IntentWire => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_wire".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::IntentParse => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_parse".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::IntentOffer => {
                let fuel = pop(&mut stack)?;
                let conf = pop(&mut stack)?;
                let kind = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_offer".into()),
                    &[kind, conf, fuel],
                    &fns,
                    out,
                )?);
            }
            Op::IntentClearOffers => {
                crate::intent_auction::clear_offers();
                stack.push(Value::Unit);
            }
            Op::IntentOffersLen => {
                stack.push(Value::Int(crate::intent_auction::offers_len()));
            }
            Op::IntentRoute => {
                let v = pop(&mut stack)?;
                stack.push(crate::intent_auction::route(&v)?);
            }
            Op::TaskContract => {
                let on_fail = pop(&mut stack)?;
                let budget = pop(&mut stack)?;
                let metric = pop(&mut stack)?;
                let goal = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("task_contract".into()),
                    &[goal, metric, budget, on_fail],
                    &fns,
                    out,
                )?);
            }
            Op::TaskContractOk => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("task_contract_ok".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::IntentFromTask => {
                let body = pop(&mut stack)?;
                let reply = pop(&mut stack)?;
                let conf = pop(&mut stack)?;
                let kind = pop(&mut stack)?;
                let c = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_from_task".into()),
                    &[c, kind, conf, reply, body],
                    &fns,
                    out,
                )?);
            }
            Op::RunTask => {
                let f = pop(&mut stack)?;
                let c = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("run_task".into()),
                    &[c, f],
                    &fns,
                    out,
                )?);
            }
            Op::TryTask => {
                let f = pop(&mut stack)?;
                let c = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = program
                    .fn_asts
                    .iter()
                    .map(|(k, v)| (k.as_str(), v))
                    .collect();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("try_task".into()),
                    &[c, f],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeHello => {
                let caps = pop(&mut stack)?;
                let from = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_hello".into()),
                    &[from, caps],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeAck => {
                let to = pop(&mut stack)?;
                let h = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_ack".into()),
                    &[h, to],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeNack => {
                let reason = pop(&mut stack)?;
                let h = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_nack".into()),
                    &[h, reason],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeOk => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_ok".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeDone => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_done".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeWire => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_wire".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeParse => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_parse".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::HandshakeNegotiate => {
                let b = pop(&mut stack)?;
                let a = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("handshake_negotiate".into()),
                    &[a, b],
                    &fns,
                    out,
                )?);
            }
            Op::Provenance => {
                let step = pop(&mut stack)?;
                let parent = pop(&mut stack)?;
                let reason = pop(&mut stack)?;
                let agent = pop(&mut stack)?;
                let source = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance".into()),
                    &[source, agent, reason, parent, step],
                    &fns,
                    out,
                )?);
            }
            Op::ProvenanceOk => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance_ok".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ProvenanceHash => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance_hash".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ProvenanceWire => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance_wire".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ProvenanceParse => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance_parse".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ProvenanceExtend => {
                let reason = pop(&mut stack)?;
                let agent = pop(&mut stack)?;
                let source = pop(&mut stack)?;
                let parent = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("provenance_extend".into()),
                    &[parent, source, agent, reason],
                    &fns,
                    out,
                )?);
            }
            Op::QuotaSet => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("quota_set".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::QuotaClear => {
                crate::quota::clear();
                stack.push(Value::Unit);
            }
            Op::QuotaLeft => {
                stack.push(Value::Int(crate::quota::left()));
            }
            Op::RecursionLimit => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("recursion_limit".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::RecursionLimitClear => {
                crate::quota::recursion_limit_clear();
                stack.push(Value::Unit);
            }
            Op::RecursionDepth => {
                stack.push(Value::Int(crate::quota::recursion_depth()));
            }
            Op::RecursionLimitGet => {
                stack.push(Value::Int(crate::quota::recursion_limit_get()));
            }
            Op::MemPut => {
                let v = pop(&mut stack)?;
                let hash = crate::mem::put(v, crate::mem::MemAcl::Public);
                stack.push(Value::MemRef { hash });
            }
            Op::MemPutAcl => {
                let acl_v = pop(&mut stack)?;
                let v = pop(&mut stack)?;
                let Value::Str(acl) = acl_v else {
                    return Err(Error::Runtime {
                        message: "mem_put_acl expects Str acl".into(),
                    });
                };
                let acl = crate::mem::MemAcl::parse(&acl).ok_or_else(|| Error::Runtime {
                    message: format!("mem_put_acl: unknown acl `{acl}`"),
                })?;
                let hash = crate::mem::put(v, acl);
                stack.push(Value::MemRef { hash });
            }
            Op::MemGet => {
                let v = pop(&mut stack)?;
                let Value::MemRef { hash } = v else {
                    return Err(Error::Runtime {
                        message: "mem_get expects MemRef".into(),
                    });
                };
                stack.push(crate::mem::get(&hash)?);
            }
            Op::MemHash => {
                let v = pop(&mut stack)?;
                let Value::MemRef { hash } = v else {
                    return Err(Error::Runtime {
                        message: "mem_hash expects MemRef".into(),
                    });
                };
                stack.push(Value::Str(hash));
            }
            Op::MemAcl => {
                let v = pop(&mut stack)?;
                let Value::MemRef { hash } = v else {
                    return Err(Error::Runtime {
                        message: "mem_acl expects MemRef".into(),
                    });
                };
                let acl = crate::mem::acl_of(&hash)?;
                stack.push(Value::Str(acl.as_str().into()));
            }
            Op::MemHas => {
                let v = pop(&mut stack)?;
                let hash = match v {
                    Value::MemRef { hash } => hash,
                    Value::Str(h) => h,
                    _ => {
                        return Err(Error::Runtime {
                            message: "mem_has expects MemRef or Str".into(),
                        });
                    }
                };
                stack.push(Value::Bool(crate::mem::has(&hash)));
            }
            Op::MemRef => {
                let v = pop(&mut stack)?;
                let Value::Str(hash) = v else {
                    return Err(Error::Runtime {
                        message: "mem_ref expects Str".into(),
                    });
                };
                stack.push(Value::MemRef { hash });
            }
            Op::MemLit(i) => {
                let c = program.chunks[chunk_idx]
                    .constants
                    .get(i as usize)
                    .ok_or_else(|| Error::Runtime {
                        message: "bad MemLit constant".into(),
                    })?;
                let Constant::Str(hash) = c else {
                    return Err(Error::Runtime {
                        message: "MemLit constant must be Str".into(),
                    });
                };
                stack.push(Value::MemRef {
                    hash: hash.clone(),
                });
            }
            Op::ForkWorld => {
                stack.push(Value::Int(crate::mem::fork_world()));
            }
            Op::CommitWorld => {
                crate::mem::commit_world()?;
                stack.push(Value::Unit);
            }
            Op::AbortWorld => {
                crate::mem::abort_world()?;
                stack.push(Value::Unit);
            }
            Op::WorldDepth => {
                stack.push(Value::Int(crate::mem::world_depth()));
            }
            Op::WorldStash => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("world_stash".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::WorldHasStash => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("world_has_stash".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::WorldDropStash => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("world_drop_stash".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::MergeWorld => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("merge_world".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SandboxActive => stack.push(Value::Bool(crate::sandbox::active())),
            Op::SandboxHas => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("sandbox_has".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SandboxGrant => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("sandbox_grant".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SandboxRevoke => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("sandbox_revoke".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SandboxEnter => {
                crate::sandbox::enter();
                stack.push(Value::Unit);
            }
            Op::SandboxLeave => {
                crate::sandbox::leave()?;
                stack.push(Value::Unit);
            }
            Op::SandboxDepth => stack.push(Value::Int(crate::sandbox::depth())),
            Op::FuseAnswers => {
                let mode = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("fuse_answers".into()),
                    &[list, mode],
                    &fns,
                    out,
                )?);
            }
            Op::FuseIntents => {
                let list = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("fuse_intents".into()),
                    &[list],
                    &fns,
                    out,
                )?);
            }
            Op::ClockNow => stack.push(Value::Int(crate::clock::now())),
            Op::ClockTick => stack.push(Value::Int(crate::clock::tick())),
            Op::ClockMerge => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("clock_merge".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::HappensBefore => {
                let b = pop(&mut stack)?;
                let a = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("happens_before".into()),
                    &[a, b],
                    &fns,
                    out,
                )?);
            }
            Op::Introspect => stack.push(crate::introspect::snapshot()),
            Op::LodSet => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("lod_set".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::LodGet => stack.push(Value::Int(crate::lod::get())),
            Op::LodPick => {
                let hi = pop(&mut stack)?;
                let mid = pop(&mut stack)?;
                let lo = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("lod_pick".into()),
                    &[lo, mid, hi],
                    &fns,
                    out,
                )?);
            }
            Op::SkillRegister => {
                let caps = pop(&mut stack)?;
                let ver = pop(&mut stack)?;
                let name = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("skill_register".into()),
                    &[name, ver, caps],
                    &fns,
                    out,
                )?);
            }
            Op::SkillHas => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("skill_has".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SkillVersion => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("skill_version".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SkillCaps => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("skill_caps".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::SkillLen => stack.push(Value::Int(crate::skill::len())),
            Op::ScarRecord => {
                let reason = pop(&mut stack)?;
                let path = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("scar_record".into()),
                    &[path, reason],
                    &fns,
                    out,
                )?);
            }
            Op::ScarHas => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("scar_has".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ScarWhy => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("scar_why".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ScarClear => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("scar_clear".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::ScarLen => stack.push(Value::Int(crate::scar::len())),
            Op::ConstitutionSet => {
                let v = pop(&mut stack)?;
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("constitution_set".into()),
                    &[k, v],
                    &fns,
                    out,
                )?);
            }
            Op::ConstitutionSeal => {
                crate::constitution::seal();
                stack.push(Value::Unit);
            }
            Op::ConstitutionSealed => stack.push(Value::Bool(crate::constitution::sealed())),
            Op::ConstitutionHas => {
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("constitution_has".into()),
                    &[k],
                    &fns,
                    out,
                )?);
            }
            Op::ConstitutionGet => {
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("constitution_get".into()),
                    &[k],
                    &fns,
                    out,
                )?);
            }
            Op::ConstitutionOk => {
                let v = pop(&mut stack)?;
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("constitution_ok".into()),
                    &[k, v],
                    &fns,
                    out,
                )?);
            }
            Op::ConstitutionLen => stack.push(Value::Int(crate::constitution::len())),
            Op::ResourceCompute => stack.push(Value::Int(crate::resource::compute())),
            Op::ResourceComputeClear => {
                crate::resource::compute_clear();
                stack.push(Value::Unit);
            }
            Op::EntropySet => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("entropy_set".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::EntropyClear => {
                crate::resource::entropy_clear();
                stack.push(Value::Unit);
            }
            Op::EntropyLeft => stack.push(Value::Int(crate::resource::entropy_left())),
            Op::EntropyUsed => stack.push(Value::Int(crate::resource::entropy_used())),
            Op::StagnationLimit => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("stagnation_limit".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::StagnationObserve => {
                let s = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("stagnation_observe".into()),
                    &[s],
                    &fns,
                    out,
                )?);
            }
            Op::StagnationStreak => stack.push(Value::Int(crate::stagnation::streak())),
            Op::StagnationClear => {
                crate::stagnation::clear();
                stack.push(Value::Unit);
            }
            Op::StagnationLimitGet => stack.push(Value::Int(crate::stagnation::limit())),
            Op::Checkpoint => stack.push(Value::Str(crate::checkpoint::checkpoint())),
            Op::CheckpointHas => {
                let id = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("checkpoint_has".into()),
                    &[id],
                    &fns,
                    out,
                )?);
            }
            Op::Rewind => {
                let id = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("rewind".into()),
                    &[id],
                    &fns,
                    out,
                )?);
            }
            Op::CheckpointLen => stack.push(Value::Int(crate::checkpoint::len())),
            Op::Label => {
                let payload = pop(&mut stack)?;
                let lab = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("label".into()),
                    &[lab, payload],
                    &fns,
                    out,
                )?);
            }
            Op::LabelOf => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("label_of".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::LabelUnwrap => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("label_unwrap".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::LabelOk => {
                let v = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("label_ok".into()),
                    &[v],
                    &fns,
                    out,
                )?);
            }
            Op::LabelFlows => {
                let dst = pop(&mut stack)?;
                let src = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("label_flows".into()),
                    &[src, dst],
                    &fns,
                    out,
                )?);
            }
            Op::AuditAppend => {
                let ev = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("audit_append".into()),
                    &[ev],
                    &fns,
                    out,
                )?);
            }
            Op::AuditRoot => stack.push(Value::Str(crate::audit::root())),
            Op::AuditLen => stack.push(Value::Int(crate::audit::len())),
            Op::AuditVerify => stack.push(Value::Bool(crate::audit::verify())),
            Op::AuditReload => stack.push(Value::Bool(crate::audit::reload())),
            Op::CapBlockEnter => {
                let a = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("cap_block_enter".into()),
                    &[a],
                    &fns,
                    out,
                )?);
            }
            Op::CapBlockLeave => {
                crate::sandbox::cap_block_leave()?;
                stack.push(Value::Unit);
            }
            Op::StateCheckpoint => {
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("state_checkpoint".into()),
                    &[],
                    &fns,
                    out,
                )?);
            }
            Op::StateCap => {
                let n = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("state_cap".into()),
                    &[n],
                    &fns,
                    out,
                )?);
            }
            Op::StateLen => stack.push(Value::Int(crate::state_hist::len())),
            Op::StateAt => {
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("state_at".into()),
                    &[k],
                    &fns,
                    out,
                )?);
            }
            Op::StateRewind => {
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("state_rewind".into()),
                    &[k],
                    &fns,
                    out,
                )?);
            }
            Op::RepRecord => {
                let conf = pop(&mut stack)?;
                let ok = pop(&mut stack)?;
                let dom = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("rep_record".into()),
                    &[dom, ok, conf],
                    &fns,
                    out,
                )?);
            }
            Op::RepScore => {
                let d = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("rep_score".into()),
                    &[d],
                    &fns,
                    out,
                )?);
            }
            Op::RepCalibration => {
                let d = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("rep_calibration".into()),
                    &[d],
                    &fns,
                    out,
                )?);
            }
            Op::RepHas => {
                let d = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("rep_has".into()),
                    &[d],
                    &fns,
                    out,
                )?);
            }
            Op::RepLen => stack.push(Value::Int(crate::reputation::len())),
            Op::DegradeSet => {
                let f = pop(&mut stack)?;
                let p = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("degrade_set".into()),
                    &[p, f],
                    &fns,
                    out,
                )?);
            }
            Op::DegradeMode => {
                let m = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("degrade_mode".into()),
                    &[m],
                    &fns,
                    out,
                )?);
            }
            Op::DegradeModeGet => stack.push(Value::Str(crate::degrade::mode())),
            Op::DegradeRoute => {
                let p = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("degrade_route".into()),
                    &[p],
                    &fns,
                    out,
                )?);
            }
            Op::DegradeLen => stack.push(Value::Int(crate::degrade::len())),
            Op::Foreign => {
                let v = pop(&mut stack)?;
                stack.push(crate::boundary::foreign(v));
            }
            Op::BoundaryAdmit => {
                let v = pop(&mut stack)?;
                let k = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("boundary_admit".into()),
                    &[k, v],
                    &fns,
                    out,
                )?);
            }
            Op::IsForeign => {
                let v = pop(&mut stack)?;
                stack.push(Value::Bool(crate::boundary::is_foreign(&v)));
            }
            Op::IntentOfferLat => {
                let lat = pop(&mut stack)?;
                let fuel = pop(&mut stack)?;
                let conf = pop(&mut stack)?;
                let kind = pop(&mut stack)?;
                let fns: HashMap<&str, &FnItem> = HashMap::new();
                stack.push(crate::eval::eval_callable(
                    &Value::FnRef("intent_offer_lat".into()),
                    &[kind, conf, fuel, lat],
                    &fns,
                    out,
                )?);
            }
            Op::IntentRouteFast => {
                let v = pop(&mut stack)?;
                stack.push(crate::intent_auction::route_fast(&v)?);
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
            Op::Y => {
                let q = expect_int(pop(&mut stack)?, "y")?;
                crate::quantum::y(q)?;
                stack.push(Value::Unit);
            }
            Op::Z => {
                let q = expect_int(pop(&mut stack)?, "z")?;
                crate::quantum::z(q)?;
                stack.push(Value::Unit);
            }
            Op::SGate => {
                let q = expect_int(pop(&mut stack)?, "s")?;
                crate::quantum::s(q)?;
                stack.push(Value::Unit);
            }
            Op::TGate => {
                let q = expect_int(pop(&mut stack)?, "t")?;
                crate::quantum::t(q)?;
                stack.push(Value::Unit);
            }
            Op::Rx | Op::Ry | Op::Rz => {
                let theta = expect_floatish(pop(&mut stack)?, "rx/ry/rz")?;
                let q = expect_int(pop(&mut stack)?, "rx/ry/rz")?;
                match op {
                    Op::Rx => crate::quantum::rx(q, theta)?,
                    Op::Ry => crate::quantum::ry(q, theta)?,
                    Op::Rz => crate::quantum::rz(q, theta)?,
                    _ => unreachable!(),
                }
                stack.push(Value::Unit);
            }
            Op::Cnot => {
                let t = expect_int(pop(&mut stack)?, "cnot")?;
                let c = expect_int(pop(&mut stack)?, "cnot")?;
                crate::quantum::cnot(c, t)?;
                stack.push(Value::Unit);
            }
            Op::Cz => {
                let t = expect_int(pop(&mut stack)?, "cz")?;
                let c = expect_int(pop(&mut stack)?, "cz")?;
                crate::quantum::cz(c, t)?;
                stack.push(Value::Unit);
            }
            Op::Swap => {
                let b = expect_int(pop(&mut stack)?, "swap")?;
                let a = expect_int(pop(&mut stack)?, "swap")?;
                crate::quantum::swap(a, b)?;
                stack.push(Value::Unit);
            }
            Op::Toffoli => {
                let t = expect_int(pop(&mut stack)?, "toffoli")?;
                let c2 = expect_int(pop(&mut stack)?, "toffoli")?;
                let c1 = expect_int(pop(&mut stack)?, "toffoli")?;
                crate::quantum::toffoli(c1, c2, t)?;
                stack.push(Value::Unit);
            }
            Op::QuantumReset => {
                crate::quantum::quantum_reset()?;
                stack.push(Value::Unit);
            }
            Op::QuantumBarrier => {
                crate::quantum::quantum_barrier();
                stack.push(Value::Unit);
            }
            Op::Measure => {
                let q = expect_int(pop(&mut stack)?, "measure")?;
                stack.push(Value::Int(crate::quantum::measure(q)?));
            }
            Op::MeasureShots => {
                let shots = expect_int(pop(&mut stack)?, "measure_shots")?;
                let q = expect_int(pop(&mut stack)?, "measure_shots")?;
                let bits = crate::quantum::measure_shots(q, shots)?;
                stack.push(Value::List(bits.into_iter().map(Value::Int).collect()));
            }
            Op::QuantumGateCount => {
                stack.push(Value::Int(crate::quantum::quantum_gate_count()));
            }
            Op::QuantumDepth => {
                stack.push(Value::Int(crate::quantum::quantum_depth()));
            }
            Op::QuantumFidelity => {
                stack.push(Value::Float(crate::quantum::quantum_fidelity()));
            }
            Op::QuantumDump => {
                stack.push(Value::Str(crate::quantum::dump_json()));
            }
            Op::QuantumBloch => {
                let q = expect_int(pop(&mut stack)?, "quantum_bloch")?;
                stack.push(Value::Str(crate::quantum::bloch_json(q)?));
            }
            Op::MeasureInferred => {
                let q = expect_int(pop(&mut stack)?, "measure_inferred")?;
                let bit = crate::quantum::measure(q)?;
                stack.push(Value::Epistemic {
                    tag: EpistemicTag::Inferred,
                    value: Box::new(Value::Int(bit)),
                });
            }
            Op::ReadFile => {
                crate::sandbox::require("fs", "read_file")?;
                let path = expect_str(pop(&mut stack)?, "read_file")?;
                let data = std::fs::read_to_string(&path).map_err(|e| Error::Runtime {
                    message: format!("read_file: {e}"),
                })?;
                stack.push(Value::Str(data));
            }
            Op::WriteFile => {
                crate::sandbox::require("fs", "write_file")?;
                let content = expect_str(pop(&mut stack)?, "write_file")?;
                let path = expect_str(pop(&mut stack)?, "write_file")?;
                std::fs::write(&path, &content).map_err(|e| Error::Runtime {
                    message: format!("write_file: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::HttpGet => {
                crate::sandbox::require("net", "http_get")?;
                let url = expect_str(pop(&mut stack)?, "http_get")?;
                stack.push(crate::boundary::foreign(Value::Str(host::http_get(&url)?)));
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
                push_call_frame(program, &mut frames, idx, args, out)?;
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

            Op::RuntimeBuiltin(name_i, argc) => {
                let argc = argc as usize;
                let name = const_str(&program.chunks[frames.last().unwrap().chunk], name_i)?;
                if stack.len() < argc {
                    return Err(Error::Runtime {
                        message: "stack underflow RuntimeBuiltin".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                // #35: route statically-dispatched modules (tool_stream /
                // tensor_dsl) like compile.rs's builtin gate does.
                let v = if crate::batch::is_batch_builtin(&name) {
                    crate::batch::dispatch(&name, &args)?
                } else if crate::tool_stream::is_builtin(&name) {
                    crate::tool_stream::dispatch(&name, &args)?
                } else if crate::tensor_dsl::is_builtin(&name) {
                    crate::tensor_dsl::dispatch(&name, &args)?
                } else {
                    crate::batch::dispatch(&name, &args)?
                };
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
                        push_call_frame(program, &mut frames, idx, args, out)?;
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
                        crate::quota::leave();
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
            Op::ChanNew => stack.push(Value::Chan(crate::channel::chan_new()?)),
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
                push_call_frame(program, &mut frames, idx, locals, out)?;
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
            Op::TuiScan => stack.push(Value::Str(crate::tui::scan())),
            Op::TuiScanLine => {
                let s = expect_str(pop(&mut stack)?, "tui_scan_line")?;
                crate::tui::scan_line(&s);
                stack.push(Value::Unit);
            }
            Op::TuiScanIndented => {
                let s = expect_str(pop(&mut stack)?, "tui_scan_indented")?;
                let ind = expect_int(pop(&mut stack)?, "tui_scan_indented")?;
                crate::tui::scan_line_indent(ind, &s);
                stack.push(Value::Unit);
            }
            Op::TuiRequestAnimate => {
                crate::tui::request_animate();
                stack.push(Value::Unit);
            }
            Op::TuiAnimating => {
                stack.push(Value::Int(if crate::tui::wants_animate() { 1 } else { 0 }));
            }
            Op::TuiStudioSplit => {
                let c = expect_int(pop(&mut stack)?, "tui_studio_split")?;
                let s = expect_int(pop(&mut stack)?, "tui_studio_split")?;
                let e = expect_int(pop(&mut stack)?, "tui_studio_split")?;
                crate::tui::studio_split(e, s, c);
                stack.push(Value::Unit);
            }
            Op::TuiStudioTop => {
                let p = expect_int(pop(&mut stack)?, "tui_studio_top")?;
                crate::tui::studio_top_pct(p);
                stack.push(Value::Unit);
            }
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
            Op::TuiSqlLine => {
                let cur = expect_int(pop(&mut stack)?, "tui_sql_line")?;
                let sel = expect_int(pop(&mut stack)?, "tui_sql_line")?;
                let s = expect_str(pop(&mut stack)?, "tui_sql_line")?;
                crate::tui::sql_line(&s, sel, cur);
                stack.push(Value::Unit);
            }
            Op::TuiSqlEditLine => {
                let sel_hi = expect_int(pop(&mut stack)?, "tui_sql_edit_line")?;
                let sel_lo = expect_int(pop(&mut stack)?, "tui_sql_edit_line")?;
                let caret = expect_int(pop(&mut stack)?, "tui_sql_edit_line")?;
                let s = expect_str(pop(&mut stack)?, "tui_sql_edit_line")?;
                crate::tui::sql_edit_line(&s, caret, sel_lo, sel_hi);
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
                crate::resource::entropy_burn("random_int")?;
                let hi = expect_int(pop(&mut stack)?, "random_int")?;
                let lo = expect_int(pop(&mut stack)?, "random_int")?;
                stack.push(Value::Int(crate::screen::random_int(lo, hi)?));
            }
            Op::ReaAvailable => stack.push(Value::Bool(crate::rea::available())),
            Op::ReaAnalyze => {
                let path = expect_str(pop(&mut stack)?, "rea_analyze")?;
                stack.push(Value::Str(crate::rea::analyze(&path)?));
            }
            Op::StatsAvailable => stack.push(Value::Bool(crate::stats_ml::stats_available())),
            Op::MlAvailable => stack.push(Value::Bool(crate::stats_ml::ml_available())),
            Op::FuelBurn => {
                // #39: per-statement `@fuel` decrement for the current frame.
                if let Some(frame) = frames.last_mut() {
                    if let Some(left) = frame.fuel {
                        if left <= 0 {
                            return Err(Error::Runtime {
                                message: format!(
                                    "E504: fuel exhausted in `{}`",
                                    program.chunks[frame.chunk].name
                                ),
                            });
                        }
                        frame.fuel = Some(left - 1);
                    }
                }
            }
            Op::Return => {
                let ret = pop(&mut stack).unwrap_or(Value::Unit);
                let frame = frames.pop();
                crate::quota::leave();
                // #39: enforce `@post` on the returning function (E503 parity).
                if let Some(fr) = &frame {
                    if let Some(f) = program.fn_asts.get(&program.chunks[fr.chunk].name) {
                        if let Some(post) = &f.contract.post {
                            let b = contract_bindings(
                                program,
                                fr.chunk,
                                &fr.locals,
                                Some(ret.clone()),
                            );
                            contract_check(program, &f.name, "post", post, b, out)?;
                        }
                    }
                }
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
        // #39: the entry function's own `@fuel` budget (if declared).
        fuel: program
            .fn_asts
            .get(&program.chunks[chunk_idx].name)
            .and_then(|f| f.contract.fuel),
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
            Op::Add | Op::Sub | Op::Mul | Op::Div | Op::Rem => {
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
                    Value::Tensor { data, .. } => stack.push(Value::Int(data.len() as i64)),
                    _ => {
                        return Err(Error::Runtime {
                            message: "len expects List, Map, or Tensor".into(),
                        });
                    }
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
            Op::ListSet => {
                let v = pop(&mut stack)?;
                let idx = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(mut xs), Value::Int(i)) = (list, idx) else {
                    return Err(Error::Runtime { message: "list_set expects (List, Int, T)".into() });
                };
                if i < 0 || i as usize >= xs.len() {
                    return Err(Error::Runtime {
                        message: format!("list_set: index {i} out of bounds (len {})", xs.len()),
                    });
                }
                xs[i as usize] = v;
                stack.push(Value::List(xs));
            }
            Op::ListPop => {
                let Value::List(mut xs) = pop(&mut stack)? else {
                    return Err(Error::Runtime { message: "list_pop expects List".into() });
                };
                if xs.is_empty() {
                    return Err(Error::Runtime { message: "list_pop: empty list".into() });
                }
                xs.pop();
                stack.push(Value::List(xs));
            }
            Op::ListSlice => {
                let end = pop(&mut stack)?;
                let start = pop(&mut stack)?;
                let list = pop(&mut stack)?;
                let (Value::List(xs), Value::Int(s), Value::Int(e)) = (list, start, end) else {
                    return Err(Error::Runtime { message: "list_slice expects (List, Int, Int)".into() });
                };
                let n = xs.len() as i64;
                let s = s.clamp(0, n) as usize;
                let e = e.clamp(0, n) as usize;
                if s > e {
                    return Err(Error::Runtime { message: "list_slice: start > end".into() });
                }
                stack.push(Value::List(xs[s..e].to_vec()));
            }
            Op::Tensor
            | Op::TensorShape
            | Op::TensorRank
            | Op::TensorNumel
            | Op::TensorGet
            | Op::TensorReshape
            | Op::TensorAdd
            | Op::Jvp
            | Op::Grad
            | Op::EpiWrap(_)
            | Op::EpiUnwrap
            | Op::VerifyGate
            | Op::Intent
            | Op::IntentOk
            | Op::IntentWire
            | Op::IntentParse
            | Op::IntentOffer
            | Op::IntentClearOffers
            | Op::IntentOffersLen
            | Op::IntentRoute
            | Op::TaskContract
            | Op::TaskContractOk
            | Op::IntentFromTask
            | Op::RunTask
            | Op::TryTask
            | Op::HandshakeHello
            | Op::HandshakeAck
            | Op::HandshakeNack
            | Op::HandshakeOk
            | Op::HandshakeDone
            | Op::HandshakeWire
            | Op::HandshakeParse
            | Op::HandshakeNegotiate
            | Op::Provenance
            | Op::ProvenanceOk
            | Op::ProvenanceHash
            | Op::ProvenanceWire
            | Op::ProvenanceParse
            | Op::ProvenanceExtend
            | Op::QuotaSet
            | Op::QuotaClear
            | Op::QuotaLeft
            | Op::RecursionLimit
            | Op::RecursionLimitClear
            | Op::RecursionDepth
            | Op::RecursionLimitGet
            | Op::MemPut
            | Op::MemPutAcl
            | Op::MemGet
            | Op::MemHash
            | Op::MemAcl
            | Op::MemHas
            | Op::MemRef
            | Op::MemLit(_)
            | Op::ForkWorld
            | Op::CommitWorld
            | Op::AbortWorld
            | Op::WorldDepth
            | Op::WorldStash
            | Op::WorldHasStash
            | Op::WorldDropStash
            | Op::MergeWorld
            | Op::SandboxActive
            | Op::SandboxHas
            | Op::SandboxGrant
            | Op::SandboxRevoke
            | Op::SandboxEnter
            | Op::SandboxLeave
            | Op::SandboxDepth
            | Op::FuseAnswers
            | Op::FuseIntents
            | Op::ClockNow
            | Op::ClockTick
            | Op::ClockMerge
            | Op::HappensBefore
            | Op::Introspect
            | Op::LodSet
            | Op::LodGet
            | Op::LodPick
            | Op::SkillRegister
            | Op::SkillHas
            | Op::SkillVersion
            | Op::SkillCaps
            | Op::SkillLen
            | Op::ScarRecord
            | Op::ScarHas
            | Op::ScarWhy
            | Op::ScarClear
            | Op::ScarLen
            | Op::ConstitutionSet
            | Op::ConstitutionSeal
            | Op::ConstitutionSealed
            | Op::ConstitutionHas
            | Op::ConstitutionGet
            | Op::ConstitutionOk
            | Op::ConstitutionLen
            | Op::ResourceCompute
            | Op::ResourceComputeClear
            | Op::EntropySet
            | Op::EntropyClear
            | Op::EntropyLeft
            | Op::EntropyUsed
            | Op::StagnationLimit
            | Op::StagnationObserve
            | Op::StagnationStreak
            | Op::StagnationClear
            | Op::StagnationLimitGet
            | Op::Checkpoint
            | Op::CheckpointHas
            | Op::Rewind
            | Op::CheckpointLen
            | Op::Label
            | Op::LabelOf
            | Op::LabelUnwrap
            | Op::LabelOk
            | Op::LabelFlows
            | Op::AuditAppend
            | Op::AuditRoot
            | Op::AuditLen
            | Op::AuditVerify
            | Op::AuditReload
            | Op::CapBlockEnter
            | Op::CapBlockLeave
            | Op::StateCheckpoint
            | Op::StateCap
            | Op::StateLen
            | Op::StateAt
            | Op::StateRewind
            | Op::RepRecord
            | Op::RepScore
            | Op::RepCalibration
            | Op::RepHas
            | Op::RepLen
            | Op::DegradeSet
            | Op::DegradeMode
            | Op::DegradeModeGet
            | Op::DegradeRoute
            | Op::DegradeLen
            | Op::Foreign
            | Op::BoundaryAdmit
            | Op::IsForeign
            | Op::IntentOfferLat
            | Op::IntentRouteFast => {
                return Err(Error::Runtime {
                    message: "tensor/ad/epi/intent/mem op not supported inside spawn helper".into(),
                });
            }
            Op::StrInt => {
                match pop(&mut stack)? {
                    Value::Int(n) => stack.push(Value::Str(n.to_string())),
                    _ => {
                        return Err(Error::Runtime {
                            message: "str_int expects Int".into(),
                        });
                    }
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
            Op::Y => {
                let q = expect_int(pop(&mut stack)?, "y")?;
                crate::quantum::y(q)?;
                stack.push(Value::Unit);
            }
            Op::Z => {
                let q = expect_int(pop(&mut stack)?, "z")?;
                crate::quantum::z(q)?;
                stack.push(Value::Unit);
            }
            Op::SGate => {
                let q = expect_int(pop(&mut stack)?, "s")?;
                crate::quantum::s(q)?;
                stack.push(Value::Unit);
            }
            Op::TGate => {
                let q = expect_int(pop(&mut stack)?, "t")?;
                crate::quantum::t(q)?;
                stack.push(Value::Unit);
            }
            Op::Rx | Op::Ry | Op::Rz => {
                let theta = expect_floatish(pop(&mut stack)?, "rx/ry/rz")?;
                let q = expect_int(pop(&mut stack)?, "rx/ry/rz")?;
                match op {
                    Op::Rx => crate::quantum::rx(q, theta)?,
                    Op::Ry => crate::quantum::ry(q, theta)?,
                    Op::Rz => crate::quantum::rz(q, theta)?,
                    _ => unreachable!(),
                }
                stack.push(Value::Unit);
            }
            Op::Cnot => {
                let t = expect_int(pop(&mut stack)?, "cnot")?;
                let c = expect_int(pop(&mut stack)?, "cnot")?;
                crate::quantum::cnot(c, t)?;
                stack.push(Value::Unit);
            }
            Op::Cz => {
                let t = expect_int(pop(&mut stack)?, "cz")?;
                let c = expect_int(pop(&mut stack)?, "cz")?;
                crate::quantum::cz(c, t)?;
                stack.push(Value::Unit);
            }
            Op::Swap => {
                let b = expect_int(pop(&mut stack)?, "swap")?;
                let a = expect_int(pop(&mut stack)?, "swap")?;
                crate::quantum::swap(a, b)?;
                stack.push(Value::Unit);
            }
            Op::Toffoli => {
                let t = expect_int(pop(&mut stack)?, "toffoli")?;
                let c2 = expect_int(pop(&mut stack)?, "toffoli")?;
                let c1 = expect_int(pop(&mut stack)?, "toffoli")?;
                crate::quantum::toffoli(c1, c2, t)?;
                stack.push(Value::Unit);
            }
            Op::QuantumReset => {
                crate::quantum::quantum_reset()?;
                stack.push(Value::Unit);
            }
            Op::QuantumBarrier => {
                crate::quantum::quantum_barrier();
                stack.push(Value::Unit);
            }
            Op::Measure => {
                let q = expect_int(pop(&mut stack)?, "measure")?;
                stack.push(Value::Int(crate::quantum::measure(q)?));
            }
            Op::MeasureShots => {
                let shots = expect_int(pop(&mut stack)?, "measure_shots")?;
                let q = expect_int(pop(&mut stack)?, "measure_shots")?;
                let bits = crate::quantum::measure_shots(q, shots)?;
                stack.push(Value::List(bits.into_iter().map(Value::Int).collect()));
            }
            Op::QuantumGateCount => {
                stack.push(Value::Int(crate::quantum::quantum_gate_count()));
            }
            Op::QuantumDepth => {
                stack.push(Value::Int(crate::quantum::quantum_depth()));
            }
            Op::QuantumFidelity => {
                stack.push(Value::Float(crate::quantum::quantum_fidelity()));
            }
            Op::QuantumDump => {
                stack.push(Value::Str(crate::quantum::dump_json()));
            }
            Op::QuantumBloch => {
                let q = expect_int(pop(&mut stack)?, "quantum_bloch")?;
                stack.push(Value::Str(crate::quantum::bloch_json(q)?));
            }
            Op::MeasureInferred => {
                let q = expect_int(pop(&mut stack)?, "measure_inferred")?;
                let bit = crate::quantum::measure(q)?;
                stack.push(Value::Epistemic {
                    tag: EpistemicTag::Inferred,
                    value: Box::new(Value::Int(bit)),
                });
            }
            Op::ReadFile => {
                crate::sandbox::require("fs", "read_file")?;
                let path = expect_str(pop(&mut stack)?, "read_file")?;
                let data = std::fs::read_to_string(path).map_err(|e| Error::Runtime {
                    message: format!("read_file: {e}"),
                })?;
                stack.push(Value::Str(data));
            }
            Op::WriteFile => {
                crate::sandbox::require("fs", "write_file")?;
                let content = expect_str(pop(&mut stack)?, "write_file")?;
                let path = expect_str(pop(&mut stack)?, "write_file")?;
                std::fs::write(path, content).map_err(|e| Error::Runtime {
                    message: format!("write_file: {e}"),
                })?;
                stack.push(Value::Unit);
            }
            Op::HttpGet => {
                crate::sandbox::require("net", "http_get")?;
                let url = expect_str(pop(&mut stack)?, "http_get")?;
                stack.push(crate::boundary::foreign(Value::Str(host::http_get(&url)?)));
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
                push_call_frame(program, &mut frames, idx, args, out)?;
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

            Op::RuntimeBuiltin(name_i, argc) => {
                let argc = argc as usize;
                let name = const_str(&program.chunks[frames.last().unwrap().chunk], name_i)?;
                if stack.len() < argc {
                    return Err(Error::Runtime {
                        message: "stack underflow RuntimeBuiltin".into(),
                    });
                }
                let args: Vec<Value> = stack.split_off(stack.len() - argc);
                // #35: route statically-dispatched modules (tool_stream /
                // tensor_dsl) like compile.rs's builtin gate does.
                let v = if crate::batch::is_batch_builtin(&name) {
                    crate::batch::dispatch(&name, &args)?
                } else if crate::tool_stream::is_builtin(&name) {
                    crate::tool_stream::dispatch(&name, &args)?
                } else if crate::tensor_dsl::is_builtin(&name) {
                    crate::tensor_dsl::dispatch(&name, &args)?
                } else {
                    crate::batch::dispatch(&name, &args)?
                };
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
            | Op::TuiScan
            | Op::TuiScanLine
            | Op::TuiScanIndented
            | Op::TuiRequestAnimate
            | Op::TuiAnimating
            | Op::TuiStudioSplit
            | Op::TuiStudioTop
            | Op::TuiSection
            | Op::TuiListRow
            | Op::TuiLine
            | Op::TuiSqlLine
            | Op::TuiSqlEditLine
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
            | Op::ReaAnalyze
            | Op::StatsAvailable
            | Op::MlAvailable => {
                return Err(Error::Runtime {
                    message: "op not supported inside spawn helper".into(),
                });
            }
            Op::FuelBurn => {
                // #39: per-statement `@fuel` decrement for the current frame.
                if let Some(frame) = frames.last_mut() {
                    if let Some(left) = frame.fuel {
                        if left <= 0 {
                            return Err(Error::Runtime {
                                message: format!(
                                    "E504: fuel exhausted in `{}`",
                                    program.chunks[frame.chunk].name
                                ),
                            });
                        }
                        frame.fuel = Some(left - 1);
                    }
                }
            }
            Op::Return => {
                let ret = pop(&mut stack).unwrap_or(Value::Unit);
                let frame = frames.pop();
                crate::quota::leave();
                // #39: enforce `@post` on the returning function (E503 parity).
                if let Some(fr) = &frame {
                    if let Some(f) = program.fn_asts.get(&program.chunks[fr.chunk].name) {
                        if let Some(post) = &f.contract.post {
                            let b = contract_bindings(
                                program,
                                fr.chunk,
                                &fr.locals,
                                Some(ret.clone()),
                            );
                            contract_check(program, &f.name, "post", post, b, out)?;
                        }
                    }
                }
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

fn expect_floatish(v: Value, ctx: &str) -> Result<f64> {
    match v {
        Value::Float(f) => Ok(f),
        Value::Int(n) => Ok(n as f64),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Float"),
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
            // #31: checked i64 arithmetic — overflow is a clean E513, never a
            // silent two's-complement wrap. Opt into wrap via `wrapping_*`.
            Op::Add => a
                .checked_add(*b)
                .ok_or_else(|| Error::Runtime { message: "E513: integer overflow in `add`".into() })?,
            Op::Sub => a
                .checked_sub(*b)
                .ok_or_else(|| Error::Runtime { message: "E513: integer overflow in `sub`".into() })?,
            Op::Mul => a
                .checked_mul(*b)
                .ok_or_else(|| Error::Runtime { message: "E513: integer overflow in `mul`".into() })?,
            Op::Div => {
                if *b == 0 {
                    return Err(Error::Runtime {
                        message: "division by zero".into(),
                    });
                }
                if *a == i64::MIN && *b == -1 {
                    return Err(Error::Runtime {
                        message: "E513: integer overflow in `div`".into(),
                    });
                }
                a / b
            }
            Op::Rem => {
                if *b == 0 {
                    return Err(Error::Runtime {
                        message: "modulo by zero".into(),
                    });
                }
                if *a == i64::MIN && *b == -1 {
                    return Err(Error::Runtime {
                        message: "E513: integer overflow in `rem`".into(),
                    });
                }
                a % b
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
                Op::Rem => {
                    if b == 0.0 {
                        return Err(Error::Runtime {
                            message: "modulo by zero".into(),
                        });
                    }
                    a % b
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
    crate::process_cli::ensure_os_kit();
    let program = crate::compile::compile_source(source)?;
    execute(&program, out)
}

/// Compile + run a path (resolves `import` via `load_path`).
pub fn run_vm_path(path: &std::path::Path, out: &mut dyn Write) -> Result<Value> {
    crate::process_cli::ensure_os_kit();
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
