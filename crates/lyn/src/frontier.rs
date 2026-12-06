//! F-TL-21 — real foreign process frontier: Python child via `run_capped` (TAINTED).

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::boundary;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::ffi_sandbox::run_capped;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

/// Real OS process frontier: `python3 -c 'print(a+b)'` → TAINTED Int.
fn py_process_add(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Int(a)), Some(Value::Int(b))) = (args.first(), args.get(1)) else {
        return Err(Error::Runtime {
            message: "py_process_add expects (Int, Int)".into(),
        });
    };
    let py = format!("print({a}+{b})");
    let raw = run_capped("python3", &["-c", &py], 3000)?;
    let n: i64 = raw.trim().parse().map_err(|_| Error::Runtime {
        message: format!("py_process_add: bad stdout {raw:?}"),
    })?;
    Ok(boundary::foreign(Value::Int(n)))
}

/// Register process-backed Python add kit (ADR 0005). Distinct from in-process `oracle_add`.
pub fn register_py_process_kit() -> Result<()> {
    let builtins = vec![Builtin {
        name: "py_process_add",
        params: &[Type::Int, Type::Int],
        ret: Type::Epistemic {
            tag: EpistemicTag::Tainted,
            elem: Box::new(Type::Int),
        },
        effects: &[Effect::Io],
    }];
    let mut handlers = HashMap::new();
    let h: HostHandler = py_process_add;
    handlers.insert("py_process_add".into(), h);
    register_kit(builtins, handlers)
}

/// Dense program: native add ≡ real Python child after verify_gate.
pub fn frontier_equivalence_source() -> &'static str {
    r#"m frontier_py
f add(a:I,b:I)>I@fuel{32}{^(a+b)}
f main()>U/io{
  n:=add(2,3)
  f:=py_process_add(2,3)
  assert(is_foreign(f))
  v:=verify_gate(f)
  assert(epi_unwrap(v)==n)
  print(str_int(n))
}
"#
}

/// Smoke used by CLI / tests.
pub fn smoke_py_frontier() -> Result<()> {
    crate::host_kits::reset_kits();
    register_py_process_kit()?;
    let src = frontier_equivalence_source();
    crate::check_source(src)?;
    let out = crate::run_to_string(src)?.1;
    if out.trim() != "5" {
        return Err(Error::Runtime {
            message: format!("frontier smoke expected 5, got {out:?}"),
        });
    }
    crate::host_kits::reset_kits();
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn real_python_process_matches_native() {
        smoke_py_frontier().expect("frontier");
    }
}
