//! Minimal LSP: initialize + textDocument/diagnostic via `check`.
//! Stdio JSON-RPC (Content-Length framing). Enough for agent/editor hooks.

use std::io::{self, BufRead, Write};

use serde_json::{json, Value};

use crate::check;

/// Run until stdin closes. Supports: initialize, initialized, shutdown, exit,
/// textDocument/didOpen, textDocument/didChange, textDocument/diagnostic.
pub fn run_stdio() -> io::Result<()> {
    let stdin = io::stdin();
    let mut stdin = stdin.lock();
    let mut stdout = io::stdout();
    let mut docs: std::collections::HashMap<String, String> = std::collections::HashMap::new();

    loop {
        let Some(msg) = read_message(&mut stdin)? else {
            break;
        };
        let method = msg.get("method").and_then(|m| m.as_str()).unwrap_or("");
        let id = msg.get("id").cloned();
        let params = msg.get("params").cloned().unwrap_or(json!({}));

        match method {
            "initialize" => {
                respond(
                    &mut stdout,
                    id,
                    json!({
                        "capabilities": {
                            "textDocumentSync": 1,
                            "diagnosticProvider": {
                                "interFileDependencies": false,
                                "workspaceDiagnostics": false
                            },
                            "completionProvider": { "triggerCharacters": [".", "("] },
                            "definitionProvider": true,
                            "hoverProvider": true
                        },
                        "serverInfo": { "name": "lync-lsp", "version": "0.1.0" }
                    }),
                )?;
            }
            "initialized" | "textDocument/didSave" => {}
            "shutdown" => {
                respond(&mut stdout, id, json!(null))?;
            }
            "exit" => break,
            "textDocument/didOpen" => {
                if let (Some(uri), Some(text)) = (
                    params.pointer("/textDocument/uri").and_then(|u| u.as_str()),
                    params
                        .pointer("/textDocument/text")
                        .and_then(|t| t.as_str()),
                ) {
                    docs.insert(uri.to_string(), text.to_string());
                    publish_diags(&mut stdout, uri, text)?;
                }
            }
            "textDocument/didChange" => {
                let uri = params
                    .pointer("/textDocument/uri")
                    .and_then(|u| u.as_str())
                    .map(str::to_string);
                let text = params
                    .pointer("/contentChanges/0/text")
                    .and_then(|t| t.as_str())
                    .map(str::to_string);
                if let (Some(uri), Some(text)) = (uri, text) {
                    docs.insert(uri.clone(), text.clone());
                    publish_diags(&mut stdout, &uri, &text)?;
                }
            }
            "textDocument/diagnostic" => {
                let uri = params
                    .pointer("/textDocument/uri")
                    .and_then(|u| u.as_str())
                    .unwrap_or("");
                let text = docs.get(uri).cloned().unwrap_or_default();
                let items = diagnostics_for(&text);
                respond(
                    &mut stdout,
                    id,
                    json!({ "kind": "full", "items": items }),
                )?;
            }
            "textDocument/completion" => {
                let uri = params
                    .pointer("/textDocument/uri")
                    .and_then(|u| u.as_str())
                    .unwrap_or("");
                let text = docs.get(uri).cloned().unwrap_or_default();
                respond(&mut stdout, id, json!(completions_for(&text)))?;
            }
            "textDocument/definition" => {
                let uri = params
                    .pointer("/textDocument/uri")
                    .and_then(|u| u.as_str())
                    .unwrap_or("");
                let text = docs.get(uri).cloned().unwrap_or_default();
                let pos = params.pointer("/position");
                let line = pos.and_then(|p| p.get("line")).and_then(|l| l.as_u64()).unwrap_or(0) as usize;
                let character = pos
                    .and_then(|p| p.get("character"))
                    .and_then(|c| c.as_u64())
                    .unwrap_or(0) as usize;
                respond(
                    &mut stdout,
                    id,
                    definition_for(uri, &text, line, character),
                )?;
            }
            "textDocument/hover" => {
                let uri = params
                    .pointer("/textDocument/uri")
                    .and_then(|u| u.as_str())
                    .unwrap_or("");
                let text = docs.get(uri).cloned().unwrap_or_default();
                let pos = params.pointer("/position");
                let line = pos.and_then(|p| p.get("line")).and_then(|l| l.as_u64()).unwrap_or(0) as usize;
                let character = pos
                    .and_then(|p| p.get("character"))
                    .and_then(|c| c.as_u64())
                    .unwrap_or(0) as usize;
                respond(&mut stdout, id, hover_for(&text, line, character))?;
            }
            "" if id.is_some() => {
                // ignore responses
            }
            _ => {
                if id.is_some() {
                    respond_err(
                        &mut stdout,
                        id,
                        -32601,
                        &format!("method not found: {method}"),
                    )?;
                }
            }
        }
    }
    Ok(())
}

