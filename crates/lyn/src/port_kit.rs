//! F-TL-09 S2 — gradual foreign wrap: HostCall kit frontier + native migration.
//!
//! A foreign `add` is exposed as `oracle_add` (returns TAINTED). Callers migrate
//! fn-by-fn to native Lyn `add` and prove equivalence after `verify_gate`.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::boundary;
use crate::error::{Error, Result};
use crate::eval::Value;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

fn oracle_add(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let (Some(Value::Int(a)), Some(Value::Int(b))) = (args.first(), args.get(1)) else {
        return Err(Error::Runtime {
            message: "oracle_add expects (Int, Int)".into(),
        });
    };
    // Foreign frontier: values enter TAINTED (F-HF-25).
    Ok(boundary::foreign(Value::Int(a.saturating_add(*b))))
}

/// Register the port-oracle HostCall kit (ADR 0005). Idempotent per name.
pub fn register_oracle_kit() -> Result<()> {
    let builtins = vec![Builtin {
        name: "oracle_add",
        params: &[Type::Int, Type::Int],
        ret: Type::Epistemic {
            tag: EpistemicTag::Tainted,
            elem: Box::new(Type::Int),
        },
        effects: &[Effect::Io],
    }];
    let mut handlers = HashMap::new();
    let h: HostHandler = oracle_add;
    handlers.insert("oracle_add".into(), h);
    register_kit(builtins, handlers)
}

/// Dense Lyn program that compares native `add` vs foreign `oracle_add`.
pub fn equivalence_source() -> &'static str {
    r#"m port_wrap
f add(a:I,b:I)>I@fuel{32}{^(a+b)}
f main()>U/io{
  n:=add(2,3)
  f:=oracle_add(2,3)
  assert(is_foreign(f))
  v:=verify_gate(f)
  assert(epi_unwrap(v)==n)
  print(str_int(n))
}
"#
}
