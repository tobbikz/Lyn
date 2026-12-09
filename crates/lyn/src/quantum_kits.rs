//! Quantum HostCall stubs + noise/QASM/Circ surface. Cloud kits are **TAINTED**.

use std::collections::HashMap;
use std::io::Write;

use crate::ast::{Effect, EpistemicTag, Type};
use crate::error::{Error, Result};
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

fn as_i64(v: &Value, ctx: &str) -> Result<i64> {
    match v {
        Value::Int(n) => Ok(*n),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Int"),
        }),
    }
}

fn as_f64(v: &Value, ctx: &str) -> Result<f64> {
    match v {
        Value::Float(f) => Ok(*f),
        Value::Int(n) => Ok(*n as f64),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Float"),
        }),
    }
}

fn as_str<'a>(v: &'a Value, ctx: &str) -> Result<&'a str> {
    match v {
        Value::Str(s) => Ok(s),
        _ => Err(Error::Runtime {
            message: format!("{ctx} expects Str"),
        }),
    }
}

fn cloud_stub(kit: &str, args: &[Value]) -> Result<Value> {
    let body = args
        .first()
        .and_then(|v| match v {
            Value::Str(s) => Some(s.as_str()),
            _ => None,
        })
        .unwrap_or("");
    Ok(wrap_tainted(format!(
        "{{\"ok\":false,\"kit\":{kit:?},\"reason\":\"no cloud QPU wired\",\"payload_len\":{},\"hint\":\"TAINTED stub — not hardware\"}}",
        body.len()
    )))
}

