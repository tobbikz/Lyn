//! Pretty-printer: AST → dense Lyn surface (AI-author default).
//! Compact (`FormatStyle::Compact`) glues soft item keywords with `/` and packs
//! each item body with zero interior spaces. Top-level items are **one per line**
//! so agents can grep/outline/locate without swallowing the whole module.

use crate::ast::{BinOp, EnumItem, Expr, FnItem, Item, Module, Pattern, RecordItem, Stmt, Type};
use crate::error::Result;

/// Emit style for dense surface.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum FormatStyle {
    /// Soft kw + space, light newlines in multi-stmt bodies (default `--fmt`).
    #[default]
    Dense,
    /// Soft kw + `/`, packed bodies, one top-level item per line (`--fmt --compact`).
    Compact,
}

/// Parse + format. Round-trip friendly for agents (dense emit).
pub fn format_source(source: &str) -> Result<String> {
    format_source_with(source, FormatStyle::Dense)
}

/// #451: count `//` line comments in raw source (skipping string literals).
/// The AST-based formatter cannot re-emit comments, so the CLI warns with
/// this count instead of dropping documentation silently.
pub fn count_comments(source: &str) -> usize {
    let bytes = source.as_bytes();
    let mut i = 0;
    let mut n = 0;
    let mut in_str = false;
    while i < bytes.len() {
        let c = bytes[i];
        if in_str {
            match c {
                b'\\' => i += 1,
                b'"' => in_str = false,
                _ => {}
            }
        } else if c == b'"' {
            in_str = true;
        } else if c == b'/' && i + 1 < bytes.len() && bytes[i + 1] == b'/' {
            n += 1;
            while i < bytes.len() && bytes[i] != b'\n' {
                i += 1;
            }
            continue;
        }
        i += 1;
    }
    n
}

/// Parse + format with an explicit style.
pub fn format_source_with(source: &str, style: FormatStyle) -> Result<String> {
    let module = crate::parse(source)?;
    Ok(format_module_with(&module, style))
}

/// Format an already-parsed / IR-deserialized module (dense).
pub fn format_module(module: &Module) -> String {
    format_module_with(module, FormatStyle::Dense)
}

/// Format with an explicit style.
pub fn format_module_with(module: &Module, style: FormatStyle) -> String {
    match style {
        FormatStyle::Dense => {
            let mut out = String::new();
            out.push_str(&soft_kw("m", &module.name, style));
            out.push('\n');
            for item in &module.items {
                match item {
                    Item::Import { name } => {
                        out.push_str(&soft_kw("i", name, style));
                        out.push('\n');
                    }
                    Item::Record(r) => out.push_str(&format_record(r, style)),
                    Item::Enum(e) => out.push_str(&format_enum(e, style)),
                    Item::Fn(f) => out.push_str(&format_fn(f, style)),
                }
            }
            out
        }
        FormatStyle::Compact => {
            // Navigable compact (#16): one top-level item per line; bodies stay packed.
            let mut out = String::new();
            out.push_str(&soft_kw("m", &module.name, style));
            out.push('\n');
            for item in &module.items {
                let chunk = match item {
                    Item::Import { name } => soft_kw("i", name, style),
                    Item::Record(r) => format_record(r, style),
                    Item::Enum(e) => format_enum(e, style),
                    Item::Fn(f) => format_fn(f, style),
                };
                out.push_str(&chunk);
                out.push('\n');
            }
            out
        }
    }
}

fn soft_kw(kw: &str, name: &str, style: FormatStyle) -> String {
    match style {
        FormatStyle::Dense => format!("{kw} {name}"),
        FormatStyle::Compact => format!("{kw}/{name}"),
    }
}

fn soft_kw_pub(kw: &str, name: &str, is_pub: bool, style: FormatStyle) -> String {
    let mut s = String::new();
    if is_pub {
        s.push('.');
    }
    s.push_str(&soft_kw(kw, name, style));
    s
}

fn field_join(style: FormatStyle) -> &'static str {
    match style {
        FormatStyle::Dense => " ",
        FormatStyle::Compact => "",
    }
}

/// True if `c` can continue an identifier / number token.
fn is_ident_continue(c: char) -> bool {
    c.is_ascii_alphanumeric() || c == '_'
}

