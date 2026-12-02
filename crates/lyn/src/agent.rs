//! Agent loop helpers: IR ↔ source, structured diagnostics, check+run report.
//!
//! This is the **language** agent contract — independent of app dogfood (Zap, etc.).

use serde::Serialize;
use serde_json::{json, Value as Json};

use crate::ast::{FnItem, Item, Module};
use crate::error::{Diagnostic, Error, Result};

/// Envelope version for agent IR transport (`{"lyn_ir": N, "module": ...}`).
pub const IR_SCHEMA_VERSION: u32 = 1;

#[derive(Debug, Serialize)]
pub struct AgentReport {
    pub ok: bool,
    pub diagnostics: Vec<Diagnostic>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub stdout: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub formatted: Option<String>,
}

/// Deserialize JSON IR → Module (AI edits IR, then pretty-prints).
/// Accepts bare Module JSON **or** envelope `{ "lyn_ir": 1, "module": {...} }`.
pub fn module_from_ir_json(json: &str) -> Result<Module> {
    let v: Json = serde_json::from_str(json).map_err(|e| Error::Parse {
        offset: 0,
        message: format!("invalid IR JSON: {e}"),
    })?;
    let module_json = if let Some(obj) = v.as_object() {
        if obj.contains_key("lyn_ir") {
            let ver = obj
                .get("lyn_ir")
                .and_then(|x| x.as_u64())
                .ok_or_else(|| Error::Parse {
                    offset: 0,
                    message: "IR envelope: lyn_ir must be an integer".into(),
                })?;
            if ver != IR_SCHEMA_VERSION as u64 {
                return Err(Error::Parse {
                    offset: 0,
                    message: format!(
                        "IR envelope: unsupported lyn_ir={ver} (want {IR_SCHEMA_VERSION})"
                    ),
                });
            }
            obj.get("module").cloned().ok_or_else(|| Error::Parse {
                offset: 0,
                message: "IR envelope: missing module".into(),
            })?
        } else {
            v
        }
    } else {
        v
    };
    serde_json::from_value(module_json).map_err(|e| Error::Parse {
        offset: 0,
        message: format!("invalid Module IR: {e}"),
    })
}

/// IR JSON → canonical Lyn source.
pub fn source_from_ir_json(json: &str) -> Result<String> {
    let module = module_from_ir_json(json)?;
    Ok(crate::format::format_module(&module))
}

/// Replace or append one `Item::Fn` inside an IR envelope / bare module JSON.
///
/// Agents patch a single function without rewriting the whole module.
/// `fn_json` is a serialized `FnItem` (same shape as IR `items[]` fn entries).
/// Returns a fresh envelope `{ "lyn_ir": N, "module": … }`.
pub fn apply_fn_ir(envelope_or_module_json: &str, fn_json: &str) -> Result<String> {
    let mut module = module_from_ir_json(envelope_or_module_json)?;
    let f: FnItem = serde_json::from_str(fn_json).map_err(|e| Error::Parse {
        offset: 0,
        message: format!("invalid FnItem IR: {e}"),
    })?;
    if let Some(slot) = module.items.iter_mut().find_map(|it| match it {
        Item::Fn(existing) if existing.name == f.name => Some(existing),
        _ => None,
    }) {
        *slot = f;
    } else {
        module.items.push(Item::Fn(f));
    }
    crate::check::check(&module)?;
    let envelope = json!({
        "lyn_ir": IR_SCHEMA_VERSION,
        "module": module,
    });
    Ok(serde_json::to_string_pretty(&envelope).expect("envelope serializes"))
}

/// Source → envelope IR for agents (`lyn_ir` + module). Prefer this over bare AST JSON.
pub fn to_ir_envelope_json(source: &str) -> Result<String> {
    let module = crate::parse::parse(source)?;
    let envelope = json!({
        "lyn_ir": IR_SCHEMA_VERSION,
        "module": module,
    });
    Ok(serde_json::to_string_pretty(&envelope).expect("envelope serializes"))
}

/// Diagnose source: parse + check; return diagnostics (empty if ok).
pub fn diagnose_source(source: &str) -> Vec<Diagnostic> {
    match crate::check::check_source(source) {
        Ok(_) => Vec::new(),
        Err(e) => vec![e.to_diagnostic()],
    }
}

/// Full agent pipeline on a string: diagnose; if ok, format + run.
pub fn agent_pipeline(source: &str) -> AgentReport {
    match crate::check::check_source(source) {
        Err(e) => AgentReport {
            ok: false,
            diagnostics: vec![e.to_diagnostic()],
            stdout: None,
            formatted: None,
        },
        Ok(module) => {
            let formatted = crate::format::format_module(&module);
            match crate::eval::run_to_string(&formatted) {
                Ok((_v, stdout)) => AgentReport {
                    ok: true,
                    diagnostics: Vec::new(),
                    stdout: Some(stdout),
                    formatted: Some(formatted),
                },
                Err(e) => AgentReport {
                    ok: false,
                    diagnostics: vec![e.to_diagnostic()],
                    stdout: None,
                    formatted: Some(formatted),
                },
            }
        }
    }
}

/// Pretty JSON for agents.
pub fn report_json(report: &AgentReport) -> String {
    serde_json::to_string_pretty(report).expect("report serializes")
}

/// Convenience: diagnostics as JSON array.
pub fn diagnostics_json(diags: &[Diagnostic]) -> String {
    serde_json::to_string_pretty(diags).unwrap_or_else(|_| "[]".into())
}

/// Validate that a Value looks like a Module IR (optional agent guard).
pub fn ir_looks_like_module(v: &Json) -> bool {
    if let Some(obj) = v.as_object() {
        if obj.contains_key("lyn_ir") {
            return obj
                .get("module")
                .map(ir_looks_like_module)
                .unwrap_or(false);
        }
        return obj.get("name").and_then(|n| n.as_str()).is_some()
            && obj.get("items").map(|i| i.is_array()).unwrap_or(false);
    }
    false
}

/// Agent-facing: diagnose must be actionable (stable code; hint required for E3xx/E5xx).
pub fn diagnose_actionable(source: &str) -> bool {
    let diags = diagnose_source(source);
    if diags.is_empty() {
        return true;
    }
    diags.iter().all(|d| {
        if d.code.is_empty() {
            return false;
        }
        // Lex/parse: offset is enough. Check/runtime: need a hint agents can apply.
        match d.code.as_str() {
            "E100" | "E200" => true,
            _ => d.hint.is_some(),
        }
    })
}
