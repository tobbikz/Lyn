//! F-PL-13 — H9 LLM-agnostic wire gate (not Cursor / not any one IDE).
//!
//! Any model harness that can emit JSON (or constrained-decode GBNF) uses the
//! same surface: prompt + grammar/schema + `lyn harness` check. Vendor = none.

use crate::error::{Error, Result};
use crate::harness::gate_inbox;

/// Vendor-neutral system fragment: wire outbox only.
pub fn system_prompt() -> &'static str {
    r#"You are a Lyn wire peer. Your outbox MUST be a single compact JSON object:
{"li":1,"k":"<kind>","c":1.0,"r":"I"|"S","b":"<body>","f":<fuel>}
or a lyn_ir envelope. No markdown, no prose, no code fences. If unsure, emit
{"li":1,"k":"error","c":1,"r":"S","b":"E542:need-kind","f":4}.
Humans may speak natural language; machine↔machine is Lyn wire only."#
}

/// GBNF for compact lyn_intent (constrained decode — llama.cpp / etc.).
pub fn intent_gbnf() -> &'static str {
    r###"# Lyn compact lyn_intent (F-PL-13 H9) — LLM-agnostic constrained decode
root ::= intent
intent ::= "{" ws li-key ws ":" ws "1" ws "," ws k-key ws ":" ws string ws "," ws c-key ws ":" ws number ws "," ws r-key ws ":" ws reply ws "," ws b-key ws ":" ws string ws "," ws f-key ws ":" ws int ws "}"
li-key ::= "\"li\""
k-key ::= "\"k\""
c-key ::= "\"c\""
r-key ::= "\"r\""
b-key ::= "\"b\""
f-key ::= "\"f\""
reply ::= "\"I\"" | "\"S\"" | "\"B\"" | "\"U\""
string ::= "\"" chars "\""
chars ::= char*
char ::= [^"\\] | "\\" ["\\/bfnrt]
number ::= "0" | "1" | "0." digits | "1." digits | "0.9" | "1.0"
int ::= "0" | [1-9] [0-9]{0,4}
digits ::= [0-9]+
ws ::= [ \t\n]*
"###
}

/// JSON Schema (draft-ish) for tool/response_format adapters — still vendor-neutral.
pub fn intent_json_schema() -> String {
    serde_json::to_string(&serde_json::json!({
        "$schema": "https://json-schema.org/draft/2020-12/schema",
        "title": "lyn_intent_compact",
        "type": "object",
        "additionalProperties": false,
        "required": ["li", "k", "c", "r", "b", "f"],
        "properties": {
            "li": { "const": 1 },
            "k": { "type": "string", "minLength": 1, "maxLength": 64 },
            "c": { "type": "number", "minimum": 0, "maximum": 1 },
            "r": { "type": "string", "enum": ["I", "S", "B", "U"] },
            "b": { "type": "string" },
            "f": { "type": "integer", "minimum": 0, "maximum": 65535 }
        }
    }))
    .unwrap_or_else(|_| "{}".into())
}

pub fn pack_json() -> String {
    serde_json::to_string(&serde_json::json!({
        "lyn_llm_gate": 1,
        "id": "F-PL-13",
        "vendor": "none",
        "note": "Not Cursor-specific — any LLM harness",
        "check": "lyn llm-gate check <file|->",
        "harness": "lyn harness <file>",
        "artifacts": ["prompt", "gbnf", "schema"]
    }))
    .unwrap_or_else(|_| "{}".into())
}

pub fn check_raw(raw: &str) -> Result<String> {
    gate_inbox(raw)
}

/// Pull assistant text from common LLM envelopes (OpenAI / Anthropic-ish / bare).
/// Vendor-neutral: we only know JSON shapes, not SDKs.
pub fn extract_openai_content(raw: &str) -> Result<String> {
    let v: serde_json::Value = serde_json::from_str(raw.trim()).map_err(|_| Error::Runtime {
        message: "E540: openai-check — need JSON completion or {content}".into(),
    })?;
    if let Some(c) = v.get("content").and_then(|x| x.as_str()) {
        return Ok(c.to_string());
    }
    // Anthropic Messages API: content[0].text
    if let Some(c) = v.pointer("/content/0/text").and_then(|x| x.as_str()) {
        return Ok(c.to_string());
    }
    if let Some(c) = v
        .pointer("/choices/0/message/content")
        .and_then(|x| x.as_str())
    {
        return Ok(c.to_string());
    }
    Err(Error::Runtime {
        message: "E540: openai-check — missing assistant content (OpenAI/Anthropic/bare)".into(),
    })
}

/// Gate the assistant message inside an OpenAI-shaped response (H9 adapter).
pub fn check_openai_completion(raw: &str) -> Result<String> {
    let content = extract_openai_content(raw)?;
    gate_inbox(&content)
}

pub fn smoke() -> Result<()> {
    let _ = system_prompt();
    let g = intent_gbnf();
    if !g.contains("li-key") {
        return Err(Error::Runtime {
            message: "llm-gate gbnf missing li-key".into(),
        });
    }
    let schema = intent_json_schema();
    if !schema.contains("lyn_intent_compact") {
        return Err(Error::Runtime {
            message: "llm-gate schema missing title".into(),
        });
    }
    let ok = check_raw(r#"{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}"#)?;
    if !(ok.contains("chat.ping") || ok.contains("\"k\"")) {
        return Err(Error::Runtime {
            message: format!("llm-gate check unexpected: {ok}"),
        });
    }
    let err = check_raw("Sure, here is a prose answer.");
    if err.is_ok() {
        return Err(Error::Runtime {
            message: "llm-gate must reject markdown".into(),
        });
    }
    let oa = r#"{"choices":[{"message":{"role":"assistant","content":"{\"li\":1,\"k\":\"chat.ping\",\"c\":1,\"r\":\"I\",\"b\":\"{}\",\"f\":8}"}}]}"#;
    let gated = check_openai_completion(oa)?;
    if !gated.contains("chat.ping") {
        return Err(Error::Runtime {
            message: format!("openai-check unexpected: {gated}"),
        });
    }
    let bad = r#"{"choices":[{"message":{"role":"assistant","content":"Sure, here is 15"}}]}"#;
    if check_openai_completion(bad).is_ok() {
        return Err(Error::Runtime {
            message: "openai-check must reject prose content".into(),
        });
    }
    let anth = r#"{"content":[{"type":"text","text":"{\"li\":1,\"k\":\"chat.ping\",\"c\":1,\"r\":\"I\",\"b\":\"{}\",\"f\":8}"}]}"#;
    let g2 = check_openai_completion(anth)?;
    if !g2.contains("chat.ping") {
        return Err(Error::Runtime {
            message: format!("anthropic-shape check unexpected: {g2}"),
        });
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn llm_gate_smoke_unit() {
        smoke().expect("llm-gate");
    }
}