fn dispatch(name: &str, args: &[Value], _out: &mut dyn Write) -> Result<Value> {
    match name {
        "qpu_submit" | "ibm_quantum" | "aws_braket" | "azure_quantum" => cloud_stub(name, args),
        "vendor_sim" => {
            let backend = args
                .first()
                .and_then(|v| match v {
                    Value::Str(s) => Some(s.as_str()),
                    _ => None,
                })
                .unwrap_or("unknown");
            let circ = args
                .get(1)
                .and_then(|v| match v {
                    Value::Str(s) => Some(s.as_str()),
                    _ => None,
                })
                .unwrap_or("");
            Ok(wrap_tainted(format!(
                "{{\"ok\":false,\"kit\":\"vendor_sim\",\"backend\":{backend:?},\"circuit_len\":{},\"hint\":\"use py_call for Qiskit/Cirq; stub only\"}}",
                circ.len()
            )))
        }
        "quantum_noisy" => {
            let on = as_i64(args.first().unwrap_or(&Value::Int(0)), "quantum_noisy")?;
            let p = as_f64(args.get(1).unwrap_or(&Value::Float(0.01)), "quantum_noisy")?;
            crate::quantum::quantum_noisy(on, p)?;
            Ok(Value::Unit)
        }
        "depolarize" => {
            let q = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "depolarize expects (Qubit, Float)".into(),
            })?, "depolarize")?;
            let p = as_f64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "depolarize expects (Qubit, Float)".into(),
            })?, "depolarize")?;
            crate::quantum::depolarize(q, p)?;
            Ok(Value::Unit)
        }
        "amplitude_damp" => {
            let q = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "amplitude_damp expects (Qubit, Float)".into(),
            })?, "amplitude_damp")?;
            let g = as_f64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "amplitude_damp expects (Qubit, Float)".into(),
            })?, "amplitude_damp")?;
            crate::quantum::amplitude_damp(q, g)?;
            Ok(Value::Unit)
        }
        "phase_damp" => {
            let q = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "phase_damp expects (Qubit, Float)".into(),
            })?, "phase_damp")?;
            let l = as_f64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "phase_damp expects (Qubit, Float)".into(),
            })?, "phase_damp")?;
            crate::quantum::phase_damp(q, l)?;
            Ok(Value::Unit)
        }
        "quantum_width" => Ok(Value::Int(crate::quantum::quantum_width())),
        "quantum_circ" => Ok(Value::Str(crate::quantum::circ_json())),
        "quantum_qasm" | "quantum_qasm_emit" => Ok(Value::Str(crate::quantum::qasm_emit())),
        "quantum_qasm_ingest" => {
            let src = as_str(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_qasm_ingest expects Str".into(),
            })?, "quantum_qasm_ingest")?;
            crate::quantum::qasm_ingest(src)?;
            Ok(Value::Unit)
        }
        "qubit" => {
            let id = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "qubit expects Int".into(),
            })?, "qubit")?;
            if id < 0 || id >= crate::quantum::qubit_count() {
                return Err(Error::Runtime {
                    message: format!("E546: qubit id {id} out of range"),
                });
            }
            Ok(Value::Int(id))
        }
        "quantum_spam" => {
            let p = as_f64(args.first().unwrap_or(&Value::Float(0.0)), "quantum_spam")?;
            crate::quantum::quantum_spam(p)?;
            Ok(Value::Unit)
        }
        "quantum_t1_t2" => {
            let t1 = as_f64(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_t1_t2 expects (Float, Float)".into(),
            })?, "quantum_t1_t2")?;
            let t2 = as_f64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "quantum_t1_t2 expects (Float, Float)".into(),
            })?, "quantum_t1_t2")?;
            crate::quantum::quantum_t1_t2(t1, t2)?;
            Ok(Value::Unit)
        }
        "quantum_idle" => {
            let q = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_idle expects (Qubit, Float)".into(),
            })?, "quantum_idle")?;
            let dt = as_f64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "quantum_idle expects (Qubit, Float)".into(),
            })?, "quantum_idle")?;
            crate::quantum::quantum_idle(q, dt)?;
            Ok(Value::Unit)
        }
        "syndrome_zz" => {
            let a = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "syndrome_zz expects (Qubit, Qubit)".into(),
            })?, "syndrome_zz")?;
            let b = as_i64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "syndrome_zz expects (Qubit, Qubit)".into(),
            })?, "syndrome_zz")?;
            Ok(Value::Int(crate::quantum::syndrome_zz(a, b)?))
        }
        "quantum_optimize" => Ok(Value::Int(crate::quantum::quantum_optimize()?)),
        "quantum_route" => {
            let a = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_route expects (Qubit, Qubit)".into(),
            })?, "quantum_route")?;
            let b = as_i64(args.get(1).ok_or_else(|| Error::Runtime {
                message: "quantum_route expects (Qubit, Qubit)".into(),
            })?, "quantum_route")?;
            Ok(Value::Str(crate::quantum::quantum_route(a, b)?))
        }
        "quantum_coupling" => {
            let empty = Value::Str(String::new());
            let spec = as_str(args.first().unwrap_or(&empty), "quantum_coupling")?;
            crate::quantum::quantum_coupling(spec)?;
            Ok(Value::Unit)
        }
        "quantum_coupling_get" => Ok(Value::Str(crate::quantum::quantum_coupling_json())),
        "quantum_cost" => Ok(Value::Str(crate::quantum::quantum_cost())),
        "quantum_job_save" => {
            let default = Value::Str("job".into());
            let id = as_str(args.first().unwrap_or(&default), "quantum_job_save")?;
            Ok(Value::Str(crate::quantum::quantum_job_save(id)))
        }
        "quantum_job_status" => {
            let default = Value::Str("job".into());
            let id = as_str(args.first().unwrap_or(&default), "quantum_job_status")?;
            Ok(Value::Str(crate::quantum::quantum_job_status(id)))
        }
        "quantum_job_replay" => Ok(Value::Str(crate::quantum::quantum_job_replay()?)),
        "quantum_schedule" => Ok(Value::Str(crate::quantum::quantum_schedule())),
        "quantum_commute_optimize" => {
            Ok(Value::Int(crate::quantum::quantum_commute_optimize()?))
        }
        "quantum_basis_native" => Ok(Value::Str(crate::quantum::quantum_basis_native())),
        "vqe_qaoa" => {
            let owned = match args.first() {
                Some(Value::Str(s)) => s.clone(),
                _ => "{}".into(),
            };
            Ok(wrap_tainted(format!(
                "{{\"ok\":false,\"kit\":\"vqe_qaoa\",\"payload_len\":{},\"hint\":\"polyglot first — py_call Qiskit/Pennylane; TAINTED stub\"}}",
                owned.len()
            )))
        }
        "aer_sim" => {
            let owned = match args.first() {
                Some(Value::Str(s)) => s.clone(),
                _ => "{}".into(),
            };
            Ok(wrap_tainted(format!(
                "{{\"ok\":false,\"kit\":\"aer_sim\",\"payload_len\":{},\"hint\":\"deepen via py_call qiskit_aer; TAINTED stub\"}}",
                owned.len()
            )))
        }
        "quantum_break_measure" => {
            let on = as_i64(args.first().unwrap_or(&Value::Int(0)), "quantum_break_measure")?;
            crate::quantum::quantum_break_measure(on)?;
            Ok(Value::Unit)
        }
        "quantum_reset_qubit" => {
            let q = as_i64(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_reset_qubit expects Qubit".into(),
            })?, "quantum_reset_qubit")?;
            crate::quantum::quantum_reset_qubit(q)?;
            Ok(Value::Unit)
        }
        "quantum_tenant_enter" => {
            let name = as_str(args.first().ok_or_else(|| Error::Runtime {
                message: "quantum_tenant_enter expects Str".into(),
            })?, "quantum_tenant_enter")?;
            crate::quantum::quantum_tenant_enter(name)?;
            Ok(Value::Unit)
        }
        "quantum_tenant_leave" => {
            crate::quantum::quantum_tenant_leave()?;
            Ok(Value::Unit)
        }
        "surface_code_stub" => {
            let d = as_i64(args.first().unwrap_or(&Value::Int(3)), "surface_code_stub")?;
            Ok(Value::Str(crate::quantum::surface_code_stub(d)))
        }
        "shor9_stub" => Ok(Value::Str(crate::quantum::shor9_stub())),
        "quantum_qiskit_json" => Ok(Value::Str(crate::quantum::quantum_qiskit_json())),
        "quantum_svg" => Ok(Value::Str(crate::quantum::quantum_svg())),
        other => Err(Error::Runtime {
            message: format!("quantum kit: unknown `{other}`"),
        }),
    }
}