fn diagnostics_for(source: &str) -> Vec<Value> {
    match check::check_source(source) {
        Ok(_) => Vec::new(),
        Err(e) => {
            let d = e.to_diagnostic();
            let line = offset_to_line(source, d.offset.unwrap_or(0));
            vec![json!({
                "range": {
                    "start": { "line": line, "character": 0 },
                    "end": { "line": line, "character": 120 }
                },
                "severity": 1,
                "code": d.code,
                "source": "lync",
                "message": d.message,
                "data": { "hint": d.hint }
            })]
        }
    }
}

fn offset_to_line(source: &str, offset: usize) -> u64 {
    let mut line = 0u64;
    let mut i = 0usize;
    for c in source.chars() {
        if i >= offset {
            break;
        }
        if c == '\n' {
            line += 1;
        }
        i += c.len_utf8();
    }
    line
}

fn word_at(source: &str, line: usize, character: usize) -> String {
    let Some(l) = source.lines().nth(line) else {
        return String::new();
    };
    let bytes: Vec<char> = l.chars().collect();
    if character >= bytes.len() {
        return String::new();
    }
    let mut s = character;
    while s > 0 && (bytes[s - 1].is_ascii_alphanumeric() || bytes[s - 1] == '_' || bytes[s - 1] == '.') {
        s -= 1;
    }
    let mut e = character;
    while e < bytes.len() && (bytes[e].is_ascii_alphanumeric() || bytes[e] == '_' || bytes[e] == '.') {
        e += 1;
    }
    bytes[s..e].iter().collect()
}

fn completions_for(source: &str) -> Value {
    let mut items = vec![
        json!({ "label": "print", "kind": 3, "detail": "builtin ! io" }),
        json!({ "label": "assert", "kind": 3 }),
        json!({ "label": "spawn", "kind": 14 }),
        json!({ "label": "await", "kind": 14 }),
        json!({ "label": "Some", "kind": 3, "detail": "Option[T]" }),
        json!({ "label": "None", "kind": 3, "detail": "None[T]" }),
        json!({ "label": "Ok", "kind": 3, "detail": "Result[T,E]" }),
        json!({ "label": "Err", "kind": 3 }),
        json!({ "label": "sleep_ms", "kind": 3, "detail": "! async" }),
    ];
    if let Ok(module) = crate::parse(source) {
        for item in &module.items {
            match item {
                crate::ast::Item::Fn(f) => {
                    items.push(json!({ "label": f.name, "kind": 3, "detail": "fn" }));
                }
                crate::ast::Item::Record(r) => {
                    items.push(json!({ "label": r.name, "kind": 22, "detail": "record" }));
                }
                crate::ast::Item::Enum(e) => {
                    items.push(json!({ "label": e.name, "kind": 22, "detail": "enum" }));
                }
                crate::ast::Item::Import { name } => {
                    items.push(json!({ "label": name, "kind": 9, "detail": "import" }));
                }
            }
        }
    }
    json!(items)
}

/// #453 — does a (trimmed) source line declare `bare`? Covers dense soft
/// keywords (`f x`, `r X`, `e X`, packed `f/x(...)`) and spaced forms
/// (`fn`, `record`, `enum`). Previously only `fn `/`record ` matched — Lyn
/// dense files declare with `f `, so definition always returned null.
fn decl_line_match(trimmed: &str, bare: &str) -> bool {
    for pre in ["f ", "fn ", "f/", "r ", "record ", "r/", "e ", "enum ", "e/"] {
        let Some(rest) = trimmed.strip_prefix(pre) else {
            continue;
        };
        let rest = rest.trim_start();
        if rest == bare
            || rest.starts_with(&format!("{bare}("))
            || rest.starts_with(&format!("{bare}<"))
            || rest.starts_with(&format!("{bare} "))
            || rest.starts_with(&format!("{bare}>"))
            || rest.starts_with(&format!("{bare}{{"))
        {
            return true;
        }
    }
    false
}

