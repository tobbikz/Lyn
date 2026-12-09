//! Load `.lyn` files, resolve `import` (incl. `std.*` + `[deps]`), link into one module.

use std::collections::HashSet;
use std::fs;
use std::path::{Path, PathBuf};

use crate::ast::{Item, Module, RecordItem};
use crate::error::{Error, Result};

/// Declared dependency in `lyn.toml`.
#[derive(Debug, Clone)]
pub enum DepSpec {
    /// Semver / version string; looks under `deps/<name>` or `deps/<name>-<version>`.
    Version(String),
    /// Local path relative to the package root.
    Path { path: String, version: Option<String> },
}

/// Parsed `lyn.toml` package metadata.
#[derive(Debug, Clone, Default)]
pub struct PackageMeta {
    pub name: String,
    pub version: String,
    pub deps: Vec<(String, DepSpec)>,
}

/// Parse `path`, recursively link imports, qualify foreign items as `mod.name`.
pub fn load_path(path: &Path) -> Result<Module> {
    let mut visiting = HashSet::new();
    load_path_inner(path, &mut visiting)
}

fn std_root() -> PathBuf {
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let candidates = [
        manifest.join("../../std"),
        PathBuf::from("std"),
        std::env::var_os("LYN_STD")
            .map(PathBuf::from)
            .unwrap_or_else(|| PathBuf::from("std")),
    ];
    for c in candidates {
        if c.is_dir() {
            return c.canonicalize().unwrap_or(c);
        }
    }
    manifest.join("../../std")
}

fn parse_package_meta(dir: &Path) -> Option<PackageMeta> {
    let text = fs::read_to_string(dir.join("lyn.toml")).ok()?;
    let value: toml::Value = toml::from_str(&text).ok()?;
    let mut meta = PackageMeta::default();
    if let Some(n) = value.get("name").and_then(|v| v.as_str()) {
        meta.name = n.to_string();
    }
    if let Some(v) = value.get("version").and_then(|v| v.as_str()) {
        meta.version = v.to_string();
    }
    if let Some(deps) = value.get("deps").and_then(|v| v.as_table()) {
        for (name, spec) in deps {
            let dep = match spec {
                toml::Value::String(ver) => DepSpec::Version(ver.clone()),
                toml::Value::Table(t) => {
                    let path = t.get("path").and_then(|v| v.as_str()).map(str::to_string);
                    let version = t
                        .get("version")
                        .and_then(|v| v.as_str())
                        .map(str::to_string);
                    if let Some(path) = path {
                        DepSpec::Path { path, version }
                    } else if let Some(ver) = version {
                        DepSpec::Version(ver)
                    } else {
                        continue;
                    }
                }
                _ => continue,
            };
            meta.deps.push((name.clone(), dep));
        }
    }
    Some(meta)
}

fn resolve_dep_root(pkg_root: &Path, name: &str, spec: &DepSpec) -> Result<PathBuf> {
    // Prefer lyn.lock entry when present.
    if let Some(lock) = crate::pkg::read_lockfile(pkg_root) {
        if let Some(pkg) = lock.packages.get(name) {
            let p = pkg_root.join(&pkg.path);
            if p.exists() {
                return Ok(p);
            }
        }
    }
    match spec {
        DepSpec::Path { path, .. } => {
            let p = pkg_root.join(path);
            if p.is_dir() || p.extension().is_some_and(|e| e == "lyn") {
                return Ok(p);
            }
            Err(Error::Compile {
                message: format!(
                    "dep `{name}` path not found: {}",
                    p.display()
                ),
            })
        }
        DepSpec::Version(ver) => {
            let candidates = [
                pkg_root.join("deps").join(format!("{name}-{ver}")),
                pkg_root.join("deps").join(name),
                pkg_root.join(".lyn").join("deps").join(format!("{name}-{ver}")),
                pkg_root.join(".lyn").join("deps").join(name),
            ];
            for c in candidates {
                if c.is_dir() || c.with_extension("lyn").exists() {
                    return Ok(if c.is_dir() {
                        c
                    } else {
                        c.with_extension("lyn")
                    });
                }
                let lyn = c.join(format!("{name}.lyn"));
                if lyn.exists() {
                    return Ok(c);
                }
            }
            Err(Error::Compile {
                message: format!(
                    "dep `{name}` version `{ver}` not found under deps/ (vendored path required in v0)"
                ),
            })
        }
    }
}

