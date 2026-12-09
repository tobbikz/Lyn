//! Package resolution: semver-ish versions, `lyn.lock`, vendor into `deps/`.

use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};

use serde::{Deserialize, Serialize};

use crate::error::{Error, Result};
use crate::load::{package_meta, DepSpec, PackageMeta};

#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct Lockfile {
    pub version: u32,
    pub packages: BTreeMap<String, LockedPkg>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct LockedPkg {
    pub version: String,
    pub source: String,
    pub path: String,
}

/// Very small semver compare: `1.2.3` parts; `^1.2.3` → same major, minor/patch >=.
pub fn version_matches(req: &str, have: &str) -> bool {
    let req = req.trim();
    let have = have.trim();
    if req == have || req == "*" {
        return true;
    }
    if let Some(rest) = req.strip_prefix('^') {
        let (rmj, rmi, rpa) = parse_triple(rest);
        let (hmj, hmi, hpa) = parse_triple(have);
        return hmj == rmj && (hmi, hpa) >= (rmi, rpa);
    }
    if let Some(rest) = req.strip_prefix('=') {
        return rest == have;
    }
    parse_triple(req) <= parse_triple(have) && parse_triple(req).0 == parse_triple(have).0
        || req == have
}

fn parse_triple(v: &str) -> (u64, u64, u64) {
    let mut parts = v.split('.').filter_map(|p| {
        let digits: String = p.chars().take_while(|c| c.is_ascii_digit()).collect();
        digits.parse().ok()
    });
    (
        parts.next().unwrap_or(0),
        parts.next().unwrap_or(0),
        parts.next().unwrap_or(0),
    )
}

pub fn lockfile_path(root: &Path) -> PathBuf {
    root.join("lyn.lock")
}

pub fn read_lockfile(root: &Path) -> Option<Lockfile> {
    let text = fs::read_to_string(lockfile_path(root)).ok()?;
    toml::from_str(&text).ok()
}

pub fn write_lockfile(root: &Path, lock: &Lockfile) -> Result<()> {
    let text = toml::to_string_pretty(lock).map_err(|e| Error::Compile {
        message: format!("lockfile serialize: {e}"),
    })?;
    fs::write(lockfile_path(root), text).map_err(|e| Error::Compile {
        message: format!("write lyn.lock: {e}"),
    })
}

/// Resolve deps → lock entries; vendor path deps into `deps/<name>-<ver>/` when needed.
pub fn resolve_and_lock(root: &Path) -> Result<Lockfile> {
    let meta = package_meta(root).ok_or_else(|| Error::Compile {
        message: format!("no lyn.toml in {}", root.display()),
    })?;
    let mut lock = Lockfile {
        version: 1,
        packages: BTreeMap::new(),
    };
    for (name, spec) in &meta.deps {
        let (ver, source, path) = match spec {
            DepSpec::Version(v) => {
                let dest = vendor_version_dep(root, name, v)?;
                let source = if dest.exists() {
                    format!("version:{v}")
                } else {
                    format!("version:{v}")
                };
                (v.clone(), source, dest)
            }
            DepSpec::Path { path, version } => {
                let ver = version.clone().unwrap_or_else(|| "0.0.0".into());
                let src = root.join(path);
                let dest = vendor_path_dep(root, name, &ver, &src)?;
                (ver, format!("path:{path}"), dest)
            }
        };
        lock.packages.insert(
            name.clone(),
            LockedPkg {
                version: ver,
                source,
                path: path.strip_prefix(root).unwrap_or(&path).display().to_string(),
            },
        );
    }
    write_lockfile(root, &lock)?;
    let _ = meta;
    Ok(lock)
}

fn vendor_path_dep(root: &Path, name: &str, ver: &str, src: &Path) -> Result<PathBuf> {
    let dest = root.join("deps").join(format!("{name}-{ver}"));
    if dest.exists() {
        return Ok(dest);
    }
    fs::create_dir_all(root.join("deps")).map_err(|e| Error::Compile {
        message: format!("mkdir deps: {e}"),
    })?;
    copy_dep(src, &dest)?;
    Ok(dest)
}

