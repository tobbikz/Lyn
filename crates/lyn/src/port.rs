//! F-TL-08 — `lyn port`: foreign AST ingest → `lyn_ir` + proposed annotations.
//!
//! S1 (stretch): tiny Python subset → envelope IR + effect / privacy / `@fuel` proposals.
//! Not a full Python compiler — honest heuristic ingest for agent approve loops.

use serde::Serialize;
use serde_json::json;

use crate::agent::IR_SCHEMA_VERSION;
use crate::ast::{
    BinOp, Effect, Expr, FnContract, FnItem, Item, Module, Param, Stmt, Type,
};
use crate::error::{Error, Result};

/// One proposed annotation set for a ported function (human/agent approve).
#[derive(Debug, Clone, Serialize)]
pub struct PortProposal {
    pub fn_name: String,
    pub effects: Vec<&'static str>,
    pub privacy: &'static str,
    pub fuel: i64,
    pub notes: Vec<String>,
}

/// Port result: IR envelope + proposals (+ optional Lyn source preview).
#[derive(Debug, Clone, Serialize)]
pub struct PortResult {
    pub source_lang: String,
    pub source_path: String,
    pub lyn_ir: u32,
    pub module: Module,
    pub proposals: Vec<PortProposal>,
    pub lyn_preview: String,
}

/// Ingest a foreign source file into Lyn IR + proposals.
pub fn port_file(path: &std::path::Path) -> Result<PortResult> {
    let text = std::fs::read_to_string(path).map_err(|e| Error::Runtime {
        message: format!("port: read {}: {e}", path.display()),
    })?;
    let lang = path
        .extension()
        .and_then(|e| e.to_str())
        .unwrap_or("")
        .to_ascii_lowercase();
    match lang.as_str() {
        "py" | "pyi" => port_python(&text, path),
        "rs" => port_rust(&text, path),
        "cpp" | "cc" | "cxx" | "hpp" | "h" => port_cpp(&text, path),
        other => Err(Error::Runtime {
            message: format!(
                "port: unsupported extension `.{other}` (supported: .py / .rs / .cpp|.cc|.cxx)"
            ),
        }),
    }
}

/// JSON pretty string for CLI / agents.
pub fn port_file_json(path: &std::path::Path) -> Result<String> {
    let r = port_file(path)?;
    serde_json::to_string_pretty(&r).map_err(|e| Error::Runtime {
        message: format!("port: serialize: {e}"),
    })
}

fn port_python(src: &str, path: &std::path::Path) -> Result<PortResult> {
    let mut items = Vec::new();
    let mut proposals = Vec::new();
    let mod_name = path
        .file_stem()
        .and_then(|s| s.to_str())
        .unwrap_or("ported")
        .replace('-', "_");

    for def in extract_python_defs(src) {
        let (item, proposal) = lower_python_def(&def)?;
        proposals.push(proposal);
        items.push(Item::Fn(item));
    }

    if items.is_empty() {
        return Err(Error::Runtime {
            message: "port: no `def` forms found (S1 supports def name(...): return …)".into(),
        });
    }

    let module = Module {
        name: mod_name,
        items,
    };
    let lyn_preview = crate::format::format_module(&module);
    Ok(PortResult {
        source_lang: "python".into(),
        source_path: path.display().to_string(),
        lyn_ir: IR_SCHEMA_VERSION,
        module,
        proposals,
        lyn_preview,
    })
}

#[derive(Debug)]
struct PyDef {
    name: String,
    params: Vec<String>,
    body: String,
}