fn resolve_import(name: &str, from_dir: &Path) -> Result<PathBuf> {
    // `std.foo` → std/foo.lyn ; `std.foo.bar` → std/foo/bar.lyn
    if let Some(rest) = name.strip_prefix("std.") {
        let mut path = std_root();
        for part in rest.split('.') {
            path.push(part);
        }
        path.set_extension("lyn");
        if path.exists() {
            return Ok(path);
        }
        return Err(Error::Compile {
            message: format!("std module not found: {} ({})", name, path.display()),
        });
    }

    // Package deps: first segment matches [deps] key
    if let Some(root) = find_package_root(from_dir) {
        if let Some(meta) = parse_package_meta(&root) {
            let first = name.split('.').next().unwrap_or(name);
            if let Some((_, spec)) = meta.deps.iter().find(|(n, _)| n == first) {
                let dep_root = resolve_dep_root(&root, first, spec)?;
                let rest: Vec<&str> = name.split('.').skip(1).collect();
                if rest.is_empty() {
                    // `import foo` → foo.lyn or foo/mod.lyn / foo/foo.lyn
                    if dep_root.extension().is_some_and(|e| e == "lyn") {
                        return Ok(dep_root);
                    }
                    for cand in [
                        dep_root.join(format!("{first}.lyn")),
                        dep_root.join("mod.lyn"),
                        dep_root.join("main.lyn"),
                    ] {
                        if cand.exists() {
                            return Ok(cand);
                        }
                    }
                    return Err(Error::Compile {
                        message: format!(
                            "dep `{first}` has no entry .lyn under {}",
                            dep_root.display()
                        ),
                    });
                }
                let mut path = if dep_root.is_dir() {
                    dep_root
                } else {
                    dep_root.parent().unwrap_or(Path::new(".")).to_path_buf()
                };
                for (i, part) in rest.iter().enumerate() {
                    if i + 1 == rest.len() {
                        path.push(format!("{part}.lyn"));
                    } else {
                        path.push(part);
                    }
                }
                if path.exists() {
                    return Ok(path);
                }
                return Err(Error::Compile {
                    message: format!(
                        "cannot resolve import `{name}` in dep `{first}` ({})",
                        path.display()
                    ),
                });
            }
        }
    }

    // `foo.bar` → foo/bar.lyn under from_dir, else `foo.lyn`
    if name.contains('.') {
        let mut path = from_dir.to_path_buf();
        let parts: Vec<_> = name.split('.').collect();
        for (i, part) in parts.iter().enumerate() {
            if i + 1 == parts.len() {
                path.push(format!("{part}.lyn"));
            } else {
                path.push(part);
            }
        }
        if path.exists() {
            return Ok(path);
        }
    }
    let sibling = from_dir.join(format!("{name}.lyn"));
    if sibling.exists() {
        return Ok(sibling);
    }
    // Package root lyn.toml sibling
    if let Some(root) = find_package_root(from_dir) {
        let candidate = root.join(format!("{name}.lyn"));
        if candidate.exists() {
            return Ok(candidate);
        }
    }
    Err(Error::Compile {
        message: format!("cannot resolve import `{name}` from {}", from_dir.display()),
    })
}

fn find_package_root(start: &Path) -> Option<PathBuf> {
    let mut cur = start.to_path_buf();
    loop {
        if cur.join("lyn.toml").exists() {
            return Some(cur);
        }
        if !cur.pop() {
            return None;
        }
    }
}