/// True when abutting `prev`+`next` would fuse into one lexer token / binder.
fn compact_would_fuse(prev: &str, next: &str) -> bool {
    let Some(pend) = prev.chars().last() else {
        return false;
    };
    let Some(nstart) = next.chars().next() else {
        return false;
    };
    if matches!(pend, '}' | ')' | ']' | '"' | '\'') {
        return false;
    }
    if matches!(
        nstart,
        '?' | '@' | '%' | '#' | '^' | '{' | '(' | '[' | '"' | '\'' | '.' | ':' | '=' | ','
    ) {
        return false;
    }
    is_ident_continue(pend) && is_ident_continue(nstart)
}

/// Harden a compact chunk so the next chunk can glue with zero whitespace.
/// Prefer wrapping a bare assign/let RHS (`blob=(ln)`) over inserting newlines.
fn compact_safe_end(prev: &str) -> String {
    if !prev.chars().last().is_some_and(is_ident_continue) {
        return prev.to_string();
    }
    if let Some(i) = prev.rfind(":=") {
        let (l, r) = prev.split_at(i);
        let rhs = &r[2..];
        if rhs.starts_with('(') {
            return prev.to_string();
        }
        return format!("{l}:=({rhs})");
    }
    // Last bare `=` that is not part of `==` / `!=` / `<=` / `>=`.
    if let Some(i) = prev.rfind('=') {
        let before = prev[..i].chars().last();
        let after = prev[i + 1..].chars().next();
        if !matches!(before, Some('=' | '!' | '<' | '>')) && after != Some('=') {
            let (l, r) = prev.split_at(i);
            let rhs = &r[1..];
            if rhs.starts_with('(') {
                return prev.to_string();
            }
            return format!("{l}=({rhs})");
        }
    }
    if let Some(rest) = prev.strip_prefix('^') {
        if rest.starts_with('(') {
            return prev.to_string();
        }
        return format!("^({rest})");
    }
    format!("({prev})")
}

fn format_record(r: &RecordItem, style: FormatStyle) -> String {
    let mut s = soft_kw_pub("r", &r.name, r.is_pub, style);
    s.push_str(&format_type_params(&r.type_params));
    s.push('{');
    for (i, f) in r.fields.iter().enumerate() {
        if i > 0 {
            s.push_str(field_join(style));
        }
        s.push_str(&f.name);
        s.push(':');
        s.push_str(&format_type(&f.ty));
    }
    s.push('}');
    if style == FormatStyle::Dense {
        s.push('\n');
    }
    s
}

fn format_enum(e: &EnumItem, style: FormatStyle) -> String {
    let mut s = soft_kw_pub("e", &e.name, e.is_pub, style);
    s.push_str(&format_type_params(&e.type_params));
    s.push('{');
    for (i, v) in e.variants.iter().enumerate() {
        if i > 0 {
            s.push_str(field_join(style));
        }
        s.push_str(&v.name);
        if !v.fields.is_empty() {
            s.push('(');
            for (j, t) in v.fields.iter().enumerate() {
                if j > 0 {
                    s.push(',');
                }
                s.push_str(&format_type(t));
            }
            s.push(')');
        }
    }
    s.push('}');
    if style == FormatStyle::Dense {
        s.push('\n');
    }
    s
}

fn format_type_params(params: &[String]) -> String {
    if params.is_empty() {
        return String::new();
    }
    format!("[{}]", params.join(","))
}

fn format_type_args(args: &[Type]) -> String {
    if args.is_empty() {
        return String::new();
    }
    let xs: Vec<_> = args.iter().map(format_type).collect();
    format!("[{}]", xs.join(","))
}

fn format_fn(f: &FnItem, style: FormatStyle) -> String {
    let mut s = soft_kw_pub("f", &f.name, f.is_pub, style);
    s.push_str(&format_type_params(&f.type_params));
    s.push('(');
    for (i, p) in f.params.iter().enumerate() {
        if i > 0 {
            s.push(',');
        }
        s.push_str(&p.name);
        s.push(':');
        s.push_str(&format_type(&p.ty));
    }
    s.push_str(")>");
    s.push_str(&format_type(&f.ret));
    if !f.effects.is_empty() {
        s.push('/');
        for (i, e) in f.effects.iter().enumerate() {
            if i > 0 {
                s.push(',');
            }
            s.push_str(e.as_str());
        }
    }
    if let Some(pre) = &f.contract.pre {
        s.push_str("@pre{");
        s.push_str(&format_expr(pre));
        s.push('}');
    }
    if let Some(post) = &f.contract.post {
        s.push_str("@post{");
        s.push_str(&format_expr(post));
        s.push('}');
    }
    if let Some(fuel) = f.contract.fuel {
        s.push_str(&format!("@fuel{{{fuel}}}"));
    }
    s.push('{');
    match style {
        FormatStyle::Compact => {
            s.push_str(&format_stmts_compact(&f.body, style));
        }
        FormatStyle::Dense => {
            if f.body.len() == 1 {
                s.push_str(&format_stmt_inline(&f.body[0], style));
            } else {
                s.push('\n');
                for stmt in &f.body {
                    s.push_str("  ");
                    s.push_str(&format_stmt_inline(stmt, style));
                    s.push('\n');
                }
            }
        }
    }
    s.push('}');
    if style == FormatStyle::Dense {
        s.push('\n');
    }
    s
}