fn registry_base(root: &Path) -> Option<String> {
    if let Ok(u) = std::env::var("LYN_REGISTRY") {
        if !u.is_empty() {
            return Some(u);
        }
    }
    let text = fs::read_to_string(root.join("lyn.toml")).ok()?;
    let value: toml::Value = toml::from_str(&text).ok()?;
    value
        .get("registry")
        .and_then(|r| r.get("url"))
        .and_then(|u| u.as_str())
        .map(|s| s.to_string())
}

/// Package entry inside registry `index.json`.
#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct RegistryPackage {
    #[serde(default)]
    pub versions: Vec<String>,
    #[serde(default)]
    pub latest: Option<String>,
    #[serde(default)]
    pub description: Option<String>,
}

/// Root registry catalog (`index.json`).
#[derive(Debug, Clone, Serialize, Deserialize, Default)]
pub struct RegistryIndex {
    #[serde(default)]
    pub packages: BTreeMap<String, RegistryPackage>,
}

/// Rich per-version manifest (`files.json` object form).
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct PackageFiles {
    #[serde(default)]
    pub name: Option<String>,
    #[serde(default)]
    pub version: Option<String>,
    pub files: Vec<String>,
    #[serde(default)]
    pub entry: Option<String>,
}

fn vendor_version_dep(root: &Path, name: &str, ver: &str) -> Result<PathBuf> {
    for cand in [
        root.join("deps").join(format!("{name}-{ver}")),
        root.join("deps").join(name),
    ] {
        if cand.exists() {
            return Ok(cand);
        }
    }
    // Remote / file registry
    if let Some(base) = registry_base(root) {
        let resolved = resolve_registry_version(root, &base, name, ver)?;
        let dest = root.join("deps").join(format!("{name}-{resolved}"));
        if dest.exists() {
            return Ok(dest);
        }
        fetch_registry_pkg(root, &base, name, &resolved, &dest)?;
        return Ok(dest);
    }
    Err(Error::Compile {
        message: format!(
            "version dep `{name}@{ver}` not found under deps/ and no [registry] url / LYN_REGISTRY"
        ),
    })
}

/// Load `index.json` from a registry base (relative, `file:`, or `https:`).
pub fn fetch_registry_index(root: &Path, base: &str) -> Result<RegistryIndex> {
    let base = base.trim_end_matches('/');
    let raw = read_registry_blob(root, base, "index.json")?;
    serde_json::from_str(&raw).map_err(|e| Error::Compile {
        message: format!("registry index.json: {e}"),
    })
}

/// Resolve a version requirement against the registry index (exact, `*`, `^x.y.z`).
pub fn resolve_registry_version(
    root: &Path,
    base: &str,
    name: &str,
    req: &str,
) -> Result<String> {
    let req = req.trim();
    if !req.contains('^') && req != "*" {
        // Exact: still prefer index latest metadata when present, but keep exact pin.
        return Ok(req.to_string());
    }
    let index = fetch_registry_index(root, base).unwrap_or_default();
    let pkg = index.packages.get(name).ok_or_else(|| Error::Compile {
        message: format!("package `{name}` not in registry index"),
    })?;
    if req == "*" {
        if let Some(latest) = &pkg.latest {
            return Ok(latest.clone());
        }
        return pkg
            .versions
            .last()
            .cloned()
            .ok_or_else(|| Error::Compile {
                message: format!("package `{name}` has no versions in index"),
            });
    }
    let mut best: Option<String> = None;
    for v in &pkg.versions {
        if version_matches(req, v) {
            best = Some(match best {
                Some(cur) if parse_triple(v) <= parse_triple(&cur) => cur,
                _ => v.clone(),
            });
        }
    }
    best.or_else(|| pkg.latest.clone()).ok_or_else(|| Error::Compile {
        message: format!("no version of `{name}` matches `{req}` in registry index"),
    })
}

