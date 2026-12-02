use serde::{Deserialize, Serialize};

/// Top-level compilation unit.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Module {
    pub name: String,
    pub items: Vec<Item>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Item {
    Import { name: String },
    Record(RecordItem),
    Enum(EnumItem),
    Fn(FnItem),
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct RecordItem {
    pub name: String,
    #[serde(default)]
    pub type_params: Vec<String>,
    pub fields: Vec<Param>,
    #[serde(default)]
    pub is_pub: bool,
}

/// User ADT: `enum Shape { Circle(Int), Rect(Int, Int), Dot }`.
#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct EnumItem {
    pub name: String,
    #[serde(default)]
    pub type_params: Vec<String>,
    pub variants: Vec<EnumVariant>,
    #[serde(default)]
    pub is_pub: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct EnumVariant {
    pub name: String,
    /// Positional payload types (`Circle(Int)` → `[Int]`).
    pub fields: Vec<Type>,
}

/// Declared computational effects (AI-first: explicit, machine-checkable).
#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum Effect {
    Io,
    Quantum,
    Fs,
    Net,
    Async,
    /// Terminal / framebuffer UI (TUI + simple games).
    Tui,
    /// Reverse-engineer host bridge (REA CLI / agent).
    Rea,
}

impl Effect {
    pub fn as_str(self) -> &'static str {
        match self {
            Effect::Io => "io",
            Effect::Quantum => "quantum",
            Effect::Fs => "fs",
            Effect::Net => "net",
            Effect::Async => "async",
            Effect::Tui => "tui",
            Effect::Rea => "rea",
        }
    }

    pub fn parse(name: &str) -> Option<Self> {
        match name {
            "io" => Some(Effect::Io),
            "quantum" => Some(Effect::Quantum),
            "fs" => Some(Effect::Fs),
            "net" => Some(Effect::Net),
            "async" => Some(Effect::Async),
            "tui" => Some(Effect::Tui),
            "rea" => Some(Effect::Rea),
            _ => None,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct FnItem {
    pub name: String,
    #[serde(default)]
    pub type_params: Vec<String>,
    pub params: Vec<Param>,
    pub ret: Type,
    #[serde(default)]
    pub effects: Vec<Effect>,
    pub body: Vec<Stmt>,
    /// Start byte offset of each top-level body statement (debug/sourcemap).
    #[serde(default)]
    pub body_spans: Vec<usize>,
    #[serde(default)]
    pub is_pub: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct Param {
    pub name: String,
    pub ty: Type,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Type {
    Unit,
    Str,
    Int,
    /// IEEE-754 binary64.
    Float,
    Bool,
    Qubit,
    List { elem: Box<Type> },
    Task { elem: Box<Type> },
    /// `Map[K, V]` — Wave 2; runtime keys are `Str`.
    Map { key: Box<Type>, val: Box<Type> },
    /// `Chan[T]` — Wave 3 MPSC channel.
    Chan { elem: Box<Type> },
    /// First-class function: `Fn[Int, Str]` means `(Int) -> Str` (params…, ret last).
    /// Stored as `Fn { params, ret }` in AST.
    Fn {
        params: Vec<Type>,
        ret: Box<Type>,
    },
    /// Type parameter (`T` inside `fn id[T]…`).
    Var { name: String },
    /// Named type, optionally applied: `Point`, `Box[Int]`.
    Named { name: String, args: Vec<Type> },
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Stmt {
    Let { name: String, value: Expr },
    Assign { name: String, value: Expr },
    If {
        cond: Expr,
        then_body: Vec<Stmt>,
        else_body: Vec<Stmt>,
    },
    While { cond: Expr, body: Vec<Stmt> },
    /// `for x in iter { ... }` — iter is `List[T]` (incl. `range`).
    For {
        name: String,
        iter: Expr,
        body: Vec<Stmt>,
    },
    Match {
        scrutinee: Expr,
        arms: Vec<MatchArm>,
    },
    /// Early return from the current function.
    Return { value: Expr },
    Expr { expr: Expr },
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct MatchArm {
    pub pattern: Pattern,
    pub body: Vec<Stmt>,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Pattern {
    Wild,
    Int { value: i64 },
    Bool { value: bool },
    Str { value: String },
    /// Bind a name (`n` in `Some(n)`).
    Bind { name: String },
    /// Constructor / variant: `None`, `Some(x)`, `Ok(v)`, `Err(e)`.
    Ctor { name: String, args: Vec<Pattern> },
    /// Record pattern: `Point { x: 1, y: _ }`.
    Record {
        name: String,
        fields: Vec<FieldPattern>,
    },
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct FieldPattern {
    pub name: String,
    pub pattern: Pattern,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum BinOp {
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
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case")]
pub enum Expr {
    Str { value: String },
    Int { value: i64 },
    /// `f64` payload as bits for `Eq` on the AST.
    Float { bits: u64 },
    Bool { value: bool },
    Name { name: String },
    List { elems: Vec<Expr> },
    /// Type ascription: `([]: List[Int])`, `(1.5: Float)`.
    Ascribe { expr: Box<Expr>, ty: Type },
    RecordLit {
        name: String,
        /// Optional explicit type args: `Box[Int] { value: 1 }`
        #[serde(default)]
        type_args: Vec<Type>,
        fields: Vec<FieldInit>,
    },
    Field {
        object: Box<Expr>,
        field: String,
    },
    Index {
        base: Box<Expr>,
        index: Box<Expr>,
    },
    Call {
        callee: String,
        #[serde(default)]
        type_args: Vec<Type>,
        args: Vec<Expr>,
    },
    /// Call a first-class function value: `f(args)` when `f` is local/closure.
    CallValue {
        callee: Box<Expr>,
        args: Vec<Expr>,
    },
    /// `obj.method(args)` → looks up `Type.method` with `obj` as first arg.
    MethodCall {
        object: Box<Expr>,
        method: String,
        args: Vec<Expr>,
    },
    /// `spawn foo(args)` → `Task[ret]`
    Spawn {
        callee: String,
        #[serde(default)]
        type_args: Vec<Type>,
        args: Vec<Expr>,
    },
    /// `await task_expr`
    Await { inner: Box<Expr> },
    /// `|a, b| expr` or `|a| { stmts; expr }` (body is expr; block via last value).
    Closure {
        params: Vec<String>,
        body: Box<Expr>,
    },
    /// `expr?` — unwrap `Ok` or early-return `Err` (fn must return Result).
    Try { inner: Box<Expr> },
    Binary {
        op: BinOp,
        left: Box<Expr>,
        right: Box<Expr>,
    },
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
pub struct FieldInit {
    pub name: String,
    pub value: Expr,
}