fn extract_python_defs(src: &str) -> Vec<PyDef> {
    let mut out = Vec::new();
    let lines: Vec<&str> = src.lines().collect();
    let mut i = 0;
    while i < lines.len() {
        let trimmed = lines[i].trim_start();
        if let Some(rest) = trimmed.strip_prefix("def ") {
            if let Some(paren) = rest.find('(') {
                let name = rest[..paren].trim().to_string();
                let after = &rest[paren..];
                let end = after.find(')').unwrap_or(after.len().saturating_sub(1));
                let params_raw = after.get(1..end).unwrap_or("");
                let params: Vec<String> = params_raw
                    .split(',')
                    .map(|p| p.trim().to_string())
                    .filter(|p| !p.is_empty() && p != "self")
                    .map(|p| p.split(':').next().unwrap_or(&p).trim().to_string())
                    .filter(|p| !p.is_empty())
                    .collect();
                i += 1;
                let mut body_lines = Vec::new();
                while i < lines.len() {
                    let l = lines[i];
                    if l.trim().is_empty() {
                        i += 1;
                        continue;
                    }
                    let indent = l.len() - l.trim_start().len();
                    if indent == 0 && !l.trim_start().starts_with('#') {
                        break;
                    }
                    if indent > 0 {
                        body_lines.push(l.trim().to_string());
                    }
                    i += 1;
                }
                out.push(PyDef {
                    name,
                    params,
                    body: body_lines.join("\n"),
                });
                continue;
            }
        }
        i += 1;
    }
    out
}

fn lower_python_def(def: &PyDef) -> Result<(FnItem, PortProposal)> {
    let effects = infer_effects(&def.body);
    let privacy = infer_privacy(&def.body, &def.params);
    let fuel = 32i64;
    let mut notes = vec![
        "S1 heuristic port — review effects/privacy/@fuel before approve".into(),
        format!("source body: {}", summarize(&def.body, 80)),
    ];

    let params: Vec<Param> = def
        .params
        .iter()
        .map(|n| Param {
            name: n.clone(),
            ty: Type::Int,
        })
        .collect();

    let body = match lower_return_body(&def.body) {
        Ok(stmts) => stmts,
        Err(msg) => {
            notes.push(format!("body not fully lowered ({msg}); stub return 0"));
            vec![Stmt::Return {
                value: Expr::Int { value: 0 },
            }]
        }
    };

    let item = FnItem {
        name: def.name.clone(),
        type_params: Vec::new(),
        params,
        ret: Type::Int,
        effects: effects
            .iter()
            .filter_map(|e| Effect::parse(e))
            .collect(),
        contract: FnContract {
            pre: None,
            post: None,
            fuel: Some(fuel),
        },
        body,
        body_spans: Vec::new(),
        is_pub: true,
    };

    let proposal = PortProposal {
        fn_name: def.name.clone(),
        effects: effects.clone(),
        privacy,
        fuel,
        notes,
    };
    Ok((item, proposal))
}

fn infer_effects(body: &str) -> Vec<&'static str> {
    let b = body.to_ascii_lowercase();
    let mut e = Vec::new();
    if b.contains("open(")
        || b.contains("pathlib")
        || b.contains("os.path")
        || b.contains(".read(")
        || b.contains(".write(")
    {
        e.push("fs");
        e.push("io");
    }
    if b.contains("requests.")
        || b.contains("urllib")
        || b.contains("http.")
        || b.contains("socket.")
    {
        e.push("net");
        if !e.contains(&"io") {
            e.push("io");
        }
    }
    if b.contains("torch.") || b.contains("tensorflow") || b.contains("sklearn") {
        e.push("ml");
    }
    e
}

fn infer_privacy(body: &str, params: &[String]) -> &'static str {
    let b = body.to_ascii_lowercase();
    if params.iter().any(|p| {
        let n = p.to_ascii_lowercase();
        n.contains("password") || n.contains("secret") || n.contains("token") || n == "key"
    }) || b.contains("password")
        || b.contains("secret")
        || b.contains("api_key")
    {
        "SECRET"
    } else {
        "PUBLIC"
    }
}

fn lower_return_body(body: &str) -> std::result::Result<Vec<Stmt>, String> {
    // Prefer last `return …` line.
    let ret_line = body
        .lines()
        .rev()
        .find_map(|l| l.trim().strip_prefix("return ").map(|s| s.trim().to_string()))
        .ok_or_else(|| "no return".to_string())?;
    let expr = parse_simple_expr(&ret_line)?;
    Ok(vec![Stmt::Return { value: expr }])
}