/// Search packages in the configured registry (name substring, case-insensitive).
pub fn search_registry(root: &Path, query: &str) -> Result<Vec<(String, RegistryPackage)>> {
    let base = registry_base(root).ok_or_else(|| Error::Compile {
        message: "no [registry] url / LYN_REGISTRY".into(),
    })?;
    let index = fetch_registry_index(root, &base)?;
    let q = query.to_ascii_lowercase();
    Ok(index
        .packages
        .into_iter()
        .filter(|(name, pkg)| {
            name.to_ascii_lowercase().contains(&q)
                || pkg
                    .description
                    .as_ref()
                    .map(|d| d.to_ascii_lowercase().contains(&q))
                    .unwrap_or(false)
        })
        .collect())
}

fn read_registry_blob(root: &Path, base: &str, rel: &str) -> Result<String> {
    let base = base.trim_end_matches('/');
    if let Some(src_root) = file_registry_root(base) {
        let path = src_root.join(rel);
        return fs::read_to_string(&path).map_err(|e| Error::Compile {
            message: format!("read {}: {e}", path.display()),
        });
    }
    if !base.contains("://") {
        let path = root.join(base).join(rel);
        if path.exists() {
            return fs::read_to_string(&path).map_err(|e| Error::Compile {
                message: format!("read {}: {e}", path.display()),
            });
        }
    }
    let url = format!("{base}/{rel}");
    crate::host::http_get(&url).map_err(|e| Error::Compile {
        message: format!("registry fetch {url}: {e}"),
    })
}

fn file_registry_root(base: &str) -> Option<PathBuf> {
    if base.starts_with("file://") {
        return Some(PathBuf::from(&base["file://".len()..]));
    }
    if let Some(path) = base.strip_prefix("file:") {
        return Some(PathBuf::from(path.trim_start_matches('/')));
    }
    None
}

fn parse_files_manifest(body: &str) -> Option<Vec<String>> {
    if let Ok(rich) = serde_json::from_str::<PackageFiles>(body) {
        if !rich.files.is_empty() {
            return Some(rich.files);
        }
    }
    if let Ok(files) = serde_json::from_str::<Vec<String>>(body) {
        if !files.is_empty() {
            return Some(files);
        }
    }
    None
}

/// Registry layout: `{base}/{name}/{version}/` (file: / relative / https)
/// with optional root `index.json` and per-version `files.json` (array or object).
fn fetch_registry_pkg(root: &Path, base: &str, name: &str, ver: &str, dest: &Path) -> Result<()> {
    let base = base.trim_end_matches('/');
    if let Some(src_root) = file_registry_root(base) {
        let src = src_root.join(name).join(ver);
        if !src.exists() {
            return Err(Error::Compile {
                message: format!(
                    "registry package not found: {} (file registry)",
                    src.display()
                ),
            });
        }
        fs::create_dir_all(dest.parent().unwrap_or(Path::new("."))).map_err(|e| {
            Error::Compile {
                message: format!("mkdir: {e}"),
            }
        })?;
        return copy_dep(&src, dest);
    }
    if !base.contains("://") {
        let src = root.join(base).join(name).join(ver);
        if src.exists() {
            fs::create_dir_all(dest.parent().unwrap_or(Path::new("."))).ok();
            return copy_dep(&src, dest);
        }
    }
    // HTTP(S): rich files.json, legacy array, or single .lyn
    let manifest_url = format!("{base}/{name}/{ver}/files.json");
    let single_url = format!("{base}/{name}/{ver}/{name}.lyn");
    if let Ok(body) = crate::host::http_get(&manifest_url) {
        let files = parse_files_manifest(&body).ok_or_else(|| Error::Compile {
            message: format!("invalid files.json at {manifest_url}"),
        })?;
        fs::create_dir_all(dest).map_err(|e| Error::Compile {
            message: format!("mkdir deps: {e}"),
        })?;
        for f in files {
            let url = format!("{base}/{name}/{ver}/{f}");
            let data = crate::host::http_get(&url).map_err(|e| Error::Compile {
                message: format!("registry fetch {url}: {e}"),
            })?;
            let path = dest.join(&f);
            if let Some(parent) = path.parent() {
                fs::create_dir_all(parent).ok();
            }
            fs::write(&path, data).map_err(|e| Error::Compile {
                message: format!("write {}: {e}", path.display()),
            })?;
        }
        return Ok(());
    }
    match crate::host::http_get(&single_url) {
        Ok(data) => {
            fs::create_dir_all(dest).map_err(|e| Error::Compile {
                message: format!("mkdir: {e}"),
            })?;
            fs::write(dest.join(format!("{name}.lyn")), data).map_err(|e| Error::Compile {
                message: format!("write package: {e}"),
            })?;
            Ok(())
        }
        Err(e) => Err(Error::Compile {
            message: format!(
                "registry fetch failed for `{name}@{ver}` ({single_url}): {e}"
            ),
        }),
    }
}