/// Register QPU/vendor stubs + noise/QASM/Circ (idempotent).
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
        Builtin {
            name: "ibm_quantum",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum, Effect::Net],
        },
        Builtin {
            name: "aws_braket",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum, Effect::Net],
        },
        Builtin {
            name: "azure_quantum",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum, Effect::Net],
        },
        Builtin {
            name: "quantum_noisy",
            params: &[Type::Int, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "depolarize",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "amplitude_damp",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "phase_damp",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_width",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_circ",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_qasm",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_qasm_emit",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_qasm_ingest",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "qubit",
            params: &[Type::Int],
            ret: Type::Qubit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_spam",
            params: &[Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_t1_t2",
            params: &[Type::Float, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_idle",
            params: &[Type::Qubit, Type::Float],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "syndrome_zz",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_optimize",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_route",
            params: &[Type::Qubit, Type::Qubit],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_coupling",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_coupling_get",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_cost",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_job_save",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_job_status",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_job_replay",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_schedule",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_commute_optimize",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_basis_native",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "vqe_qaoa",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "aer_sim",
            params: &[Type::Str],
            ret: tainted_ret(),
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_break_measure",
            params: &[Type::Int],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_reset_qubit",
            params: &[Type::Qubit],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_tenant_enter",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_tenant_leave",
            params: &[],
            ret: Type::Unit,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "surface_code_stub",
            params: &[Type::Int],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "shor9_stub",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_qiskit_json",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Quantum],
        },
        Builtin {
            name: "quantum_svg",
            params: &[],
            ret: Type::Str,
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
    let v = dispatch("ibm_quantum", &[Value::Str("{}".into())], &mut sink)?;
    match v {
        Value::Epistemic {
            tag: EpistemicTag::Tainted,
            ..
        } => Ok(()),
        other => Err(Error::Runtime {
            message: format!("quantum kit smoke: expected Tainted, got {other}"),
        }),
    }
}