fn load_path_inner(path: &Path, visiting: &mut HashSet<PathBuf>) -> Result<Module> {
    let canon = path.canonicalize().unwrap_or_else(|_| path.to_path_buf());
    if !visiting.insert(canon.clone()) {
        return Err(Error::Compile {
            message: format!("cyclic import involving {}", path.display()),
        });
    }

    let source = fs::read_to_string(path).map_err(|e| Error::Compile {
        message: format!("cannot read {}: {e}", path.display()),
    })?;
    let parsed = crate::parse(&source)?;
    let dir = path.parent().unwrap_or_else(|| Path::new("."));

    let mut items = Vec::new();
    for item in parsed.items {
        match item {
            Item::Import { name } => {
                let child_path = resolve_import(&name, dir)?;
                let child = load_path_inner(&child_path, visiting)?;
                let prefix = name.as_str();
                let mut local_fns = HashSet::new();
                let mut local_types = HashSet::new();
                for c in &child.items {
                    match c {
                        Item::Fn(f) => {
                            local_fns.insert(f.name.clone());
                        }
                        Item::Record(r) => {
                            local_types.insert(r.name.clone());
                        }
                        Item::Enum(e) => {
                            local_types.insert(e.name.clone());
                        }
                        Item::Import { .. } => {}
                    }
                }
                for c in child.items {
                    match c {
                        Item::Fn(mut f) => {
                            // Prefix + rewrite local calls so `theme.masthead` → `theme.theme_name`.
                            // Keep non-pub helpers so rewritten bodies still resolve.
                            rewrite_fn_body(&mut f.body, prefix, &local_fns, &local_types);
                            f.name = format!("{prefix}.{}", f.name);
                            items.push(Item::Fn(f));
                        }
                        Item::Record(r) => {
                            if !r.is_pub {
                                continue;
                            }
                            items.push(Item::Record(RecordItem {
                                name: format!("{prefix}.{}", r.name),
                                type_params: r.type_params,
                                fields: r.fields,
                                is_pub: r.is_pub,
                            }));
                        }
                        Item::Enum(e) => {
                            if !e.is_pub {
                                continue;
                            }
                            let mut e = e;
                            e.name = format!("{prefix}.{}", e.name);
                            items.push(Item::Enum(e));
                        }
                        Item::Import { .. } => {}
                    }
                }
            }
            other => items.push(other),
        }
    }

    visiting.remove(&canon);
    Ok(Module {
        name: parsed.name,
        items,
    })
}

/// Check a file on disk (with imports).
pub fn check_path(path: &Path) -> Result<Module> {
    crate::process_cli::ensure_os_kit();
    let module = load_path(path)?;
    crate::check::check(&module)?;
    Ok(module)
}

/// Run `main` from a file on disk (with imports).
pub fn run_path(path: &Path, out: &mut dyn std::io::Write) -> Result<crate::eval::Value> {
    crate::process_cli::ensure_os_kit();
    let module = load_path(path)?;
    crate::eval::run_module(&module, out)
}

/// Read optional package metadata (raw toml text).
pub fn read_package_toml(dir: &Path) -> Option<String> {
    fs::read_to_string(dir.join("lyn.toml")).ok()
}

/// Parse package metadata including `[deps]`.
pub fn package_meta(dir: &Path) -> Option<PackageMeta> {
    parse_package_meta(dir)
}

fn rewrite_fn_body(
    body: &mut [crate::ast::Stmt],
    prefix: &str,
    local_fns: &HashSet<String>,
    local_types: &HashSet<String>,
) {
    for s in body.iter_mut() {
        rewrite_stmt(s, prefix, local_fns, local_types);
    }
}

fn rewrite_stmt(
    stmt: &mut crate::ast::Stmt,
    prefix: &str,
    local_fns: &HashSet<String>,
    local_types: &HashSet<String>,
) {
    use crate::ast::Stmt;
    match stmt {
        Stmt::Let { value, .. } | Stmt::Assign { value, .. } | Stmt::Return { value } => {
            rewrite_expr(value, prefix, local_fns, local_types);
        }
        Stmt::If {
            cond,
            then_body,
            else_body,
        } => {
            rewrite_expr(cond, prefix, local_fns, local_types);
            rewrite_fn_body(then_body, prefix, local_fns, local_types);
            rewrite_fn_body(else_body, prefix, local_fns, local_types);
        }
        Stmt::While { cond, body } => {
            rewrite_expr(cond, prefix, local_fns, local_types);
            rewrite_fn_body(body, prefix, local_fns, local_types);
        }
        Stmt::For { iter, body, .. } => {
            rewrite_expr(iter, prefix, local_fns, local_types);
            rewrite_fn_body(body, prefix, local_fns, local_types);
        }
        Stmt::Match { scrutinee, arms } => {
            rewrite_expr(scrutinee, prefix, local_fns, local_types);
            for arm in arms.iter_mut() {
                rewrite_fn_body(&mut arm.body, prefix, local_fns, local_types);
            }
        }
        Stmt::Expr { expr } => rewrite_expr(expr, prefix, local_fns, local_types),
    }
}