fn parse_simple_expr(s: &str) -> std::result::Result<Expr, String> {
    let s = s.trim();
    if let Ok(n) = s.parse::<i64>() {
        return Ok(Expr::Int { value: n });
    }
    // a + b / a - b / …
    for (op_ch, op) in [
        ("+", BinOp::Add),
        ("-", BinOp::Sub),
        ("*", BinOp::Mul),
        ("/", BinOp::Div),
    ] {
        if let Some((l, r)) = split_top_bin(s, op_ch) {
            let left = parse_simple_expr(l)?;
            let right = parse_simple_expr(r)?;
            return Ok(Expr::Binary {
                op,
                left: Box::new(left),
                right: Box::new(right),
            });
        }
    }
    if s.chars().all(|c| c == '_' || c.is_ascii_alphanumeric()) && !s.is_empty() {
        return Ok(Expr::Name {
            name: s.to_string(),
        });
    }
    Err(format!("unsupported expr `{s}`"))
}

fn split_top_bin<'a>(s: &'a str, op: &str) -> Option<(&'a str, &'a str)> {
    // rightmost split for left-assoc simplicity on tiny fixtures
    let bytes = s.as_bytes();
    let opb = op.as_bytes()[0];
    let mut depth = 0i32;
    for i in (0..bytes.len()).rev() {
        match bytes[i] {
            b')' => depth += 1,
            b'(' => depth -= 1,
            c if c == opb && depth == 0 && i > 0 && i + 1 < bytes.len() => {
                let left = s[..i].trim();
                let right = s[i + 1..].trim();
                if !left.is_empty() && !right.is_empty() {
                    return Some((left, right));
                }
            }
            _ => {}
        }
    }
    None
}

fn summarize(s: &str, n: usize) -> String {
    let one = s.split_whitespace().collect::<Vec<_>>().join(" ");
    if one.chars().count() <= n {
        one
    } else {
        format!("{}…", one.chars().take(n).collect::<String>())
    }
}

fn port_rust(src: &str, path: &std::path::Path) -> Result<PortResult> {
    let mut items = Vec::new();
    let mut proposals = Vec::new();
    let mod_name = path
        .file_stem()
        .and_then(|s| s.to_str())
        .unwrap_or("ported")
        .replace('-', "_");

    for def in extract_rust_fns(src) {
        let (item, proposal) = lower_python_def(&def)?;
        proposals.push(proposal);
        items.push(Item::Fn(item));
    }

    if items.is_empty() {
        return Err(Error::Runtime {
            message:
                "port: no `fn` forms found (S1 rust: `fn name(a: i64, b: i64) -> i64 { a + b }`)"
                    .into(),
        });
    }

    let module = Module {
        name: mod_name,
        items,
    };
    let lyn_preview = crate::format::format_module(&module);
    Ok(PortResult {
        source_lang: "rust".into(),
        source_path: path.display().to_string(),
        lyn_ir: IR_SCHEMA_VERSION,
        module,
        proposals,
        lyn_preview,
    })
}

/// Tiny Rust subset: `pub fn name(a: i64, b: i64) -> i64 { a + b }`.
fn extract_rust_fns(src: &str) -> Vec<PyDef> {
    let mut out = Vec::new();
    let mut search = 0usize;
    while let Some(rel) = src[search..].find("fn ") {
        let abs = search + rel;
        let after_fn = &src[abs + 3..];
        let name_end = after_fn
            .find(|c: char| !c.is_ascii_alphanumeric() && c != '_')
            .unwrap_or(after_fn.len());
        if name_end == 0 {
            search = abs + 3;
            continue;
        }
        let name = after_fn[..name_end].to_string();
        let after_name = &after_fn[name_end..];
        let Some(open_paren) = after_name.find('(') else {
            search = abs + 3;
            continue;
        };
        let params_region = &after_name[open_paren + 1..];
        let Some(close_paren) = params_region.find(')') else {
            search = abs + 3;
            continue;
        };
        let params_raw = &params_region[..close_paren];
        let params: Vec<String> = params_raw
            .split(',')
            .map(|p| p.trim())
            .filter(|p| !p.is_empty() && *p != "self" && *p != "&self")
            .map(|p| {
                p.split(':')
                    .next()
                    .unwrap_or(p)
                    .trim()
                    .trim_start_matches("mut ")
                    .to_string()
            })
            .filter(|p| !p.is_empty())
            .collect();
        let after_params = &params_region[close_paren + 1..];
        let Some(open_brace) = after_params.find('{') else {
            search = abs + 3;
            continue;
        };
        let body_region = &after_params[open_brace + 1..];
        let mut depth = 1usize;
        let mut end = None;
        for (j, ch) in body_region.char_indices() {
            match ch {
                '{' => depth += 1,
                '}' => {
                    depth -= 1;
                    if depth == 0 {
                        end = Some(j);
                        break;
                    }
                }
                _ => {}
            }
        }
        let Some(end) = end else {
            search = abs + 3;
            continue;
        };
        let body_raw = body_region[..end].trim();
        let expr = body_raw
            .lines()
            .map(|l| l.trim().trim_end_matches(';'))
            .filter(|l| !l.is_empty() && !l.starts_with("//"))
            .last()
            .unwrap_or("0");
        let expr = expr.strip_prefix("return ").unwrap_or(expr).trim();
        out.push(PyDef {
            name,
            params,
            body: format!("return {expr}"),
        });
        search = abs + 3 + name_end + open_paren + close_paren + open_brace + end + 1;
    }
    out
}

