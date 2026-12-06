//! F-TL-15 S9 — INTENT-only harness gate: inbox JSON → outbox wire; reject markdown.

use serde_json::Value as Json;

use crate::error::{Error, Result};

/// Process a blind inbox: only `lyn_intent` / `lyn_ir` envelopes.
/// Markdown / prose → E540. Valid intent → re-emitted wire JSON (outbox).
pub fn gate_inbox(raw: &str) -> Result<String> {
    let trimmed = raw.trim();
    if trimmed.is_empty() {
        return Err(Error::Runtime {
            message: "E540: harness reject — empty inbox".into(),
        });
    }

    if looks_like_markdown(trimmed) {
        return Err(Error::Runtime {
            message: "E540: harness reject — markdown/prose is not a wire reply".into(),
        });
    }

    let v: Json = serde_json::from_str(trimmed).map_err(|_| Error::Runtime {
        message: "E540: harness reject — inbox must be lyn_intent/lyn_ir JSON".into(),
    })?;
    let obj = v.as_object().ok_or_else(|| Error::Runtime {
        message: "E540: harness reject — expected JSON object".into(),
    })?;

    if obj.contains_key("lyn_intent") || obj.contains_key("li") {
        return gate_intent(trimmed);
    }
    if obj.contains_key("lyn_ir") {
        let module = crate::module_from_ir_json(trimmed)?;
        crate::check::check(&module)?;
        // Compact outbox (no pretty) — wire byte budget for agent↔agent.
        return Ok(serde_json::to_string(&serde_json::json!({
            "lyn_ir": crate::IR_SCHEMA_VERSION,
            "module": module,
            "harness": "ok",
        }))
        .expect("serialize"));
    }

    Err(Error::Runtime {
        message: "E540: harness reject — need lyn_intent/li or lyn_ir key".into(),
    })
}

fn gate_intent(wire: &str) -> Result<String> {
    let src = format!(
        "m harness_gate\nf main()>U/io{{\n  p:=intent_parse({wire:?})\n  ok:=intent_ok(p)\n  ?(ok){{print(intent_wire(p))}}:{{print(\"E540-bad-intent\")}}\n}}\n"
    );
    let out = crate::run_to_string(&src)
        .map_err(|e| Error::Runtime {
            message: format!("E540: harness intent eval: {e}"),
        })?
        .1;
    let line = out.lines().next().unwrap_or("").trim();
    if line.starts_with("E540") || line.is_empty() {
        return Err(Error::Runtime {
            message: "E540: harness reject — intent_ok failed".into(),
        });
    }
    // Prefer compact JSON outbox (intent_wire already compact; avoid pretty re-indent).
    if let Ok(v) = serde_json::from_str::<Json>(line) {
        Ok(serde_json::to_string(&v).unwrap_or_else(|_| line.to_string()))
    } else {
        Ok(line.to_string())
    }
}

fn looks_like_markdown(s: &str) -> bool {
    let lower = s.to_ascii_lowercase();
    if lower.contains("```")
        || lower.contains("here is")
        || lower.contains("sure,")
        || s.lines().any(|l| {
            let t = l.trim_start();
            t.starts_with("# ") || t.starts_with("## ")
        })
    {
        return true;
    }
    // Non-JSON prose: no leading `{`
    !s.trim_start().starts_with('{')
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_markdown_accepts_intent_json() {
        let err = gate_inbox("Sure, here is the answer: 15").unwrap_err();
        assert!(err.to_string().contains("E540"), "{err}");

        let inbox = r#"{"lyn_intent":1,"kind":"math.verify","confidence":0.9,"reply":"I","body":"[1,2]","fuel":32}"#;
        let out = gate_inbox(inbox).expect("intent ok");
        assert!(out.contains("\"li\":") || out.contains("lyn_intent"), "{out}");
        assert!(out.contains("math.verify"));

        let compact = r#"{"li":1,"k":"math.verify","c":0.9,"r":"I","b":"[1,2]","f":32}"#;
        let out2 = gate_inbox(compact).expect("compact intent ok");
        assert!(out2.contains("math.verify"));
        assert!(!out2.contains('\n'), "compact outbox");
    }

    #[test]
    fn accepts_lyn_ir_envelope() {
        let src = "m h\nf main()>I{^0}\n";
        let env = crate::to_ir_envelope_json(src).unwrap();
        let out = gate_inbox(&env).expect("ir ok");
        assert!(out.contains("lyn_ir"));
        assert!(out.contains("harness"));
    }
}