fn rewrite_expr(
    expr: &mut crate::ast::Expr,
    prefix: &str,
    local_fns: &HashSet<String>,
    local_types: &HashSet<String>,
) {
    use crate::ast::Expr;
    match expr {
        Expr::List { elems } => {
            for e in elems.iter_mut() {
                rewrite_expr(e, prefix, local_fns, local_types);
            }
        }
        Expr::RecordLit { name, fields, .. } => {
            if local_types.contains(name) {
                *name = format!("{prefix}.{name}");
            }
            for f in fields.iter_mut() {
                rewrite_expr(&mut f.value, prefix, local_fns, local_types);
            }
        }
        Expr::Field { object, .. } => rewrite_expr(object, prefix, local_fns, local_types),
        Expr::Index { base, index } => {
            rewrite_expr(base, prefix, local_fns, local_types);
            rewrite_expr(index, prefix, local_fns, local_types);
        }
        Expr::Call { callee, args, .. } => {
            if local_fns.contains(callee) {
                *callee = format!("{prefix}.{callee}");
            }
            for a in args.iter_mut() {
                rewrite_expr(a, prefix, local_fns, local_types);
            }
        }
        Expr::CallValue { callee, args } => {
            rewrite_expr(callee, prefix, local_fns, local_types);
            for a in args.iter_mut() {
                rewrite_expr(a, prefix, local_fns, local_types);
            }
        }
        Expr::MethodCall {
            object,
            method,
            args,
        } => {
            // `engines.source_label(...)` is parsed as MethodCall. After this module is
            // itself imported (`import app`), rewrite to a prefixed Call so the link stays.
            let rewrite_to_call = if let Expr::Name { name } = object.as_ref() {
                let qual = format!("{name}.{method}");
                local_fns.contains(&qual).then_some(qual)
            } else {
                None
            };
            if let Some(qual) = rewrite_to_call {
                for a in args.iter_mut() {
                    rewrite_expr(a, prefix, local_fns, local_types);
                }
                let moved_args = std::mem::take(args);
                *expr = Expr::Call {
                    callee: format!("{prefix}.{qual}"),
                    type_args: Vec::new(),
                    args: moved_args,
                };
                return;
            }
            rewrite_expr(object, prefix, local_fns, local_types);
            for a in args.iter_mut() {
                rewrite_expr(a, prefix, local_fns, local_types);
            }
        }
        Expr::Spawn { callee, args, .. } => {
            if local_fns.contains(callee) {
                *callee = format!("{prefix}.{callee}");
            }
            for a in args.iter_mut() {
                rewrite_expr(a, prefix, local_fns, local_types);
            }
        }
        Expr::Await { inner } | Expr::Try { inner } => {
            rewrite_expr(inner, prefix, local_fns, local_types);
        }
        Expr::Closure { body, .. } => rewrite_expr(body, prefix, local_fns, local_types),
        Expr::Binary { left, right, .. } => {
            rewrite_expr(left, prefix, local_fns, local_types);
            rewrite_expr(right, prefix, local_fns, local_types);
        }
        Expr::If {
            cond,
            then,
            else_,
        } => {
            rewrite_expr(cond, prefix, local_fns, local_types);
            rewrite_expr(then, prefix, local_fns, local_types);
            rewrite_expr(else_, prefix, local_fns, local_types);
        }
        Expr::Name { name } => {
            if local_fns.contains(name) {
                *name = format!("{prefix}.{name}");
            }
        }
        Expr::Ascribe { expr, .. } => rewrite_expr(expr, prefix, local_fns, local_types),
        Expr::Str { .. }
        | Expr::Int { .. }
        | Expr::Float { .. }
        | Expr::Bool { .. }
        | Expr::MemLit { .. } => {}
    }
}