/// F-TL-20 — tiny C++ subset → lyn_ir (same lowerer as py/rs arithmetic).
fn port_cpp(src: &str, path: &std::path::Path) -> Result<PortResult> {
    let mut items = Vec::new();
    let mut proposals = Vec::new();
    let mod_name = path
        .file_stem()
        .and_then(|s| s.to_str())
        .unwrap_or("ported")
        .replace('-', "_");

    for def in extract_cpp_fns(src) {
        let (item, proposal) = lower_python_def(&def)?;
        proposals.push(proposal);
        items.push(Item::Fn(item));
    }

    if items.is_empty() {
        return Err(Error::Runtime {
            message:
                "port: no C++ fn forms found (F-TL-20: `int name(int a, int b) { return a + b; }`)"
                    .into(),
        });
    }

    let module = Module {
        name: mod_name,
        items,
    };
    let lyn_preview = crate::format::format_module(&module);
    Ok(PortResult {
        source_lang: "cpp".into(),
        source_path: path.display().to_string(),
        lyn_ir: IR_SCHEMA_VERSION,
        module,
        proposals,
        lyn_preview,
    })
}

/// Tiny C++: `int add(int a, int b) { return a + b; }` (also `long` / `int64_t`).
fn extract_cpp_fns(src: &str) -> Vec<PyDef> {
    let mut out = Vec::new();
    let mut search = 0usize;
    while let Some(rel) = src[search..].find('(') {
        let abs = search + rel;
        let before = &src[..abs];
        // name = last identifier before '('
        let name_start = before
            .rfind(|c: char| !(c.is_ascii_alphanumeric() || c == '_'))
            .map(|i| i + 1)
            .unwrap_or(0);
        if name_start >= before.len() {
            search = abs + 1;
            continue;
        }
        let name = before[name_start..].trim();
        if name.is_empty()
            || name == "if"
            || name == "for"
            || name == "while"
            || name == "switch"
        {
            search = abs + 1;
            continue;
        }
        // Require a type-like token before the name (int / long / …).
        let pre = before[..name_start].trim_end();
        let type_ok = pre
            .split_whitespace()
            .last()
            .is_some_and(|t| {
                matches!(
                    t,
                    "int"
                        | "long"
                        | "short"
                        | "auto"
                        | "int64_t"
                        | "int32_t"
                        | "uint64_t"
                        | "size_t"
                        | "bool"
                ) || t.ends_with("_t")
            });
        if !type_ok {
            search = abs + 1;
            continue;
        }
        let params_region = &src[abs + 1..];
        let Some(close_paren) = params_region.find(')') else {
            search = abs + 1;
            continue;
        };
        let params_raw = &params_region[..close_paren];
        let params: Vec<String> = params_raw
            .split(',')
            .map(|p| p.trim())
            .filter(|p| !p.is_empty())
            .map(|p| {
                // `int a` / `int a = 0` → `a`
                let tok = p.split('=').next().unwrap_or(p).trim();
                tok.split_whitespace()
                    .last()
                    .unwrap_or(tok)
                    .trim_start_matches('*')
                    .trim_start_matches('&')
                    .to_string()
            })
            .filter(|p| !p.is_empty())
            .collect();
        let after_params = &params_region[close_paren + 1..];
        let Some(open_brace) = after_params.find('{') else {
            search = abs + 1;
            continue;
        };
        // Skip pure declarations `int f(...);`
        let between = after_params[..open_brace].trim();
        if between.contains(';') {
            search = abs + 1;
            continue;
        }
        let body_region = &after_params[open_brace + 1..];
        let mut depth = 1usize;
        let mut end = None;
        for (j, ch) in body_region.char_indices() {
            match ch {
                '{' => depth += 1,
                '}' => {
                    depth -= 1;
                    if depth == 0 {
                        end = Some(j);
                        break;
                    }
                }
                _ => {}
            }
        }
        let Some(end) = end else {
            search = abs + 1;
            continue;
        };
        let body_raw = body_region[..end].trim();
        let expr = body_raw
            .lines()
            .map(|l| l.trim().trim_end_matches(';'))
            .filter(|l| !l.is_empty() && !l.starts_with("//"))
            .last()
            .unwrap_or("0");
        let expr = expr.strip_prefix("return ").unwrap_or(expr).trim();
        out.push(PyDef {
            name: name.to_string(),
            params,
            body: format!("return {expr}"),
        });
        search = abs + 1 + close_paren + open_brace + end + 1;
    }
    out
}

