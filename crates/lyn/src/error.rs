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
                Some("known effects: io, quantum, fs, net, async, tui, rea".into())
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
