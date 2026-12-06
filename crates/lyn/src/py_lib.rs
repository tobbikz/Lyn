//! F-ML-11 — call mature Python stdlibs (`json`, `math`) via process kit; no rewrite in Lyn.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::boundary;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::ffi_sandbox::run_capped;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

fn py_json_dumps_int(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Int(n)) = args.first() else {
        return Err(Error::Runtime {
            message: "py_json_dumps_int expects Int".into(),
        });
    };
    // Mature lib: json — not reimplemented in Lyn.
    let py = format!("import json; print(json.dumps({n}), end='')");
    let raw = run_capped("python3", &["-c", &py], 3000)?;
    Ok(boundary::foreign(Value::Str(raw)))
}

fn py_math_isqrt(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let Some(Value::Int(n)) = args.first() else {
        return Err(Error::Runtime {
            message: "py_math_isqrt expects Int".into(),
        });
    };
    if *n < 0 {
        return Err(Error::Runtime {
            message: "py_math_isqrt: domain error (n < 0)".into(),
        });
    }
    let py = format!("import math; print(math.isqrt({n}), end='')");
    let raw = run_capped("python3", &["-c", &py], 3000)?;
    let v: i64 = raw.trim().parse().map_err(|_| Error::Runtime {
        message: format!("py_math_isqrt: bad stdout {raw:?}"),
    })?;
    Ok(boundary::foreign(Value::Int(v)))
}

/// Register json + math HostCall kit (ADR 0005). Values enter TAINTED.
pub fn register_py_lib_kit() -> Result<()> {
    let builtins = vec![
        Builtin {
            name: "py_json_dumps_int",
            params: &[Type::Int],
            ret: Type::Epistemic {
                tag: EpistemicTag::Tainted,
                elem: Box::new(Type::Str),
            },
            effects: &[Effect::Io],
        },
        Builtin {
            name: "py_math_isqrt",
            params: &[Type::Int],
            ret: Type::Epistemic {
                tag: EpistemicTag::Tainted,
                elem: Box::new(Type::Int),
            },
            effects: &[Effect::Io],
        },
    ];
    let mut handlers = HashMap::new();
    handlers.insert("py_json_dumps_int".into(), py_json_dumps_int as HostHandler);
    handlers.insert("py_math_isqrt".into(), py_math_isqrt as HostHandler);
    register_kit(builtins, handlers)
}

pub fn py_lib_smoke_source() -> &'static str {
    r#"m py_lib_smoke
f main()>U/io{
  j:=py_json_dumps_int(7)
  assert(is_foreign(j))
  assert(epi_unwrap(verify_gate(j))=="7")
  r:=py_math_isqrt(9)
  assert(is_foreign(r))
  assert(epi_unwrap(verify_gate(r))==3)
  print("ok")
}
"#
}

pub fn smoke_py_lib() -> Result<()> {
    crate::host_kits::reset_kits();
    register_py_lib_kit()?;
    let src = py_lib_smoke_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "ok" {
        return Err(Error::Runtime {
            message: format!("py_lib smoke expected ok, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn json_and_math_stdlib_without_rewrite() {
        smoke_py_lib().expect("py_lib");
    }
}