/// Envelope-only view (subset of PortResult) for agents that already speak lyn_ir.
pub fn port_envelope_json(path: &std::path::Path) -> Result<String> {
    let r = port_file(path)?;
    let envelope = json!({
        "lyn_ir": r.lyn_ir,
        "module": r.module,
        "proposals": r.proposals,
        "source_lang": r.source_lang,
        "source_path": r.source_path,
    });
    Ok(serde_json::to_string_pretty(&envelope).expect("serialize"))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    fn fixture(name: &str) -> PathBuf {
        PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("../../corpus/port/fixtures").join(name)
    }

    #[test]
    fn ports_add_py_to_ir_with_proposals() {
        let r = port_file(&fixture("add.py")).expect("port add.py");
        assert_eq!(r.lyn_ir, IR_SCHEMA_VERSION);
        assert_eq!(r.source_lang, "python");
        assert_eq!(r.proposals.len(), 1);
        assert_eq!(r.proposals[0].fn_name, "add");
        assert!(r.proposals[0].effects.is_empty());
        assert_eq!(r.proposals[0].privacy, "PUBLIC");
        assert_eq!(r.proposals[0].fuel, 32);
        let Item::Fn(f) = &r.module.items[0] else {
            panic!("expected fn");
        };
        assert_eq!(f.name, "add");
        assert_eq!(f.params.len(), 2);
        assert!(matches!(
            &f.body[0],
            Stmt::Return {
                value: Expr::Binary { op: BinOp::Add, .. }
            }
        ));
        assert!(r.lyn_preview.contains("add"));
    }

    #[test]
    fn ports_read_greeting_proposes_fs() {
        let r = port_file(&fixture("read_greeting.py")).expect("port read_greeting.py");
        let p = &r.proposals[0];
        assert_eq!(p.fn_name, "read_greeting");
        assert!(p.effects.contains(&"fs"));
        assert!(p.effects.contains(&"io"));
    }

    #[test]
    fn ports_add_rs_to_ir_with_proposals() {
        let r = port_file(&fixture("add.rs")).expect("port add.rs");
        assert_eq!(r.source_lang, "rust");
        assert_eq!(r.proposals[0].fn_name, "add");
        let Item::Fn(f) = &r.module.items[0] else {
            panic!("expected fn");
        };
        assert!(matches!(
            &f.body[0],
            Stmt::Return {
                value: Expr::Binary { op: BinOp::Add, .. }
            }
        ));
    }

    #[test]
    fn ports_add_cpp_to_ir_with_proposals() {
        let r = port_file(&fixture("add.cpp")).expect("port add.cpp");
        assert_eq!(r.source_lang, "cpp");
        assert_eq!(r.proposals[0].fn_name, "add");
        let Item::Fn(f) = &r.module.items[0] else {
            panic!("expected fn");
        };
        assert!(matches!(
            &f.body[0],
            Stmt::Return {
                value: Expr::Binary { op: BinOp::Add, .. }
            }
        ));
    }
}