fn copy_dep(src: &Path, dest: &Path) -> Result<()> {
    if src.is_file() {
        fs::create_dir_all(dest).map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        let name = src.file_name().unwrap();
        fs::copy(src, dest.join(name)).map_err(|e| Error::Compile {
            message: format!("vendor copy: {e}"),
        })?;
        return Ok(());
    }
    copy_dir(src, dest)
}

fn copy_dir(src: &Path, dest: &Path) -> Result<()> {
    fs::create_dir_all(dest).map_err(|e| Error::Compile {
        message: e.to_string(),
    })?;
    for ent in fs::read_dir(src).map_err(|e| Error::Compile {
        message: e.to_string(),
    })? {
        let ent = ent.map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        let ty = ent.file_type().map_err(|e| Error::Compile {
            message: e.to_string(),
        })?;
        let to = dest.join(ent.file_name());
        if ty.is_dir() {
            copy_dir(&ent.path(), &to)?;
        } else {
            fs::copy(ent.path(), &to).map_err(|e| Error::Compile {
                message: format!("vendor copy: {e}"),
            })?;
        }
    }
    Ok(())
}

/// Ensure lock exists / refresh; return resolved dep root for `name`.
pub fn ensure_locked_dep(root: &Path, name: &str) -> Result<PathBuf> {
    let lock = match read_lockfile(root) {
        Some(l) if l.packages.contains_key(name) => l,
        _ => resolve_and_lock(root)?,
    };
    let pkg = lock.packages.get(name).ok_or_else(|| Error::Compile {
        message: format!("`{name}` missing from lyn.lock"),
    })?;
    let path = root.join(&pkg.path);
    if path.exists() {
        return Ok(path);
    }
    // re-resolve
    let lock = resolve_and_lock(root)?;
    let pkg = lock.packages.get(name).ok_or_else(|| Error::Compile {
        message: format!("`{name}` missing after resolve"),
    })?;
    Ok(root.join(&pkg.path))
}

pub fn package_summary(meta: &PackageMeta) -> String {
    format!(
        "{}@{} ({} deps)",
        meta.name,
        meta.version,
        meta.deps.len()
    )
}

fn pkg_name_ok(name: &str) -> bool {
    !name.is_empty()
        && name.len() < 128
        && name
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '-' | '.' | '/' | '@'))
}