fn definition_for(uri: &str, source: &str, line: usize, character: usize) -> Value {
    let word = word_at(source, line, character);
    if word.is_empty() {
        return json!(null);
    }
    let bare = word.rsplit('.').next().unwrap_or(&word);
    for (i, l) in source.lines().enumerate() {
        let trimmed = l.trim_start();
        if decl_line_match(trimmed, bare) {
            return json!({
                "uri": uri,
                "range": {
                    "start": { "line": i, "character": 0 },
                    "end": { "line": i, "character": l.len() }
                }
            });
        }
    }
    json!(null)
}

fn hover_for(source: &str, line: usize, character: usize) -> Value {
    let word = word_at(source, line, character);
    if word.is_empty() {
        return json!(null);
    }
    let bare = word.rsplit('.').next().unwrap_or(&word);
    let detail = match bare {
        "spawn" => "spawn f(args) -> Task[T]  (! async)",
        "await" => "await task -> T  (! async)",
        "Some" => "Some(x) -> Option[T]",
        "None" => "None[T] -> Option[T]",
        "Ok" => "Ok(x) -> Result[T,E]",
        "Err" => "Err(e) -> Result[T,E]",
        _ => "",
    };
    if !detail.is_empty() {
        return json!({
            "contents": { "kind": "markdown", "value": format!("```lyn\n{detail}\n```") }
        });
    }
    // #453 — hover shows the declaration line (real signature: params,
    // return type, effects) instead of the bare identifier.
    for l in source.lines() {
        let trimmed = l.trim_start();
        if decl_line_match(trimmed, bare) {
            return json!({
                "contents": { "kind": "markdown", "value": format!("```lyn\n{trimmed}\n```") }
            });
        }
    }
    json!({
        "contents": { "kind": "markdown", "value": format!("`{bare}`") }
    })
}

fn publish_diags(out: &mut impl Write, uri: &str, text: &str) -> io::Result<()> {
    let items = diagnostics_for(text);
    notify(
        out,
        "textDocument/publishDiagnostics",
        json!({ "uri": uri, "diagnostics": items }),
    )
}

fn read_message(stdin: &mut impl BufRead) -> io::Result<Option<Value>> {
    let mut content_length: Option<usize> = None;
    loop {
        let mut line = String::new();
        let n = stdin.read_line(&mut line)?;
        if n == 0 {
            return Ok(None);
        }
        let line = line.trim_end();
        if line.is_empty() {
            break;
        }
        if let Some(rest) = line.strip_prefix("Content-Length:") {
            content_length = Some(rest.trim().parse().unwrap_or(0));
        }
    }
    let len = content_length.unwrap_or(0);
    if len == 0 {
        return Ok(None);
    }
    let mut buf = vec![0u8; len];
    stdin.read_exact(&mut buf)?;
    let v: Value = serde_json::from_slice(&buf).unwrap_or(json!({}));
    Ok(Some(v))
}

fn respond(out: &mut impl Write, id: Option<Value>, result: Value) -> io::Result<()> {
    let Some(id) = id else {
        return Ok(());
    };
    write_msg(out, &json!({ "jsonrpc": "2.0", "id": id, "result": result }))
}

fn respond_err(
    out: &mut impl Write,
    id: Option<Value>,
    code: i32,
    message: &str,
) -> io::Result<()> {
    let Some(id) = id else {
        return Ok(());
    };
    write_msg(
        out,
        &json!({
            "jsonrpc": "2.0",
            "id": id,
            "error": { "code": code, "message": message }
        }),
    )
}

fn notify(out: &mut impl Write, method: &str, params: Value) -> io::Result<()> {
    write_msg(
        out,
        &json!({ "jsonrpc": "2.0", "method": method, "params": params }),
    )
}

fn write_msg(out: &mut impl Write, v: &Value) -> io::Result<()> {
    let body = serde_json::to_vec(v)?;
    write!(out, "Content-Length: {}\r\n\r\n", body.len())?;
    out.write_all(&body)?;
    out.flush()
}
