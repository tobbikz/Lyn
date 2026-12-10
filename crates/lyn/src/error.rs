use serde::Serialize;
use thiserror::Error;

pub type Result<T> = std::result::Result<T, Error>;

#[derive(Debug, Error, Clone, PartialEq, Eq)]
pub enum Error {
    #[error("lex error at {offset}: {message}")]
    Lex { offset: usize, message: String },
    #[error("parse error at {offset}: {message}")]
    Parse { offset: usize, message: String },
    #[error("type error: {message}")]
    Check { message: String },
    #[error("compile error: {message}")]
    Compile { message: String },
    #[error("runtime error: {message}")]
    Runtime { message: String },
}

/// Machine-oriented diagnostic for agents / LSP.
#[derive(Debug, Clone, Serialize)]
pub struct Diagnostic {
    pub code: String,
    pub severity: &'static str,
    pub message: String,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub offset: Option<usize>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub hint: Option<String>,
}

impl Error {
    pub fn code(&self) -> &'static str {
        match self {
            Error::Lex { .. } => "E100",
            Error::Parse { .. } => "E200",
            Error::Check { message } => {
                if message.contains("needs effect") {
                    "E301"
                } else if message.contains("undefined function") {
                    "E302"
                } else if message.contains("undefined name")
                    || message.contains("assign to undefined")
                {
                    "E303"
                } else if message.contains("await") || message.contains("Task") {
                    "E304"
                } else if message.contains("type var") || message.contains("type param") {
                    "E305"
                } else {
                    "E300"
                }
            }
            Error::Compile { .. } => "E400",
            Error::Runtime { message } => {
                if message.contains("E502")
                    || message.contains("another OS thread")
                    || message.contains("shared heap")
                {
                    "E502"
                } else if message.contains("E503") || message.contains("@pre") || message.contains("@post")
                {
                    "E503"
                } else if message.contains("E504") || message.contains("fuel exhausted") {
                    "E504"
                } else if message.contains("E505") || message.contains("hard quota exhausted") {
                    "E505"
                } else if message.contains("E506") || message.contains("recursion limit") {
                    "E506"
                } else if message.contains("E507") || message.contains("sandbox denies") {
                    "E507"
                } else if message.contains("E508") || message.contains("constitution sealed") {
                    "E508"
                } else if message.contains("E509") || message.contains("entropy quota") {
                    "E509"
                } else if message.contains("E510") || message.contains("stagnation detected") {
                    "E510"
                } else if message.contains("E511") || message.contains("boundary schema") {
                    "E511"
                } else if message.contains("E540") {
                    "E540"
                } else if message.contains("E545") {
                    "E545"
                } else if message.contains("E546") {
                    "E546"
                } else if message.contains("E547") {
                    "E547"
                } else if message.contains("E513") || message.contains("integer overflow") {
                    "E513"
                } else if message.contains("nested SpawnFn") || message.contains("nested spawn") {
                    "E501"
                } else if message.contains("task") || message.contains("Task") {
                    "E501"
                } else {
                    "E500"
                }
            }
        }
    }

    pub fn offset(&self) -> Option<usize> {
        match self {
            Error::Lex { offset, .. } | Error::Parse { offset, .. } => Some(*offset),
            _ => None,
        }
    }

    pub fn hint(&self) -> Option<String> {
        match self {
            Error::Check { message } if message.contains("needs effect") => {
                Some("declare effects dense: `f main()>U/io,fs{…}` (alias `! io, fs`)".into())
            }
            Error::Check { message } if message.contains("duplicate binding") => {
                Some("dense `:=` binds once — rebind with `name = value`, or pick a fresh name".into())
            }
            Error::Check { message } if message.contains("undefined function") => {
                Some("check spelling, imports (`i math` → `math.fn`), or builtins".into())
            }
            Error::Check { message }
                if message.contains("undefined name") || message.contains("assign to undefined") =>
            {
                Some("bind with `n:=…` (or `let n = …`) / param / field in scope".into())
            }
            Error::Check { message }
                if message.contains("type mismatch")
                    || message.contains("requires Int")
                    || message.contains("expected") =>
            {
                Some("fix the types of operands / return; see diagnose `message` for details".into())
            }
            Error::Parse { message, .. } if message.contains("effect") => {
                Some("known effects: io, quantum, fs, net, async, tui, rea, stats, ml".into())
            }
            Error::Check { message } if message.contains("await expects Task") => {
                Some("use `spawn f()` then `~expr` / `await`".into())
            }
            Error::Check { message } if message.contains("None` needs a type arg") => {
                Some("write `None[I]` / `None[Int]`".into())
            }
            Error::Runtime { message }
                if message.contains("nested SpawnFn") || message.contains("nested spawn") =>
            {
                Some("VM workers cannot nest spawn; use eval/native or flatten to one spawn level".into())
            }
            Error::Runtime { message }
                if message.contains("E502") || message.contains("another OS thread") =>
            {
                Some("v0: TLS heap only — pass owned Values via await/channels; never share raw handles across OS threads".into())
            }
            Error::Runtime { message }
                if message.contains("E503") || message.contains("@pre") || message.contains("@post") =>
            {
                Some("fix `@pre{bool}` / `@post{bool}` (post may use `ret`); see docs/CONTRACTS.md".into())
            }
            Error::Runtime { message }
                if message.contains("E504") || message.contains("fuel") =>
            {
                Some("raise `@fuel{N}` or shrink the body; budget burns per statement".into())
            }
            Error::Runtime { message }
                if message.contains("E505") || message.contains("hard quota") =>
            {
                Some("raise `quota_set(n)` or clear with `quota_clear()`; burns per user fn call".into())
            }
            Error::Runtime { message }
                if message.contains("E506") || message.contains("recursion limit") =>
            {
                Some("raise `recursion_limit(n)` or clear; depth counts user frames".into())
            }
            Error::Runtime { message }
                if message.contains("E507") || message.contains("sandbox denies") =>
            {
                Some("declare effect on main or `sandbox_grant`; nested `sandbox_enter` strips caps".into())
            }
            Error::Runtime { message }
                if message.contains("E508") || message.contains("constitution sealed") =>
            {
                Some("set constitution keys before `constitution_seal()`".into())
            }
            Error::Runtime { message }
                if message.contains("E509") || message.contains("entropy quota") =>
            {
                Some("raise `entropy_set(n)` or `entropy_clear()`".into())
            }
            Error::Runtime { message }
                if message.contains("E510") || message.contains("stagnation") =>
            {
                Some("vary signals or `stagnation_clear()` / raise `stagnation_limit`".into())
            }
            Error::Runtime { message }
                if message.contains("E511") || message.contains("boundary schema") =>
            {
                Some("fix kind for `boundary_admit` or wrap with `foreign` then `verify_gate`".into())
            }
            Error::Runtime { message } if message.contains("E545") => {
                Some("sim cap ≤3 by default; LYN_QUANTUM_MAX_QUBITS∈{3,8,16,24}; see docs/QUANTUM.md".into())
            }
            Error::Runtime { message } if message.contains("E546") => {
                Some("use a live qubit id from qalloc; cnot/cx/cz need distinct control≠target".into())
            }
            Error::Runtime { message } if message.contains("E547") => {
                Some("clear `quantum_break_measure(0)` or continue without breakpoint".into())
            }
            Error::Compile { message }
                if message.contains("not in AOT")
                    || message.contains("not supported by the AOT backend")
                    || message.contains("closures/try/call-value") =>
            {
                // F-LANG-02 — agents need a stable E400 hint, not bare compile text.
                Some("AOT surface is narrow — use `--run` / `--vm` / `--native`, or drop the construct; see docs/CODEGEN.md".into())
            }
            Error::Compile { .. } => {
                Some("see compile `message`; compare backends via `lyn test … --parity` / docs/CODEGEN.md".into())
            }
            Error::Check { .. } => {
                Some("see diagnose `message`; fix types / names / effects".into())
            }
            Error::Runtime { .. } => {
                Some("see runtime `message`; compare --run / --vm / --native".into())
            }
            _ => None,
        }
    }

    pub fn to_diagnostic(&self) -> Diagnostic {
        Diagnostic {
            code: self.code().into(),
            severity: "error",
            message: self.to_string(),
            offset: self.offset(),
            hint: self.hint(),
        }
    }

    pub fn to_json(&self) -> String {
        serde_json::to_string_pretty(&self.to_diagnostic()).expect("diagnostic serializes")
    }
}