/// `lyn pkg add pip:NAME` / `npm:NAME` — capped install into `.lyn-vendor/{pip,npm}` (Lyn package UX).
pub fn pkg_add_foreign(spec: &str, cwd: &Path) -> Result<String> {
    let (eco, name) = spec
        .split_once(':')
        .ok_or_else(|| Error::Compile {
            message: "usage: lyn pkg add pip:pkg | npm:pkg".into(),
        })?;
    if !pkg_name_ok(name) {
        crate::cli_ux::err(spec);
        return Err(Error::Compile {
            message: "E541: pkg name charset refused".into(),
        });
    }
    crate::cli_ux::banner("pkg", &format!("{eco}:{name}"));
    let vendor = cwd.join(".lyn-vendor").join(eco);
    fs::create_dir_all(&vendor).map_err(|e| Error::Compile {
        message: format!("mkdir .lyn-vendor: {e}"),
    })?;
    let spin_label = format!("{eco}:{name}");
    let res = crate::cli_ux::with_spinner(&spin_label, || -> Result<()> {
        match eco {
            "pip" => {
                let target = vendor.to_string_lossy().into_owned();
                crate::ffi_sandbox::run_capped(
                    "python3",
                    &[
                        "-m",
                        "pip",
                        "install",
                        "--disable-pip-version-check",
                        "--no-input",
                        "--target",
                        &target,
                        name,
                    ],
                    180_000,
                )?;
                Ok(())
            }
            "npm" => {
                let dir = vendor.to_string_lossy().into_owned();
                crate::ffi_sandbox::run_capped(
                    "npm",
                    &[
                        "install",
                        "--prefix",
                        &dir,
                        "--no-fund",
                        "--no-audit",
                        name,
                    ],
                    180_000,
                )?;
                Ok(())
            }
            other => Err(Error::Compile {
                message: format!("unknown ecosystem `{other}` (want pip|npm)"),
            }),
        }
    });
    match res {
        Ok(()) => {
            // #406: record foreign installs in `lyn.lock` so `pkg add` state
            // is tracked (best-effort; a lock write failure never fails the
            // install itself).
            record_foreign_install(cwd, eco, name, &vendor, spec);
            crate::cli_ux::ok(&format!("{eco}:{name}  {}", vendor.display()));
            Ok(String::new())
        }
        Err(e) => {
            crate::cli_ux::err(&format!("{eco}:{name}"));
            Err(e)
        }
    }
}

/// #406: best-effort version probe for a freshly vendored foreign package.
fn foreign_version(eco: &str, name: &str, vendor: &Path) -> String {
    if eco == "npm" {
        let pj = vendor.join("node_modules").join(name).join("package.json");
        if let Ok(txt) = fs::read_to_string(pj) {
            if let Ok(v) = serde_json::from_str::<serde_json::Value>(&txt) {
                if let Some(ver) = v.get("version").and_then(|v| v.as_str()) {
                    return ver.to_string();
                }
            }
        }
    } else {
        // pip: look for `<name>-<ver>.dist-info` (name normalized to `-`).
        if let Ok(rd) = fs::read_dir(vendor) {
            let flat = name.replace('_', "-").to_lowercase();
            for e in rd.flatten() {
                let n = e.file_name().to_string_lossy().into_owned();
                let stem = n.trim_end_matches(".dist-info");
                if !stem.contains('-') {
                    continue;
                }
                let (pkg, ver) = stem.split_once('-').unwrap_or(("", ""));
                if pkg.replace('_', "-").to_lowercase() == flat && !ver.is_empty() {
                    return ver.to_string();
                }
            }
        }
    }
    "*".into()
}

/// #406: append/merge a `lyn.lock` entry for a `pkg add` install.
fn record_foreign_install(cwd: &Path, eco: &str, name: &str, vendor: &Path, spec: &str) {
    let mut lock = read_lockfile(cwd).unwrap_or_default();
    lock.packages.insert(
        format!("{eco}:{name}"),
        LockedPkg {
            version: foreign_version(eco, name, vendor),
            source: spec.to_string(),
            path: vendor.display().to_string(),
        },
    );
    let _ = write_lockfile(cwd, &lock);
}

#[cfg(test)]
mod pkg_add_tests {
    use super::*;

    #[test]
    fn refuses_bad_name() {
        let err = pkg_add_foreign("pip:bad;rm", Path::new("/tmp")).unwrap_err();
        assert!(err.to_string().contains("charset") || err.to_string().contains("E541"), "{err}");
    }
}