fn format_type(ty: &Type) -> String {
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
        Type::List { elem } => format!("L[{}]", format_type(elem)),
        Type::Tensor { elem, shape: None } => format!("Ten[{}]", format_type(elem)),
        Type::Tensor {
            elem,
            shape: Some(dims),
        } => {
            let ds: Vec<String> = dims.iter().map(|d| d.to_string()).collect();
            format!("Ten[{};{}]", format_type(elem), ds.join(","))
        }
        Type::Task { elem } => format!("Task[{}]", format_type(elem)),
        Type::Chan { elem } => format!("Chan[{}]", format_type(elem)),
        Type::Epistemic { tag, elem } => {
            let n = match tag {
                crate::ast::EpistemicTag::Verified => "V",
                crate::ast::EpistemicTag::Inferred => "Inf",
                crate::ast::EpistemicTag::Tainted => "Tn",
            };
            format!("{n}[{}]", format_type(elem))
        }
        Type::Mem { elem } => format!("Mem[{}]", format_type(elem)),
        Type::Map { key, val } => format!("M[{},{}]", format_type(key), format_type(val)),
        Type::Fn { params, ret } => {
            let ps: Vec<_> = params.iter().map(format_type).collect();
            format!("Fn[{},{}]", ps.join(","), format_type(ret))
        }
        Type::Var { name } => name.clone(),
        Type::Named { name, args } => format!("{name}{}", format_type_args(args)),
    }
}

fn format_stmt_inline(stmt: &Stmt, style: FormatStyle) -> String {
    match stmt {
        Stmt::Let { name, value } => format!("{name}:={}", format_expr(value)),
        Stmt::Assign { name, value } => format!("{name}={}", format_expr(value)),
        Stmt::If {
            cond,
            then_body,
            else_body,
        } => {
            let mut s = format!(
                "?{}{{{}}}",
                format_expr(cond),
                format_stmts_compact(then_body, style)
            );
            if !else_body.is_empty() {
                s.push_str(&format!(
                    ":{{{}}}",
                    format_stmts_compact(else_body, style)
                ));
            }
            s
        }
        Stmt::While { cond, body } => {
            format!(
                "@{}{{{}}}",
                format_expr(cond),
                format_stmts_compact(body, style)
            )
        }
        Stmt::For { name, iter, body } => {
            format!(
                "%{name}~{}{{{}}}",
                format_expr(iter),
                format_stmts_compact(body, style)
            )
        }
        Stmt::Return { value } => format!("^{}", format_expr(value)),
        Stmt::Match { scrutinee, arms } => {
            let mut s = format!("#{}{{", format_expr(scrutinee));
            for (i, arm) in arms.iter().enumerate() {
                if i > 0 {
                    s.push_str(field_join(style));
                }
                s.push_str(&format_pattern(&arm.pattern));
                s.push('>');
                if arm.body.len() == 1 {
                    if let Stmt::Expr { expr } = &arm.body[0] {
                        s.push_str(&format_expr(expr));
                        continue;
                    }
                }
                s.push('{');
                s.push_str(&format_stmts_compact(&arm.body, style));
                s.push('}');
            }
            s.push('}');
            s
        }
        Stmt::Expr { expr } => format_expr(expr),
    }
}

fn format_stmts_compact(stmts: &[Stmt], style: FormatStyle) -> String {
    let parts: Vec<String> = stmts
        .iter()
        .map(|s| format_stmt_inline(s, style))
        .collect();
    match style {
        FormatStyle::Dense => parts.join(" "),
        FormatStyle::Compact => {
            let mut parts = parts;
            for i in 1..parts.len() {
                if compact_would_fuse(&parts[i - 1], &parts[i]) {
                    parts[i - 1] = compact_safe_end(&parts[i - 1]);
                }
            }
            let mut out = String::new();
            for (i, part) in parts.iter().enumerate() {
                if i > 0 && compact_would_fuse(&parts[i - 1], part) {
                    // Harden failed (rare) — newline is the only safe lexer break.
                    out.push('\n');
                }
                out.push_str(part);
            }
            out
        }
    }
}

