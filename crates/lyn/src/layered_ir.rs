//! F-HF-20 — multilevel IR (agent → tensor/logic → cpu), MLIR-shaped layers.

use crate::error::{Error, Result};

/// Wrap dense source as layered IR JSON (not full MLIR dialect — honest subset).
pub fn to_layered_ir_json(source: &str) -> Result<String> {
    let module = crate::parse(source)?;
    crate::check::check(&module)?;
    let envelope = serde_json::json!({
        "lyn_ir": crate::IR_SCHEMA_VERSION,
        "module": module,
    });
    let src_l = source.to_ascii_lowercase();
    let mut tensor_ops = Vec::new();
    for op in [
        "tensor(",
        "tensor_",
        "td_",
        "tensor_fused_add",
        "jvp",
        "grad",
    ] {
        if src_l.contains(op) {
            tensor_ops.push(op.trim_end_matches('('));
        }
    }
    let has_logic = src_l.contains("assert(")
        || src_l.contains("ns_")
        || src_l.contains("intent");
    let mut quantum_ops = Vec::new();
    for op in [
        "qalloc",
        "cnot",
        "cx(",
        "measure",
        "quantum_",
        "h(",
        "rx(",
        "ry(",
        "rz(",
        "toffoli",
        "depolarize",
    ] {
        if src_l.contains(op) {
            quantum_ops.push(op.trim_end_matches('('));
        }
    }
    let has_quantum = !quantum_ops.is_empty() || src_l.contains("/quantum") || src_l.contains("! quantum");
    let layers = serde_json::json!([
        {
            "level": "agent",
            "kind": "lyn_ir",
            "schema": crate::IR_SCHEMA_VERSION,
            "has_intent": src_l.contains("intent"),
        },
        {
            "level": "tensor",
            "ops": tensor_ops,
            "logic_bridge": has_logic,
        },
        {
            "level": "quantum",
            "dialect": "lyn.quantum",
            "ops": quantum_ops,
            "present": has_quantum,
            "note": "inventory #82 — dialect tags only; not full MLIR",
        },
        {
            "level": "cpu",
            "backends": ["eval", "vm", "native"],
            "device": "cpu",
        }
    ]);
    Ok(serde_json::to_string_pretty(&serde_json::json!({
        "lyn_layered_ir": 1,
        "mlir_shaped": true,
        "note": "F-HF-20 subset — full MLIR dialects later",
        "layers": layers,
        "payload": envelope,
    }))
    .map_err(|e| Error::Runtime {
        message: format!("layered_ir: {e}"),
    })?)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn layers_agent_tensor_cpu() {
        let src = "m L\nf main()>U/io{assert(td_len(td_zeros(2))==2) print(\"x\")}\n";
        let j = to_layered_ir_json(src).unwrap();
        assert!(j.contains("lyn_layered_ir"));
        assert!(j.contains("\"agent\""));
        assert!(j.contains("\"tensor\""));
        assert!(j.contains("\"cpu\""));
        assert!(j.contains("td_"));
    }

    #[test]
    fn quantum_dialect_layer() {
        let src = "m Q\nf main()>U/io,quantum{quantum_reset() q:=qalloc() h(q) print(\"ok\")}\n";
        let j = to_layered_ir_json(src).unwrap();
        assert!(j.contains("\"quantum\""));
        assert!(j.contains("lyn.quantum"));
        assert!(j.contains("qalloc") || j.contains("\"present\": true"));
    }
}
