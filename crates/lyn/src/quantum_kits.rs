//! Quantum HostCall stubs — QPU / vendor sim. Outputs are **TAINTED** until verify_gate.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::error::Result;
use crate::eval::Value;
use crate::host_kits::{register_kit, HostHandler};
use crate::stdlib::Builtin;

fn wrap_tainted(s: String) -> Value {
    Value::Epistemic {
        tag: EpistemicTag::Tainted,
        value: Box::new(Value::Str(s)),
    }
}

fn tainted_ret() -> Type {
    Type::Epistemic {
        tag: EpistemicTag::Tainted,
        elem: Box::new(Type::Str),
    }
}

fn qpu_submit(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let body = match args.first() {
        Some(Value::Str(s)) => s.as_str(),
        _ => "",
    };
    Ok(wrap_tainted(format!(
        "{{\"ok\":false,\"kit\":\"qpu_submit\",\"reason\":\"no cloud QPU wired\",\"circuit_len\":{},\"hint\":\"HostCall stub — not hardware\"}}",
        body.len()
    )))
}

fn vendor_sim(_name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    let backend = match args.first() {
        Some(Value::Str(s)) => s.as_str(),
        _ => "unknown",
    };
    let circ = match args.get(1) {
        Some(Value::Str(s)) => s.as_str(),
        _ => "",
    };
    Ok(wrap_tainted(format!(
        "{{\"ok\":false,\"kit\":\"vendor_sim\",\"backend\":{backend:?},\"circuit_len\":{},\"hint\":\"use py_call for Qiskit/Cirq; stub only\"}}",
        circ.len()
    )))
}

fn dispatch(name: &str, args: &[Value], out: &mut dyn Write) -> Result<Value> {
    match name {
        "qpu_submit" => qpu_submit(name, args, out),
        "vendor_sim" => vendor_sim(name, args, out),
        other => Err(crate::error::Error::Runtime {
            message: format!("quantum kit: unknown `{other}`"),
        }),
    }
}

/// Register QPU/vendor stubs (idempotent).
pub fn register_quantum_kits() -> Result<()> {
    let builtins = vec![
        Builtin {
            name: "qpu_submit",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum, Effect::Net],
        },
        Builtin {
            name: "vendor_sim",
            params: &[Type::Str, Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum],
        },
    ];
    let handler: HostHandler = dispatch;
    let mut handlers: HashMap<String, HostHandler> = HashMap::new();
    for b in &builtins {
        handlers.insert(b.name.to_string(), handler);
    }
    register_kit(builtins, handlers)
}

pub fn smoke_quantum_kits() -> Result<()> {
    register_quantum_kits()?;
    let mut sink = Vec::new();
    let v = qpu_submit("qpu_submit", &[Value::Str("{}".into())], &mut sink)?;
    match v {
        Value::Epistemic {
            tag: EpistemicTag::Tainted,
            ..
        } => Ok(()),
        other => Err(crate::error::Error::Runtime {
            message: format!("quantum kit smoke: expected Tainted, got {other}"),
        }),
    }
}