fn format_pattern(p: &Pattern) -> String {
    match p {
        Pattern::Wild => "_".into(),
        Pattern::Int { value } => value.to_string(),
        Pattern::Bool { value } => value.to_string(),
        Pattern::Str { value } => format!("{:?}", value),
        Pattern::Bind { name } => name.clone(),
        Pattern::Ctor { name, args } => {
            if args.is_empty() {
                name.clone()
            } else {
                let xs: Vec<_> = args.iter().map(format_pattern).collect();
                format!("{name}({})", xs.join(","))
            }
        }
        Pattern::Record { name, fields } => {
            let xs: Vec<_> = fields
                .iter()
                .map(|f| format!("{}:{}", f.name, format_pattern(&f.pattern)))
                .collect();
            format!("{name}{{{}}}", xs.join(","))
        }
    }
}

fn format_expr(expr: &Expr) -> String {
    match expr {
        Expr::Str { value } => format!("{:?}", value),
        Expr::Int { value } => value.to_string(),
        Expr::Float { bits } => f64::from_bits(*bits).to_string(),
        Expr::Bool { value } => value.to_string(),
        Expr::Name { name } => name.clone(),
        Expr::List { elems } => {
            let xs: Vec<_> = elems.iter().map(format_expr).collect();
            format!("[{}]", xs.join(","))
        }
        Expr::Ascribe { expr, ty } => format!("({}:{})", format_expr(expr), format_type(ty)),
        Expr::RecordLit {
            name,
            type_args,
            fields,
            ..
        } => {
            let xs: Vec<_> = fields
                .iter()
                .map(|f| format!("{}:{}", f.name, format_expr(&f.value)))
                .collect();
            format!(
                "{name}{}{{{}}}",
                format_type_args(type_args),
                xs.join(",")
            )
        }
        Expr::Field { object, field } => format!("{}.{}", format_expr(object), field),
        Expr::Index { base, index } => {
            format!("{}[{}]", format_expr(base), format_expr(index))
        }
        Expr::Call {
            callee,
            type_args,
            args,
            ..
        } => {
            let xs: Vec<String> = args.iter().map(format_expr).collect();
            format!("{callee}{}({})", format_type_args(type_args), xs.join(","))
        }
        Expr::CallValue { callee, args } => {
            let xs: Vec<String> = args.iter().map(format_expr).collect();
            let cal = match callee.as_ref() {
                Expr::Closure { .. } => format!("({})", format_expr(callee)),
                _ => format_expr(callee),
            };
            format!("{cal}({})", xs.join(","))
        }
        Expr::MethodCall {
            object,
            method,
            args,
        } => {
            let xs: Vec<String> = args.iter().map(format_expr).collect();
            format!("{}.{}({})", format_expr(object), method, xs.join(","))
        }
        Expr::Closure { params, body } => {
            format!("|{}|{}", params.join(","), format_expr(body))
        }
        Expr::Try { inner } => format!("{}?", format_expr(inner)),
        Expr::MemLit { hash } => format!("@mem:{hash}"),
        Expr::Spawn {
            callee,
            type_args,
            args,
        } => {
            let xs: Vec<String> = args.iter().map(format_expr).collect();
            format!(
                "spawn {callee}{}({})",
                format_type_args(type_args),
                xs.join(",")
            )
        }
        Expr::Await { inner } => format!("~{}", format_expr(inner)),
        Expr::If {
            cond,
            then,
            else_,
        } => format!(
            "?{}{{{}}}:{{{}}}",
            format_expr(cond),
            format_expr(then),
            format_expr(else_)
        ),
        Expr::Binary { op, left, right } => {
            let o = match op {
                BinOp::Add => "+",
                BinOp::Sub => "-",
                BinOp::Mul => "*",
                BinOp::Div => "/",
                BinOp::Eq => "==",
                BinOp::Ne => "!=",
                BinOp::Lt => "<",
                BinOp::Le => "<=",
                BinOp::Gt => ">",
                BinOp::Ge => ">=",
                BinOp::Rem => "%",
                BinOp::And => "&&",
            };
            // Keep parens for stable precedence round-trips.
            format!("({}{}{})", format_expr(left), o, format_expr(right))
        }
    }
}
