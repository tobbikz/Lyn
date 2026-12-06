//! Agent navigation for compact (and spaced) modules: outline + locate.
//! Grep on pileta mega-lines is a bad understand surface; these speak AST.

use crate::ast::{Effect, FnItem, Item, Module, Type};
use crate::error::Result;
use crate::format::{format_module_with, FormatStyle};

/// One outline row (import / type / fn).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OutlineEntry {
    pub kind: &'static str,
    pub name: String,
    pub detail: String,
    /// 1-based line in navigable compact emit (`--fmt --compact`).
    pub line: u32,
}

/// Build outline from a parsed module (line numbers = navigable compact layout).
pub fn outline_module(module: &Module) -> Vec<OutlineEntry> {
    let packed = format_module_with(module, FormatStyle::Compact);
    let mut entries = Vec::with_capacity(1 + module.items.len());
    entries.push(OutlineEntry {
        kind: "module",
        name: module.name.clone(),
        detail: String::new(),
        line: 1,
    });
    for item in &module.items {
        let (kind, name, detail) = match item {
            Item::Import { name } => ("import", name.clone(), String::new()),
            Item::Record(r) => (
                "record",
                r.name.clone(),
                format!("fields={}", r.fields.len()),
            ),
            Item::Enum(e) => (
                "enum",
                e.name.clone(),
                format!("variants={}", e.variants.len()),
            ),
            Item::Fn(f) => ("fn", f.name.clone(), fn_sig_detail(f)),
        };
        let needle = match item {
            Item::Import { name } => format!("i/{name}"),
            Item::Record(r) => {
                if r.is_pub {
                    format!(".r/{}", r.name)
                } else {
                    format!("r/{}", r.name)
                }
            }
            Item::Enum(e) => {
                if e.is_pub {
                    format!(".e/{}", e.name)
                } else {
                    format!("e/{}", e.name)
                }
            }
            Item::Fn(f) => {
                if f.is_pub {
                    format!(".f/{}", f.name)
                } else {
                    format!("f/{}", f.name)
                }
            }
        };
        let line = packed
            .lines()
            .enumerate()
            .find(|(_, l)| l.starts_with(&needle) || *l == needle)
            .map(|(i, _)| (i + 1) as u32)
            .unwrap_or(0);
        entries.push(OutlineEntry {
            kind,
            name,
            detail,
            line,
        });
    }
    entries
}

fn fn_sig_detail(f: &FnItem) -> String {
    let params: Vec<String> = f
        .params
        .iter()
        .map(|p| format!("{}:{}", p.name, type_short(&p.ty)))
        .collect();
    let mut s = format!("({})>{}", params.join(","), type_short(&f.ret));
    if !f.effects.is_empty() {
        s.push('/');
        s.push_str(
            &f.effects
                .iter()
                .copied()
                .map(Effect::as_str)
                .collect::<Vec<_>>()
                .join(","),
        );
    }
    s
}

fn type_short(ty: &Type) -> String {
    match ty {
        Type::Unit => "U".into(),
        Type::Str => "S".into(),
        Type::Int => "I".into(),
        Type::Float => "F".into(),
        Type::Fp32 => "F32".into(),
        Type::Fp16 => "F16".into(),
        Type::Bf16 => "BF16".into(),
        Type::Int8 => "I8".into(),
        Type::Int4 => "I4".into(),
        Type::Bool => "B".into(),
        Type::Qubit => "Q".into(),
        Type::List { elem } => format!("L[{}]", type_short(elem)),
        Type::Map { key, val } => format!("M[{},{}]", type_short(key), type_short(val)),
        Type::Task { elem } => format!("Task[{}]", type_short(elem)),
        Type::Chan { elem } => format!("Chan[{}]", type_short(elem)),
        Type::Mem { elem } => format!("Mem[{}]", type_short(elem)),
        Type::Tensor { elem, shape } => match shape {
            None => format!("Ten[{}]", type_short(elem)),
            Some(dims) => {
                let sh: Vec<String> = dims.iter().map(|d| d.to_string()).collect();
                format!("Ten[{};{}]", type_short(elem), sh.join(","))
            }
        },
        Type::Epistemic { tag, elem } => {
            let t = match tag {
                crate::ast::EpistemicTag::Verified => "V",
                crate::ast::EpistemicTag::Inferred => "Inf",
                crate::ast::EpistemicTag::Tainted => "Tn",
            };
            format!("{t}[{}]", type_short(elem))
        }
        Type::Fn { params, ret } => {
            let ps: Vec<_> = params.iter().map(type_short).collect();
            format!("Fn[{},{}]", ps.join(","), type_short(ret))
        }
        Type::Var { name } => name.clone(),
        Type::Named { name, args } => {
            if args.is_empty() {
                name.clone()
            } else {
                let xs: Vec<_> = args.iter().map(type_short).collect();
                format!("{name}[{}]", xs.join(","))
            }
        }
    }
}

/// Human + agent text outline (one symbol per line).
pub fn outline_text(module: &Module) -> String {
    let mut out = String::new();
    for e in outline_module(module) {
        if e.detail.is_empty() {
            out.push_str(&format!("{:>4}  {:<7} {}\n", e.line, e.kind, e.name));
        } else {
            out.push_str(&format!(
                "{:>4}  {:<7} {} {}\n",
                e.line, e.kind, e.name, e.detail
            ));
        }
    }
    out
}

/// Compact emit of a single fn (or error if missing). Bodies stay packed.
pub fn locate_fn_source(module: &Module, name: &str) -> Option<String> {
    for item in &module.items {
        if let Item::Fn(f) = item {
            if f.name == name {
                // format_module_with only formats whole modules; rebuild via one-item module.
                let solo = Module {
                    name: module.name.clone(),
                    items: vec![Item::Fn(f.clone())],
                };
                let packed = format_module_with(&solo, FormatStyle::Compact);
                // Drop module line; keep the fn line(s).
                let mut lines = packed.lines().filter(|l| !l.starts_with("m/"));
                return lines.next().map(|l| {
                    let mut s = l.to_string();
                    s.push('\n');
                    s
                });
            }
        }
    }
    None
}

pub fn outline_source(source: &str) -> Result<String> {
    let module = crate::parse(source)?;
    Ok(outline_text(&module))
}

pub fn locate_source(source: &str, name: &str) -> Result<String> {
    let module = crate::parse(source)?;
    locate_fn_source(&module, name).ok_or_else(|| crate::error::Error::Runtime {
        message: format!("locate: no fn `{name}` in module `{}`", module.name),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn outline_and_locate_compact_pack() {
        let src = include_str!("../../../corpus/compact_pack.lyn");
        let module = crate::parse(src).unwrap();
        let text = outline_text(&module);
        assert!(text.contains("pane"), "{text}");
        assert!(text.contains("main"), "{text}");
        let hit = locate_fn_source(&module, "pane").unwrap();
        assert!(hit.starts_with(".f/pane") || hit.starts_with("f/pane"), "{hit}");
        assert!(!hit.contains("f/main"), "locate must not dump sibling fns: {hit}");
    }
}