/// #23 — 1-based (line, col) for a byte offset into `source`.
pub fn line_col(source: &str, offset: usize) -> Option<(usize, usize)> {
    let offset = offset.min(source.len());
    let prefix = &source[..offset];
    let line = prefix.bytes().filter(|&b| b == b'\n').count() + 1;
    let line_start = prefix.rfind('\n').map(|p| p + 1).unwrap_or(0);
    let col = prefix.len() - line_start + 1;
    Some((line, col))
}

/// #23 — annotate Lex/Parse errors with the 1-based line:col position
/// derived from the source. Applied at the `parse()` chokepoint so every
/// surface (JSON envelope `message`, Display, LSP, `--diagnose`/`--agent`)
/// carries the position. Check/runtime errors (E300/E500) still lack
/// positions — AST span threading is tracked separately.
pub fn annotate_position(err: Error, source: &str) -> Error {
    let (offset, message) = match &err {
        Error::Lex { offset, message } => (*offset, message.clone()),
        Error::Parse { offset, message } => (*offset, message.clone()),
        _ => return err,
    };
    if message.contains("(line ") {
        return err; // idempotent
    }
    let positioned = match line_col(source, offset) {
        Some((line, col)) => format!("{message} (line {line}, col {col})"),
        None => message,
    };
    match err {
        Error::Lex { .. } => Error::Lex { offset, message: positioned },
        _ => Error::Parse { offset, message: positioned },
    }
}
