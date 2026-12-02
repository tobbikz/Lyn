//! Zap-compatible multi-engine dogfood host (postgres / mysql / sqlite CLIs).
//!
//! Reads `~/.config/zap/datasources.toml` (fallback `tui-ide`).
//! Exec via `psql` / `mysql` / `sqlite3` when present; soft-fail otherwise.

use std::cell::RefCell;
use std::fs;
use std::path::PathBuf;
use std::process::Command;

use lyn::error::{Error, Result};

#[derive(Debug, Clone)]
pub struct PgConn {
    pub id: String,
    pub name: String,
    /// Normalized: `postgres` | `mysql` | `sqlite` | other (unsupported exec).
    pub driver: String,
    pub host: String,
    pub port: u16,
    pub user: String,
    pub password: String,
    pub database: String,
    pub role: String,
    pub ssl_mode: String,
    pub read_only: bool,
}

impl Default for PgConn {
    fn default() -> Self {
        Self {
            id: "local".into(),
            name: "local".into(),
            driver: "postgres".into(),
            host: "127.0.0.1".into(),
            port: 5432,
            user: whoami(),
            password: String::new(),
            database: "db".into(),
            role: "admin".into(),
            ssl_mode: "prefer".into(),
            read_only: false,
        }
    }
}

fn normalize_driver(raw: &str) -> String {
    match raw.trim().to_ascii_lowercase().as_str() {
        "postgres" | "postgresql" | "pg" => "postgres".into(),
        "mysql" | "mariadb" => "mysql".into(),
        "sqlite" | "sqlite3" => "sqlite".into(),
        "redis" => "redis".into(),
        "mongo" | "mongodb" => "mongo".into(),
        "duckdb" => "duckdb".into(),
        "clickhouse" | "ch" => "clickhouse".into(),
        "mssql" | "sqlserver" => "mssql".into(),
        "elasticsearch" | "elastic" | "es" => "elasticsearch".into(),
        "trino" | "presto" => "trino".into(),
        "snowflake" | "sf" => "snowflake".into(),
        "bigquery" | "bq" => "bigquery".into(),
        other => other.to_string(),
    }
}

pub fn driver_supported(driver: &str) -> bool {
    matches!(
        driver,
        "postgres"
            | "mysql"
            | "sqlite"
            | "redis"
            | "mongo"
            | "duckdb"
            | "clickhouse"
            | "mssql"
            | "elasticsearch"
            | "trino"
            | "snowflake"
            | "bigquery"
    )
}

/// Dump Admin — product SSOT `app/ide_db/admin_tree.toml` `[capabilities]`.
pub fn driver_supports_dump_restore(driver: &str) -> bool {
    crate::admin_tree::supports_dump(driver)
}

/// Schema compare — product SSOT `admin_tree.toml` `[capabilities]`.
pub fn driver_supports_schema_compare(driver: &str) -> bool {
    crate::admin_tree::supports_compare(driver)
}

/// Primary CLI used for LivePool-class exec — product SSOT `[cli]` in admin_tree.toml.
pub fn driver_cli_tool(driver: &str) -> String {
    crate::admin_tree::driver_cli_tool(driver)
}

/// Session readiness for active source: CLI present (LivePool-class gate).
pub fn session_status() -> String {
    let c = load_primary_source();
    let tool = driver_cli_tool(&c.driver);
    if tool.is_empty() {
        return format!("{} · no CLI mapped", driver_display(&c.driver));
    }
    let path = resolve_cli(&tool);
    if !path.is_empty() {
        return format!("✓ · {} · {path}", driver_display(&c.driver));
    }
    // Cloud / HTTP engines: curl is an acceptable secondary exec path.
    if matches!(
        c.driver.as_str(),
        "snowflake" | "bigquery" | "elasticsearch" | "trino"
    ) {
        let curl = resolve_cli("curl");
        if !curl.is_empty() {
            return format!(
                "✓ · {} · curl fallback ({tool} missing)",
                driver_display(&c.driver)
            );
        }
    }
    format!(
        "✗ · {} · missing `{tool}` on PATH",
        driver_display(&c.driver)
    )
}

pub fn driver_display(driver: &str) -> String {
    crate::admin_tree::driver_display(driver)
}

#[derive(Debug, Clone, Default)]
struct QueryCache {
    meta: String,
    lines: Vec<String>,
    /// Structured grid (when psql output is parseable as a table).
    columns: Vec<String>,
    rows: Vec<Vec<String>>,
    health: String,
    databases: Vec<String>,
}

thread_local! {
    static CACHE: RefCell<QueryCache> = const { RefCell::new(QueryCache {
        meta: String::new(),
        lines: Vec::new(),
        columns: Vec::new(),
        rows: Vec::new(),
        health: String::new(),
        databases: Vec::new(),
    }) };
}

pub fn reset() {
    CACHE.with(|slot| {
        *slot.borrow_mut() = QueryCache::default();
    });
}

fn whoami() -> String {
    std::env::var("USER")
        .or_else(|_| std::env::var("USERNAME"))
        .unwrap_or_else(|_| "postgres".into())
}

fn home_dir() -> Option<PathBuf> {
    std::env::var_os("HOME").map(PathBuf::from)
}

fn config_candidates() -> Vec<PathBuf> {
    let mut out = Vec::new();
    if let Some(home) = home_dir() {
        out.push(home.join(".config/zap/datasources.toml"));
        out.push(home.join(".config/tui-ide/datasources.toml"));
    }
    out
}

/// Absolute path under `~/.config/zap/{name}` (creates dir).
pub fn config_path(name: &str) -> String {
    let home = home_dir().unwrap_or_else(|| PathBuf::from("."));
    let dir = home.join(".config/zap");
    let _ = fs::create_dir_all(&dir);
    let clean = name.trim().trim_start_matches('/');
    dir.join(clean).display().to_string()
}

/// Read `~/.config/zap/{name}`; empty string if missing.
pub fn read_config(name: &str) -> String {
    let path = config_path(name);
    fs::read_to_string(path).unwrap_or_default()
}

pub fn datasources_path() -> PathBuf {
    for path in config_candidates() {
        if path.exists() {
            return path;
        }
    }
    home_dir()
        .unwrap_or_else(|| PathBuf::from("."))
        .join(".config/zap/datasources.toml")
}

pub fn load_primary_source() -> PgConn {
    for path in config_candidates() {
        if let Ok(text) = fs::read_to_string(&path) {
            if let Some(c) = parse_datasources_toml(&text) {
                return c;
            }
        }
    }
    PgConn::default()
}

/// Rewrite the first `[[sources]]` block fields in place (preserves id and unknown keys).
pub fn save_primary_source(conn: &PgConn) -> Result<()> {
    let path = datasources_path();
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| Error::Runtime {
            message: format!("mkdir config: {e}"),
        })?;
    }
    let existing = fs::read_to_string(&path).unwrap_or_default();
    if existing.trim().is_empty() {
        let out = format!(
            "active_source = \"local\"\n\n[[sources]]\nid = \"local\"\nname = \"{}\"\ndriver = \"{}\"\nhost = \"{}\"\nport = {}\nuser = \"{}\"\npassword = \"{}\"\ndatabase = \"{}\"\nssl_mode = \"{}\"\nread_only = {}\nrole = \"{}\"\n",
            conn.name,
            conn.driver,
            conn.host,
            conn.port,
            conn.user,
            conn.password,
            conn.database,
            conn.ssl_mode,
            if conn.read_only { "true" } else { "false" },
            conn.role
        );
        fs::write(&path, out).map_err(|e| Error::Runtime {
            message: format!("write datasources: {e}"),
        })?;
        return Ok(());
    }
    let mut lines: Vec<String> = existing.lines().map(|l| l.to_string()).collect();
    let mut start = None;
    let mut end = lines.len();
    for (i, line) in lines.iter().enumerate() {
        if line.trim() == "[[sources]]" {
            if start.is_none() {
                start = Some(i);
            } else {
                end = i;
                break;
            }
        }
    }
    let Some(start) = start else {
        return Err(Error::Runtime {
            message: "datasources.toml has no [[sources]]".into(),
        });
    };
    let updates = [
        ("name", format!("name = \"{}\"", conn.name)),
        ("driver", format!("driver = \"{}\"", conn.driver)),
        ("host", format!("host = \"{}\"", conn.host)),
        ("port", format!("port = {}", conn.port)),
        ("user", format!("user = \"{}\"", conn.user)),
        ("password", format!("password = \"{}\"", conn.password)),
        ("database", format!("database = \"{}\"", conn.database)),
        ("ssl_mode", format!("ssl_mode = \"{}\"", conn.ssl_mode)),
        (
            "read_only",
            format!(
                "read_only = {}",
                if conn.read_only { "true" } else { "false" }
            ),
        ),
        ("role", format!("role = \"{}\"", conn.role)),
    ];
    for (key, value) in updates {
        let mut found = false;
        for line in lines.iter_mut().take(end).skip(start + 1) {
            if let Some((k, _)) = line.split_once('=') {
                if k.trim() == key {
                    *line = value.clone();
                    found = true;
                    break;
                }
            }
        }
        if !found {
            lines.insert(end, value);
            end += 1;
        }
    }
    let out = lines.join("\n") + "\n";
    fs::write(&path, out).map_err(|e| Error::Runtime {
        message: format!("write datasources: {e}"),
    })?;
    Ok(())
}

/// Apply `key=value` lines (from console edit form) onto primary source and save.
pub fn apply_conn_kv(text: &str) -> Result<String> {
    let mut c = load_primary_source();
    for line in text.lines() {
        let line = line.trim();
        if line.is_empty() || line.starts_with('#') || line.starts_with("--") {
            continue;
        }
        let Some((k, v)) = line.split_once('=') else {
            continue;
        };
        let k = k.trim();
        let v = v.trim().trim_matches('"');
        match k {
            "name" => c.name = v.into(),
            "host" => c.host = v.into(),
            "port" => c.port = v.parse().unwrap_or(c.port),
            "user" => c.user = v.into(),
            "password" => c.password = v.into(),
            "database" => c.database = v.into(),
            "ssl_mode" | "ssl" => c.ssl_mode = v.into(),
            "role" => c.role = v.into(),
            "driver" => c.driver = normalize_driver(v),
            "read_only" | "read-only" => c.read_only = matches!(v, "true" | "1" | "yes"),
            _ => {}
        }
    }
    save_primary_source(&c)?;
    Ok(format!("saved connection {} → {}", c.name, datasources_path().display()))
}

pub fn conn_edit_form() -> String {
    let c = load_primary_source();
    format!(
        "-- edit connection · F5 applies key=value lines\n\
name={}\n\
driver={}\n\
host={}\n\
port={}\n\
user={}\n\
password={}\n\
database={}\n\
ssl_mode={}\n\
role={}\n\
read_only={}\n",
        c.name,
        c.driver,
        c.host,
        c.port,
        c.user,
        c.password,
        c.database,
        c.ssl_mode,
        c.role,
        if c.read_only { "true" } else { "false" }
    )
}

fn parse_active_source_id(text: &str) -> Option<String> {
    for line in text.lines() {
        let line = line.trim();
        if let Some(rest) = line.strip_prefix("active_source") {
            let v = rest
                .trim()
                .trim_start_matches('=')
                .trim()
                .trim_matches('"');
            if !v.is_empty() {
                return Some(v.into());
            }
        }
    }
    None
}

pub fn parse_all_sources(text: &str) -> Vec<PgConn> {
    let mut out = Vec::new();
    let mut current: Option<PgConn> = None;
    let mut in_source = false;
    for line in text.lines() {
        let line = line.trim();
        if line.starts_with("[[sources]]") {
            if let Some(c) = current.take() {
                out.push(c);
            }
            current = Some(PgConn::default());
            in_source = true;
            continue;
        }
        if !in_source {
            continue;
        }
        if line.starts_with('[') {
            if let Some(c) = current.take() {
                out.push(c);
            }
            in_source = false;
            continue;
        }
        let Some(c) = current.as_mut() else {
            continue;
        };
        let Some((k, v)) = line.split_once('=') else {
            continue;
        };
        let k = k.trim();
        let v = v.trim().trim_matches('"');
        match k {
            "id" => c.id = v.into(),
            "name" => c.name = v.into(),
            "driver" => c.driver = normalize_driver(v),
            "host" => c.host = v.into(),
            "port" => c.port = v.parse().unwrap_or(c.port),
            "user" => c.user = v.into(),
            "password" => c.password = v.into(),
            "database" => c.database = v.into(),
            "file" => {
                if !v.is_empty() {
                    c.database = v.into();
                }
            }
            "role" => c.role = v.into(),
            "ssl_mode" => c.ssl_mode = v.into(),
            "read_only" => c.read_only = matches!(v, "true" | "1" | "yes"),
            _ => {}
        }
    }
    if let Some(c) = current {
        out.push(c);
    }
    out
}

fn parse_datasources_toml(text: &str) -> Option<PgConn> {
    let sources = parse_all_sources(text);
    if sources.is_empty() {
        return None;
    }
    if let Some(active) = parse_active_source_id(text) {
        if let Some(c) = sources.iter().find(|s| s.id == active || s.name == active) {
            return Some(c.clone());
        }
    }
    sources
        .iter()
        .find(|s| driver_supported(&s.driver))
        .cloned()
        .or_else(|| sources.into_iter().next())
}

pub fn load_all_sources() -> Vec<PgConn> {
    for path in config_candidates() {
        if let Ok(text) = fs::read_to_string(&path) {
            let list = parse_all_sources(&text);
            if !list.is_empty() {
                return list;
            }
        }
    }
    vec![PgConn::default()]
}

pub fn source_count() -> i64 {
    load_all_sources().len() as i64
}

pub fn source_at(i: i64) -> String {
    let list = load_all_sources();
    let Some(c) = list.get(i as usize) else {
        return String::new();
    };
    format!(
        "{} · {} · {}",
        c.name,
        driver_display(&c.driver),
        if c.driver == "sqlite" {
            c.database.clone()
        } else {
            format!("{}:{}/{}", c.host, c.port, c.database)
        }
    )
}

pub fn active_source_index() -> i64 {
    let list = load_all_sources();
    let primary = load_primary_source();
    list.iter()
        .position(|c| c.id == primary.id || c.name == primary.name)
        .unwrap_or(0) as i64
}

/// Set `active_source` in datasources.toml by index into [[sources]].
pub fn set_active_source_index(i: i64) -> Result<String> {
    let list = load_all_sources();
    let Some(c) = list.get(i as usize) else {
        return Err(Error::Runtime {
            message: format!("set_active_source: index {i} out of range"),
        });
    };
    let path = datasources_path();
    let text = fs::read_to_string(&path).unwrap_or_default();
    let id = if c.id.is_empty() {
        c.name.clone()
    } else {
        c.id.clone()
    };
    let mut out = String::new();
    let mut wrote = false;
    if text.trim().is_empty() {
        out.push_str(&format!("active_source = \"{id}\"\n"));
        wrote = true;
    } else {
        for line in text.lines() {
            let t = line.trim();
            if t.starts_with("active_source") {
                out.push_str(&format!("active_source = \"{id}\"\n"));
                wrote = true;
            } else {
                out.push_str(line);
                out.push('\n');
            }
        }
        if !wrote {
            out = format!("active_source = \"{id}\"\n{out}");
        }
    }
    fs::write(&path, out).map_err(|e| Error::Runtime {
        message: format!("set_active_source write: {e}"),
    })?;
    Ok(format!("active → {} ({})", c.name, driver_display(&c.driver)))
}

pub fn cycle_active_source() -> Result<String> {
    let n = source_count();
    if n <= 0 {
        return Ok("no sources".into());
    }
    let next = (active_source_index() + 1) % n;
    set_active_source_index(next)
}

/// Open a URL with xdg-open / open (best-effort).
pub fn open_url(url: &str) -> String {
    let url = url.trim();
    if url.is_empty() {
        return "open_url: empty".into();
    }
    let bin = if resolve_cli("xdg-open").is_empty() {
        resolve_cli("open")
    } else {
        resolve_cli("xdg-open")
    };
    if bin.is_empty() {
        return format!("open_url: no xdg-open; {url}");
    }
    match Command::new(&bin).arg(url).spawn() {
        Ok(_) => format!("opened {url}"),
        Err(e) => format!("open_url failed: {e}"),
    }
}

/// Run `tool` with newline-separated argv (no shell). Returns stdout or error text.
pub fn cli_run(tool: &str, argv_blob: &str) -> String {
    cli_run_env("", tool, argv_blob, "")
}

/// Like `cli_run`, but sets process cwd when `cwd` is non-empty.
pub fn cli_run_in(cwd: &str, tool: &str, argv_blob: &str) -> String {
    cli_run_env(cwd, tool, argv_blob, "")
}

/// `env_blob` lines: `KEY=value` (for PGPASSWORD / MYSQL_PWD). Prefixed `err:` on failure.
pub fn cli_run_env(cwd: &str, tool: &str, argv_blob: &str, env_blob: &str) -> String {
    let bin = resolve_cli(tool);
    if bin.is_empty() {
        return format!("err:{tool}: not found on PATH");
    }
    let args: Vec<&str> = argv_blob
        .lines()
        .map(|s| s.trim())
        .filter(|s| !s.is_empty())
        .collect();
    let mut cmd = Command::new(&bin);
    cmd.args(&args);
    let cwd = cwd.trim();
    if !cwd.is_empty() {
        cmd.current_dir(cwd);
    }
    for line in env_blob.lines() {
        let line = line.trim();
        if line.is_empty() {
            continue;
        }
        if let Some((k, v)) = line.split_once('=') {
            cmd.env(k.trim(), v);
        }
    }
    match cmd.output() {
        Ok(o) => {
            let stdout = String::from_utf8_lossy(&o.stdout).to_string();
            let stderr = String::from_utf8_lossy(&o.stderr).to_string();
            if !o.status.success() {
                let err = stderr.trim();
                if err.is_empty() {
                    return format!("err:{tool}: exit {}", o.status);
                }
                return format!("err:{err}");
            }
            let mut text = stdout.trim().to_string();
            if text.is_empty() {
                text = stderr.trim().to_string();
            }
            text
        }
        Err(e) => format!("err:{tool}: {e}"),
    }
}

/// Writable cache path for dumps/exports (`~/.cache/zap-lyn/{name}`).
pub fn cache_file(name: &str) -> String {
    let mut dir = std::env::temp_dir();
    if let Some(h) = std::env::var_os("HOME") {
        dir = PathBuf::from(h).join(".cache/zap-lyn");
        let _ = fs::create_dir_all(&dir);
    }
    dir.join(name).display().to_string()
}

/// List directory entries as `D\tname` / `F\tname` lines (sorted dirs first).
/// Skips `target`, `node_modules`, `.git`, `dist`, `build`.
pub fn fs_list_dir(path: &str) -> String {
    let path = path.trim();
    if path.is_empty() {
        return "fs_list_dir: empty path".into();
    }
    let rd = match fs::read_dir(path) {
        Ok(rd) => rd,
        Err(e) => return format!("fs_list_dir: {e}"),
    };
    let skip = ["target", "node_modules", ".git", "dist", "build", ".cache"];
    let mut dirs = Vec::new();
    let mut files = Vec::new();
    for ent in rd.flatten() {
        let name = ent.file_name().to_string_lossy().into_owned();
        if skip.iter().any(|s| *s == name) {
            continue;
        }
        let is_dir = ent.file_type().map(|t| t.is_dir()).unwrap_or(false);
        if is_dir {
            dirs.push(name);
        } else {
            files.push(name);
        }
    }
    dirs.sort_by_key(|a| a.to_lowercase());
    files.sort_by_key(|a| a.to_lowercase());
    let mut out = Vec::new();
    for d in dirs {
        out.push(format!("D\t{d}"));
    }
    for f in files {
        out.push(format!("F\t{f}"));
    }
    out.join("\n")
}

/// Ripgrep-compatible search via `rg` CLI. Lines: `path:line:text` (max `max_hits`).
pub fn ide_search_rg(root: &str, query: &str, max_hits: i64) -> String {
    let root = root.trim();
    let query = query.trim();
    if query.is_empty() {
        return String::new();
    }
    let max = if max_hits <= 0 { 50 } else { max_hits as usize };
    let out = cli_run_in(
        root,
        "rg",
        &format!("-n\n--no-heading\n--color=never\n--\n{query}\n."),
    );
    if out.starts_with("rg: not found") {
        return out;
    }
    out.lines().take(max).collect::<Vec<_>>().join("\n")
}

/// Dialect-aware identifier quoting for Studio mutations.
pub fn quote_ident(driver: &str, s: &str) -> String {
    match driver {
        "mysql" => format!("`{}`", s.replace('`', "``")),
        _ => format!("\"{}\"", s.replace('"', "\"\"")),
    }
}

fn tabs_to_pipes(text: &str) -> String {
    text.lines()
        .map(|l| {
            if l.contains('|') {
                l.to_string()
            } else if l.contains('\t') {
                format!("| {} |", l.split('\t').collect::<Vec<_>>().join(" | "))
            } else {
                l.to_string()
            }
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// Run SQL/command on the connection's driver CLI. Prefer this over raw `psql_on`.
pub(crate) fn sql_on(conn: &PgConn, sql: &str, tuples_only: bool) -> Result<String> {
    match conn.driver.as_str() {
        "postgres" => psql_on(conn, sql, tuples_only),
        "mysql" => mysql_on(conn, sql, tuples_only),
        "sqlite" => sqlite_on(conn, sql, tuples_only),
        "redis" => redis_on(conn, sql),
        "mongo" => mongo_on(conn, sql),
        "duckdb" => duckdb_on(conn, sql),
        "clickhouse" => clickhouse_on(conn, sql),
        "mssql" => mssql_on(conn, sql),
        "elasticsearch" | "trino" => http_engine_on(conn, sql),
        "snowflake" => snowflake_on(conn, sql),
        "bigquery" => bigquery_on(conn, sql),
        other => Err(Error::Runtime {
            message: format!("driver `{other}` exec not supported yet"),
        }),
    }
}

fn cli_output(mut cmd: Command, tool: &str) -> Result<String> {
    let out = cmd.output().map_err(|e| Error::Runtime {
        message: format!("{tool} spawn failed: {e}"),
    })?;
    if !out.status.success() {
        let err = String::from_utf8_lossy(&out.stderr);
        let stdout = String::from_utf8_lossy(&out.stdout);
        let msg = if err.trim().is_empty() {
            stdout.trim().to_string()
        } else {
            err.trim().to_string()
        };
        return Err(Error::Runtime {
            message: format!("{tool} error: {msg}"),
        });
    }
    let mut text = String::from_utf8_lossy(&out.stdout).trim_end().to_string();
    if text.is_empty() {
        text = String::from_utf8_lossy(&out.stderr).trim_end().to_string();
    }
    Ok(text)
}

fn redis_on(conn: &PgConn, line: &str) -> Result<String> {
    let bin = resolve_cli("redis-cli");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "redis-cli not found on PATH".into(),
        });
    }
    let mut cmd = Command::new(&bin);
    cmd.arg("-h").arg(&conn.host);
    if conn.port > 0 {
        cmd.arg("-p").arg(conn.port.to_string());
    }
    if !conn.password.is_empty() {
        cmd.arg("-a").arg(&conn.password);
    }
    if let Ok(db) = conn.database.parse::<u16>() {
        cmd.arg("-n").arg(db.to_string());
    }
    let args: Vec<&str> = line.split_whitespace().filter(|s| !s.is_empty()).collect();
    if args.is_empty() {
        cmd.arg("PING");
    } else {
        cmd.args(&args);
    }
    cli_output(cmd, "redis-cli")
}

fn mongo_on(conn: &PgConn, js: &str) -> Result<String> {
    let bin = resolve_cli("mongosh");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "mongosh not found on PATH".into(),
        });
    }
    let mut cmd = Command::new(&bin);
    cmd.arg("--quiet");
    let host = if conn.port > 0 {
        format!("{}:{}", conn.host, conn.port)
    } else {
        conn.host.clone()
    };
    cmd.arg("--host").arg(host);
    if !conn.database.is_empty() {
        cmd.arg(conn.database.clone());
    }
    if !conn.user.is_empty() {
        cmd.arg("-u").arg(&conn.user);
    }
    if !conn.password.is_empty() {
        cmd.arg("-p").arg(&conn.password);
    }
    let expr = if js.trim().is_empty() {
        "db.runCommand({ping:1})".into()
    } else {
        js.to_string()
    };
    cmd.arg("--eval").arg(expr);
    cli_output(cmd, "mongosh")
}

fn duckdb_on(conn: &PgConn, sql: &str) -> Result<String> {
    let bin = resolve_cli("duckdb");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "duckdb not found on PATH".into(),
        });
    }
    let path = if !conn.database.is_empty() {
        conn.database.as_str()
    } else if !conn.host.is_empty() && conn.host != "127.0.0.1" {
        conn.host.as_str()
    } else {
        ":memory:"
    };
    let mut cmd = Command::new(&bin);
    cmd.arg(path).arg("-c").arg(if sql.trim().is_empty() {
        "SELECT 1"
    } else {
        sql
    });
    cli_output(cmd, "duckdb")
}

fn clickhouse_on(conn: &PgConn, sql: &str) -> Result<String> {
    let bin = resolve_cli("clickhouse-client");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "clickhouse-client not found on PATH".into(),
        });
    }
    let mut cmd = Command::new(&bin);
    cmd.arg("--host").arg(&conn.host);
    if conn.port > 0 {
        cmd.arg("--port").arg(conn.port.to_string());
    }
    if !conn.user.is_empty() {
        cmd.arg("--user").arg(&conn.user);
    }
    if !conn.password.is_empty() {
        cmd.arg("--password").arg(&conn.password);
    }
    if !conn.database.is_empty() {
        cmd.arg("--database").arg(&conn.database);
    }
    cmd.arg("--query").arg(if sql.trim().is_empty() {
        "SELECT 1"
    } else {
        sql
    });
    cli_output(cmd, "clickhouse-client")
}

fn mssql_on(conn: &PgConn, sql: &str) -> Result<String> {
    let bin = resolve_cli("sqlcmd");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "sqlcmd not found on PATH".into(),
        });
    }
    let server = if conn.port > 0 {
        format!("{},{}", conn.host, conn.port)
    } else {
        conn.host.clone()
    };
    let mut cmd = Command::new(&bin);
    cmd.arg("-S").arg(server);
    if !conn.user.is_empty() {
        cmd.arg("-U").arg(&conn.user);
    }
    if !conn.password.is_empty() {
        cmd.arg("-P").arg(&conn.password);
    }
    if !conn.database.is_empty() {
        cmd.arg("-d").arg(&conn.database);
    }
    cmd.arg("-Q").arg(if sql.trim().is_empty() {
        "SELECT 1"
    } else {
        sql
    });
    cli_output(cmd, "sqlcmd")
}

fn snowflake_on(conn: &PgConn, sql: &str) -> Result<String> {
    let q = if sql.trim().is_empty() {
        "SELECT 1"
    } else {
        sql
    };
    // Prefer snowsql when present; else curl SQL API if host looks like an endpoint.
    let snowsql = resolve_cli("snowsql");
    if !snowsql.is_empty() {
        let mut cmd = Command::new(&snowsql);
        if !conn.host.is_empty() && conn.host != "127.0.0.1" {
            cmd.arg("-a").arg(&conn.host);
        } else if let Ok(acct) = std::env::var("SNOWFLAKE_ACCOUNT") {
            cmd.arg("-a").arg(acct);
        }
        if !conn.user.is_empty() {
            cmd.arg("-u").arg(&conn.user);
        }
        if !conn.database.is_empty() {
            cmd.arg("-d").arg(&conn.database);
        }
        if !conn.password.is_empty() {
            cmd.env("SNOWSQL_PWD", &conn.password);
        } else if let Ok(p) = std::env::var("SNOWFLAKE_PASSWORD") {
            cmd.env("SNOWSQL_PWD", p);
        }
        cmd.arg("-q").arg(q);
        cmd.arg("-o").arg("output_format=tsv");
        cmd.arg("-o").arg("friendly=false");
        cmd.arg("-o").arg("header=false");
        return cli_output(cmd, "snowsql");
    }
    if conn.host.is_empty() {
        return Err(Error::Runtime {
            message: "snowflake: install snowsql or set host for SQL API".into(),
        });
    }
    let curl = resolve_cli("curl");
    if curl.is_empty() {
        return Err(Error::Runtime {
            message: "snowflake: need snowsql or curl".into(),
        });
    }
    let port = if conn.port == 0 { 443 } else { conn.port };
    let base = if conn.host.starts_with("http://") || conn.host.starts_with("https://") {
        conn.host.trim_end_matches('/').to_string()
    } else {
        let scheme = if port == 443 { "https" } else { "http" };
        format!("{scheme}://{}:{port}", conn.host)
    };
    let url = format!("{base}/api/v2/statements");
    let token = if !conn.password.is_empty() {
        conn.password.clone()
    } else {
        std::env::var("SNOWFLAKE_TOKEN").unwrap_or_default()
    };
    let body = format!(r#"{{"statement":{},"timeout":60}}"#, serde_json_string(q));
    let mut cmd = Command::new(&curl);
    cmd.arg("-sS").arg("-X").arg("POST").arg(&url);
    cmd.arg("-H").arg("Content-Type: application/json");
    if !token.is_empty() {
        cmd.arg("-H").arg(format!("Authorization: Bearer {token}"));
    }
    cmd.arg("-d").arg(body);
    cli_output(cmd, "curl-snowflake")
}

fn bigquery_on(conn: &PgConn, sql: &str) -> Result<String> {
    let q = if sql.trim().is_empty() {
        "SELECT 1"
    } else {
        sql
    };
    let project = if !conn.database.is_empty() {
        conn.database.clone()
    } else {
        std::env::var("BIGQUERY_PROJECT")
            .or_else(|_| std::env::var("GOOGLE_CLOUD_PROJECT"))
            .unwrap_or_default()
    };
    let bq = resolve_cli("bq");
    if !bq.is_empty() {
        let mut cmd = Command::new(&bq);
        cmd.arg("query").arg("--nouse_legacy_sql").arg("--format=csv");
        if !project.is_empty() {
            cmd.arg(format!("--project_id={project}"));
        }
        cmd.arg(q);
        return cli_output(cmd, "bq");
    }
    // Soft message when CLI missing — config probe path for Studio.
    if project.is_empty() && conn.host.is_empty() {
        return Err(Error::Runtime {
            message: "bigquery: set database=project and install `bq`, or BIGQUERY_ACCESS_TOKEN + curl REST"
                .into(),
        });
    }
    let curl = resolve_cli("curl");
    if curl.is_empty() {
        return Err(Error::Runtime {
            message: "bigquery: need bq or curl".into(),
        });
    }
    let token = std::env::var("BIGQUERY_ACCESS_TOKEN").unwrap_or_default();
    if token.is_empty() {
        return Err(Error::Runtime {
            message: "bigquery: set BIGQUERY_ACCESS_TOKEN or install bq".into(),
        });
    }
    let proj = if project.is_empty() {
        "default".into()
    } else {
        project
    };
    let url = format!("https://bigquery.googleapis.com/bigquery/v2/projects/{proj}/queries");
    let body = format!(r#"{{"query":{},"useLegacySql":false}}"#, serde_json_string(q));
    let mut cmd = Command::new(&curl);
    cmd.arg("-sS")
        .arg("-X")
        .arg("POST")
        .arg(&url)
        .arg("-H")
        .arg("Content-Type: application/json")
        .arg("-H")
        .arg(format!("Authorization: Bearer {token}"))
        .arg("-d")
        .arg(body);
    cli_output(cmd, "curl-bigquery")
}

fn serde_json_string(s: &str) -> String {
    let mut out = String::from('"');
    for c in s.chars() {
        match c {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

fn http_engine_on(conn: &PgConn, line: &str) -> Result<String> {
    let bin = resolve_cli("curl");
    if bin.is_empty() {
        return Err(Error::Runtime {
            message: "curl not found on PATH".into(),
        });
    }
    let scheme = if conn.ssl_mode == "require" || conn.ssl_mode == "verify-full" {
        "https"
    } else {
        "http"
    };
    let port = if conn.port > 0 {
        conn.port
    } else if conn.driver == "elasticsearch" {
        9200
    } else {
        8080
    };
    let base = format!("{scheme}://{}:{port}", conn.host);
    let line = line.trim();
    let (method, url, body) = if line.is_empty() {
        (
            "GET",
            if conn.driver == "trino" {
                format!("{base}/v1/info")
            } else {
                format!("{base}/")
            },
            String::new(),
        )
    } else if let Some(rest) = line.strip_prefix("GET ") {
        ("GET", format!("{base}{}", rest.trim_start()), String::new())
    } else if let Some(rest) = line.strip_prefix("POST ") {
        let (path, body) = rest.split_once('\n').unwrap_or((rest, ""));
        ("POST", format!("{base}{}", path.trim()), body.to_string())
    } else if let Some(rest) = line.strip_prefix("PUT ") {
        let (path, body) = rest.split_once('\n').unwrap_or((rest, ""));
        ("PUT", format!("{base}{}", path.trim()), body.to_string())
    } else if let Some(rest) = line.strip_prefix("DELETE ") {
        ("DELETE", format!("{base}{}", rest.trim_start()), String::new())
    } else if conn.driver == "trino" {
        ("POST", format!("{base}/v1/statement"), line.to_string())
    } else {
        ("GET", format!("{base}/"), String::new())
    };
    let mut cmd = Command::new(&bin);
    cmd.arg("-sS").arg("-X").arg(method).arg(&url);
    if !body.is_empty() {
        cmd.arg("-H").arg("Content-Type: application/json").arg("-d").arg(body);
    }
    if !conn.user.is_empty() || !conn.password.is_empty() {
        cmd.arg("-u")
            .arg(format!("{}:{}", conn.user, conn.password));
    }
    cli_output(cmd, "curl")
}

/// Back-compat: routes non-PG supported drivers through [`sql_on`].
pub(crate) fn psql_on(conn: &PgConn, sql: &str, tuples_only: bool) -> Result<String> {
    if conn.driver != "postgres" {
        return sql_on(conn, sql, tuples_only);
    }
    let mut cmd = Command::new("psql");
    cmd.arg("-h")
        .arg(&conn.host)
        .arg("-p")
        .arg(conn.port.to_string())
        .arg("-U")
        .arg(&conn.user)
        .arg("-d")
        .arg(&conn.database)
        .arg("-v")
        .arg("ON_ERROR_STOP=1")
        .arg("-P")
        .arg("pager=off");
    if tuples_only {
        cmd.arg("-At");
    }
    cmd.arg("-c").arg(sql);
    if !conn.password.is_empty() {
        cmd.env("PGPASSWORD", &conn.password);
    }
    let out = cmd.output().map_err(|e| Error::Runtime {
        message: format!("psql spawn failed: {e}"),
    })?;
    if !out.status.success() {
        let err = String::from_utf8_lossy(&out.stderr);
        return Err(Error::Runtime {
            message: format!("psql error: {err}"),
        });
    }
    Ok(String::from_utf8_lossy(&out.stdout).trim_end().to_string())
}

fn mysql_on(conn: &PgConn, sql: &str, tuples_only: bool) -> Result<String> {
    let mut cmd = Command::new("mysql");
    cmd.arg("-h")
        .arg(&conn.host)
        .arg("-P")
        .arg(conn.port.to_string())
        .arg("-u")
        .arg(&conn.user)
        .arg(format!("--database={}", conn.database));
    if tuples_only {
        cmd.arg("-N").arg("-B");
    } else {
        cmd.arg("-t");
    }
    cmd.arg("-e").arg(sql);
    if !conn.password.is_empty() {
        cmd.env("MYSQL_PWD", &conn.password);
    }
    let out = cmd.output().map_err(|e| Error::Runtime {
        message: format!("mysql spawn failed: {e}"),
    })?;
    if !out.status.success() {
        let err = String::from_utf8_lossy(&out.stderr);
        return Err(Error::Runtime {
            message: format!("mysql error: {err}"),
        });
    }
    let text = String::from_utf8_lossy(&out.stdout).trim_end().to_string();
    Ok(if tuples_only {
        text
    } else {
        tabs_to_pipes(&text)
    })
}

fn sqlite_on(conn: &PgConn, sql: &str, tuples_only: bool) -> Result<String> {
    let path = if conn.database.is_empty() {
        &conn.host
    } else {
        &conn.database
    };
    let mut cmd = Command::new("sqlite3");
    if tuples_only {
        cmd.arg("-separator").arg("|");
    } else {
        cmd.arg("-header").arg("-separator").arg("|");
    }
    cmd.arg(path).arg(sql);
    let out = cmd.output().map_err(|e| Error::Runtime {
        message: format!("sqlite3 spawn failed: {e}"),
    })?;
    if !out.status.success() {
        let err = String::from_utf8_lossy(&out.stderr);
        return Err(Error::Runtime {
            message: format!("sqlite3 error: {err}"),
        });
    }
    let text = String::from_utf8_lossy(&out.stdout).trim_end().to_string();
    if tuples_only {
        return Ok(text);
    }
    // Make pipe table parseable: header + separator + rows.
    let mut lines = text.lines().map(|l| l.to_string()).collect::<Vec<_>>();
    if lines.len() >= 2 {
        let cols = lines[0].matches('|').count() + 1;
        let sep = std::iter::repeat("---")
            .take(cols)
            .collect::<Vec<_>>()
            .join("|");
        lines.insert(1, sep);
        let body = lines
            .iter()
            .map(|l| format!("| {l} |"))
            .collect::<Vec<_>>()
            .join("\n");
        Ok(body)
    } else {
        Ok(tabs_to_pipes(&text))
    }
}

pub fn ping() -> Result<String> {
    let c = load_primary_source();
    let sess = session_status();
    if sess.starts_with('✗') {
        CACHE.with(|slot| slot.borrow_mut().health = "✗".into());
        return Err(Error::Runtime { message: sess });
    }
    let probe = match c.driver.as_str() {
        "redis" => "PING".into(),
        "mongo" => "db.runCommand({ping:1})".into(),
        "elasticsearch" | "trino" => String::new(),
        other => crate::packs::probe_sql(other),
    };
    match sql_on(&c, &probe, true) {
        Ok(row) => {
            let msg = format!(
                "✓ · {} · {}",
                row.lines().next().unwrap_or("ok"),
                driver_cli_tool(&c.driver)
            );
            CACHE.with(|slot| slot.borrow_mut().health = "✓".into());
            Ok(msg)
        }
        Err(e) => {
            CACHE.with(|slot| slot.borrow_mut().health = "✗".into());
            Err(e)
        }
    }
}

pub fn source_row(selected: bool) -> String {
    let c = load_primary_source();
    let health = health_badge();
    let mark = if selected { "●" } else { "○" };
    let where_ = if c.driver == "sqlite" {
        c.database.clone()
    } else {
        format!("{}:{}/{}", c.host, c.port, c.database)
    };
    format!(
        "{mark} {health} {} · {} · {where_}",
        c.name,
        driver_display(&c.driver)
    )
}

pub fn sources_label() -> String {
    let c = load_primary_source();
    let where_ = if c.driver == "sqlite" {
        c.database.clone()
    } else {
        format!("{}:{}/{}", c.host, c.port, c.database)
    };
    format!("{} · {} · {where_}", c.name, driver_display(&c.driver))
}

pub fn conn_name() -> String {
    load_primary_source().name
}

pub fn conn_prop(key: &str) -> String {
    let c = load_primary_source();
    match key {
        "name" => c.name,
        "driver" => driver_display(&c.driver).into(),
        "role" => c.role,
        "read-only" | "read_only" => {
            if c.read_only {
                "yes".into()
            } else {
                "no".into()
            }
        }
        "host" => c.host,
        "port" => c.port.to_string(),
        "user" => c.user,
        "password" => c.password,
        "database" => c.database,
        "ssl" | "ssl_mode" => c.ssl_mode,
        "where" => format!("{}:{}", c.host, c.port),
        "summary" => format!("{} · {}:{}", driver_display(&c.driver), c.host, c.port),
        _ => String::new(),
    }
}

/// Refresh database catalog into cache (Explorer tree).
pub fn refresh_databases() -> Result<i64> {
    let c = load_primary_source();
    let dbs: Vec<String> = match c.driver.as_str() {
        "postgres" => {
            let sql = crate::packs::pg_databases().ok_or_else(|| Error::Runtime {
                message: "missing explorer pack pg_databases".into(),
            })?;
            let text = sql_on(&c, &sql, true)?;
            text.lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect()
        }
        "mysql" => {
            let text = sql_on(&c, "SHOW DATABASES", true)?;
            text.lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect()
        }
        "sqlite" => vec![if c.database.is_empty() {
            "main".into()
        } else {
            c.database.clone()
        }],
        "redis" => vec![if c.database.is_empty() {
            "0".into()
        } else {
            c.database.clone()
        }],
        "mongo" => {
            let text = sql_on(&c, "db.adminCommand({listDatabases:1}).databases.map(d=>d.name).join('\\n')", true)
                .unwrap_or_default();
            let mut dbs: Vec<String> = text
                .lines()
                .map(|s| s.trim().trim_matches('"').to_string())
                .filter(|s| !s.is_empty())
                .collect();
            if dbs.is_empty() {
                dbs.push(if c.database.is_empty() {
                    "admin".into()
                } else {
                    c.database.clone()
                });
            }
            dbs
        }
        "duckdb" => vec![if c.database.is_empty() {
            "memory".into()
        } else {
            c.database.clone()
        }],
        "clickhouse" => {
            let text = sql_on(&c, "SHOW DATABASES", true).unwrap_or_default();
            let mut dbs: Vec<_> = text
                .lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            if dbs.is_empty() {
                dbs.push(c.database.clone());
            }
            dbs
        }
        "mssql" => {
            let sql = crate::packs::mssql_databases().unwrap_or_default();
            if sql.is_empty() {
                return Err(Error::Runtime { message: "missing explorer pack mssql_databases".into() });
            }
            let text = sql_on(&c, &sql, true).unwrap_or_default();
            let mut dbs: Vec<_> = text
                .lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            if dbs.is_empty() {
                dbs.push(c.database.clone());
            }
            dbs
        }
        "elasticsearch" => vec!["_cluster".into()],
        "trino" => {
            let text = sql_on(&c, "SHOW CATALOGS", true).unwrap_or_default();
            let mut dbs: Vec<_> = text
                .lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            if dbs.is_empty() {
                dbs.push("hive".into());
            }
            dbs
        }
        "snowflake" => {
            let text = sql_on(&c, "SHOW DATABASES", true).unwrap_or_default();
            let mut dbs: Vec<_> = text
                .lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty() && !s.eq_ignore_ascii_case("name"))
                .collect();
            if dbs.is_empty() {
                dbs.push(if c.database.is_empty() {
                    "SNOWFLAKE".into()
                } else {
                    c.database.clone()
                });
            }
            dbs
        }
        "bigquery" => vec![if c.database.is_empty() {
            "project".into()
        } else {
            c.database.clone()
        }],
        other => {
            return Err(Error::Runtime {
                message: format!("refresh databases: driver `{other}` not supported"),
            });
        }
    };
    let n = dbs.len() as i64;
    CACHE.with(|slot| slot.borrow_mut().databases = dbs);
    Ok(n)
}

pub fn db_count() -> i64 {
    CACHE.with(|slot| {
        let n = slot.borrow().databases.len() as i64;
        if n == 0 {
            let _ = refresh_databases();
            slot.borrow().databases.len() as i64
        } else {
            n
        }
    })
}

pub fn db_name(i: i64) -> String {
    CACHE.with(|slot| {
        slot.borrow()
            .databases
            .get(i as usize)
            .cloned()
            .unwrap_or_default()
    })
}

pub fn store_query_result(source_name: &str, text: &str) {
    let mut lines: Vec<String> = text
        .lines()
        .map(|l| l.to_string())
        .filter(|l| !l.is_empty())
        .collect();
    let mut row_note = String::new();
    if let Some(last) = lines.last() {
        if last.starts_with('(') && last.contains("row") {
            row_note = last.clone();
            lines.pop();
        }
    }
    let meta = if row_note.is_empty() {
        format!("ok · {source_name}")
    } else {
        format!("{row_note} · {source_name}")
    };
    let (columns, rows) = parse_psql_table(&lines);
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        g.meta = meta;
        g.lines = lines;
        g.columns = columns;
        g.rows = rows;
        g.health = "✓".into();
    });
}

/// Structured grid result (schema-diff / data-compare).
pub fn store_grid_result(meta: &str, columns: &[String], rows: Vec<Vec<String>>) {
    let n = rows.len();
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        g.meta = format!("{meta} · ({n} row{})", if n == 1 { "" } else { "s" });
        g.columns = columns.to_vec();
        g.rows = rows;
        g.lines = Vec::new();
        g.health = "✓".into();
    });
}

/// Run SQL on active source; tuples-only text (or `err:…`).
pub fn sql_text(sql: &str) -> String {
    let c = load_primary_source();
    match sql_on(&c, sql, true) {
        Ok(s) => s,
        Err(e) => format!("err:{e}"),
    }
}

/// Run SQL against `database` (no-op switch for sqlite).
pub fn sql_text_db(database: &str, sql: &str) -> String {
    let mut c = load_primary_source();
    if !database.is_empty() && c.driver != "sqlite" {
        c.database = database.to_string();
    }
    match sql_on(&c, sql, true) {
        Ok(s) => s,
        Err(e) => format!("err:{e}"),
    }
}

/// Filled compare pack SQL for active driver (`list_tables` / `columns` / …).
pub fn compare_pack_sql(kind: &str, schema: &str, table: &str, extra: &str) -> String {
    let d = load_primary_source().driver;
    let out = match kind {
        "list_tables" => crate::packs::compare_list_tables(&d, schema),
        "columns" => crate::packs::compare_columns(&d, schema, table),
        "indexes" => crate::packs::compare_indexes(&d, schema),
        "fk" => crate::packs::compare_fk(&d, schema),
        "constraints" => crate::packs::compare_constraints(&d, schema, extra),
        "checks" => crate::packs::compare_checks(&d, schema),
        _ => None,
    };
    out.unwrap_or_default()
}

/// TSV rows `change\\tobject\\tleft\\tright` → result grid.
pub fn store_diff_tsv(meta: &str, tsv: &str) -> i64 {
    let mut rows = Vec::new();
    for line in tsv.lines() {
        let line = line.trim();
        if line.is_empty() {
            continue;
        }
        let cols: Vec<String> = line.split('\t').map(|s| s.to_string()).collect();
        if cols.len() >= 4 {
            rows.push(vec![
                cols[0].clone(),
                cols[1].clone(),
                cols[2].clone(),
                cols[3].clone(),
            ]);
        }
    }
    let n = rows.len() as i64;
    store_grid_result(
        meta,
        &[
            "change".into(),
            "object".into(),
            "left".into(),
            "right".into(),
        ],
        rows,
    );
    n
}

/// Append a copy of the active `[[sources]]` block with a new id/name.
pub fn duplicate_active_source() -> Result<String> {
    let path = datasources_path();
    let text = fs::read_to_string(&path).unwrap_or_default();
    if text.trim().is_empty() {
        return Err(Error::Runtime {
            message: "duplicate: no datasources.toml".into(),
        });
    }
    let active = load_primary_source();
    let base_id = if active.id.is_empty() {
        active.name.clone()
    } else {
        active.id.clone()
    };
    let new_id = format!("{base_id}-copy");
    let new_name = format!("{} (copy)", active.name);
    let block = format!(
        "\n[[sources]]\nid = \"{new_id}\"\nname = \"{new_name}\"\ndriver = \"{}\"\nhost = \"{}\"\nport = {}\nuser = \"{}\"\npassword = \"{}\"\ndatabase = \"{}\"\nssl_mode = \"{}\"\nread_only = {}\nrole = \"{}\"\n",
        active.driver,
        active.host,
        active.port,
        active.user,
        active.password,
        active.database,
        active.ssl_mode,
        if active.read_only { "true" } else { "false" },
        active.role
    );
    let mut out = text;
    if !out.ends_with('\n') {
        out.push('\n');
    }
    out.push_str(&block);
    fs::write(&path, out).map_err(|e| Error::Runtime {
        message: format!("duplicate write: {e}"),
    })?;
    Ok(format!("duplicated → {new_id} ({new_name})"))
}

/// Remove the active `[[sources]]` block (requires ≥2 sources).
pub fn delete_active_source() -> Result<String> {
    let path = datasources_path();
    let text = fs::read_to_string(&path).unwrap_or_default();
    let sources = parse_all_sources(&text);
    if sources.len() < 2 {
        return Err(Error::Runtime {
            message: "delete: refuse — only one source left".into(),
        });
    }
    let active = load_primary_source();
    let active_id = if active.id.is_empty() {
        active.name.clone()
    } else {
        active.id.clone()
    };

    let mut lines: Vec<String> = text.lines().map(|l| l.to_string()).collect();
    let mut ranges: Vec<(usize, usize)> = Vec::new();
    let mut start = None;
    for (i, line) in lines.iter().enumerate() {
        if line.trim() == "[[sources]]" {
            if let Some(s) = start {
                ranges.push((s, i));
            }
            start = Some(i);
        }
    }
    if let Some(s) = start {
        ranges.push((s, lines.len()));
    }

    let mut remove: Option<(usize, usize)> = None;
    for (s, e) in ranges {
        let block = &lines[s..e];
        let mut id = String::new();
        let mut name = String::new();
        for line in block {
            let t = line.trim();
            if let Some(rest) = t.strip_prefix("id") {
                id = rest
                    .trim()
                    .trim_start_matches('=')
                    .trim()
                    .trim_matches('"')
                    .to_string();
            }
            if let Some(rest) = t.strip_prefix("name") {
                name = rest
                    .trim()
                    .trim_start_matches('=')
                    .trim()
                    .trim_matches('"')
                    .to_string();
            }
        }
        if id == active_id || name == active_id || name == active.name || id == active.name {
            remove = Some((s, e));
            break;
        }
    }
    let Some((s, e)) = remove else {
        return Err(Error::Runtime {
            message: format!("delete: source {active_id} not found in file"),
        });
    };
    lines.drain(s..e);
    let remaining = parse_all_sources(&lines.join("\n"));
    let next_id = remaining
        .first()
        .map(|c| {
            if c.id.is_empty() {
                c.name.clone()
            } else {
                c.id.clone()
            }
        })
        .unwrap_or_else(|| "local".into());
    let mut out = String::new();
    let mut wrote_active = false;
    for line in &lines {
        let t = line.trim();
        if t.starts_with("active_source") {
            out.push_str(&format!("active_source = \"{next_id}\"\n"));
            wrote_active = true;
        } else {
            out.push_str(line);
            out.push('\n');
        }
    }
    if !wrote_active {
        out = format!("active_source = \"{next_id}\"\n{out}");
    }
    fs::write(&path, out).map_err(|e| Error::Runtime {
        message: format!("delete write: {e}"),
    })?;
    Ok(format!("deleted {active_id} · active → {next_id}"))
}

/// Best-effort parse of `psql` aligned / pipe tables into columns + rows.
fn parse_psql_table(lines: &[String]) -> (Vec<String>, Vec<Vec<String>>) {
    if lines.is_empty() {
        return (Vec::new(), Vec::new());
    }
    // Prefer header | sep | data when pipes present.
    let pipe_lines: Vec<&String> = lines.iter().filter(|l| l.contains('|')).collect();
    if pipe_lines.len() >= 2 {
        let header = split_cells(pipe_lines[0]);
        let mut rows = Vec::new();
        for l in pipe_lines.iter().skip(1) {
            let t = l.trim();
            if t.chars().all(|c| matches!(c, '-' | '+' | '|' | ' ' | ':')) {
                continue;
            }
            let cells = split_cells(l);
            if cells.iter().all(|c| c.is_empty()) {
                continue;
            }
            rows.push(cells);
        }
        if !header.is_empty() {
            return (header, rows);
        }
    }
    (Vec::new(), Vec::new())
}

fn split_cells(line: &str) -> Vec<String> {
    let raw: Vec<String> = line.split('|').map(|c| c.trim().to_string()).collect();
    if raw.len() >= 2
        && raw.first().is_some_and(|s| s.is_empty())
        && raw.last().is_some_and(|s| s.is_empty())
    {
        raw[1..raw.len() - 1].to_vec()
    } else if raw.len() >= 2 && raw.first().is_some_and(|s| s.is_empty()) {
        raw[1..].to_vec()
    } else {
        raw
    }
}

pub fn result_columns() -> Vec<String> {
    CACHE.with(|slot| slot.borrow().columns.clone())
}

pub fn result_row_count() -> i64 {
    CACHE.with(|slot| slot.borrow().rows.len() as i64)
}

pub fn result_row(i: i64) -> Vec<String> {
    CACHE.with(|slot| {
        slot.borrow()
            .rows
            .get(i as usize)
            .cloned()
            .unwrap_or_default()
    })
}

pub fn result_has_grid() -> bool {
    CACHE.with(|slot| !slot.borrow().columns.is_empty())
}

/// Patch one cell in the structured grid (Studio inline edit preview).
pub fn set_result_cell(row: i64, col: i64, value: &str) -> bool {
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        let Some(r) = g.rows.get_mut(row as usize) else {
            return false;
        };
        let Some(cell) = r.get_mut(col as usize) else {
            return false;
        };
        *cell = value.to_string();
        true
    })
}

/// Append a blank row (INSERT draft). Returns new row index, or -1.
pub fn result_append_blank_row() -> i64 {
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        if g.columns.is_empty() {
            return -1;
        }
        let n = g.columns.len();
        g.rows.push(vec![String::new(); n]);
        (g.rows.len() as i64) - 1
    })
}

/// Remove a grid row. Returns true if removed.
pub fn result_remove_row(row: i64) -> bool {
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        if row < 0 || row as usize >= g.rows.len() {
            return false;
        }
        g.rows.remove(row as usize);
        true
    })
}

/// Insert a full row at `row` (undo delete). Returns false if col count mismatches.
pub fn result_insert_row(row: i64, cells: &[String]) -> bool {
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        if g.columns.is_empty() || cells.len() != g.columns.len() {
            return false;
        }
        let idx = (row as usize).min(g.rows.len());
        g.rows.insert(idx, cells.to_vec());
        true
    })
}

/// Truncate grid to `n` rows (undo insert).
pub fn result_truncate_rows(n: i64) -> bool {
    CACHE.with(|slot| {
        let mut g = slot.borrow_mut();
        if n < 0 || n as usize > g.rows.len() {
            return false;
        }
        g.rows.truncate(n as usize);
        true
    })
}

pub fn exec(sql: &str) -> Result<i64> {
    let c = load_primary_source();
    match sql_on(&c, sql, false) {
        Ok(text) => store_query_result(&c.name, &text),
        Err(e) => store_query_result(&c.name, &format!("{e}")),
    }
    Ok(line_count())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn quote_ident_is_dialect_aware() {
        assert_eq!(quote_ident("postgres", "a\"b"), "\"a\"\"b\"");
        assert_eq!(quote_ident("mysql", "a`b"), "`a``b`");
        assert_eq!(quote_ident("sqlite", "t"), "\"t\"");
    }

    #[test]
    fn parse_sources_keeps_mysql_and_sqlite() {
        let text = r#"
active_source = "m1"
[[sources]]
id = "m1"
name = "my"
driver = "mysql"
host = "127.0.0.1"
port = 3306
user = "root"
database = "app"
[[sources]]
id = "s1"
name = "lite"
driver = "sqlite"
file = "/tmp/x.db"
"#;
        let all = parse_all_sources(text);
        assert_eq!(all.len(), 2);
        assert_eq!(all[0].driver, "mysql");
        assert_eq!(all[1].driver, "sqlite");
        assert_eq!(all[1].database, "/tmp/x.db");
        let primary = parse_datasources_toml(text).unwrap();
        assert_eq!(primary.driver, "mysql");
        assert_eq!(primary.name, "my");
    }

    #[test]
    fn sqlite_catalog_queries_shape() {
        let dir = std::env::temp_dir().join(format!("lyn-sqlite-cat-{}", std::process::id()));
        let _ = fs::create_dir_all(&dir);
        let path = dir.join("c.db");
        let _ = fs::remove_file(&path);
        let conn = PgConn {
            driver: "sqlite".into(),
            database: path.to_string_lossy().into(),
            ..PgConn::default()
        };
        sql_on(
            &conn,
            "CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT);",
            false,
        )
        .unwrap();
        let tables = sql_on(
            &conn,
            "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY 1",
            true,
        )
        .unwrap();
        assert!(tables.contains("users"), "{tables}");
        let cols = sql_on(
            &conn,
            "SELECT name || ' ' || \"type\" FROM pragma_table_info('users')",
            true,
        )
        .unwrap();
        assert!(cols.contains("id"), "{cols}");
        let _ = fs::remove_file(&path);
    }

    #[test]
    fn sqlite_schema_fetch_shapes() {
        let dir = std::env::temp_dir().join(format!("lyn-sqlite-schema-{}", std::process::id()));
        let _ = fs::create_dir_all(&dir);
        let path = dir.join("s.db");
        let _ = fs::remove_file(&path);
        let conn = PgConn {
            driver: "sqlite".into(),
            database: path.to_string_lossy().into(),
            ..PgConn::default()
        };
        sql_on(
            &conn,
            "CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT); \
             CREATE TABLE orders (id INTEGER PRIMARY KEY, user_id INTEGER);",
            false,
        )
        .unwrap();
        // Temporarily point primary via CACHE is hard; exercise helpers via sql shapes.
        let tables = sql_on(
            &conn,
            "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY 1",
            true,
        )
        .unwrap();
        assert!(tables.contains("users") && tables.contains("orders"), "{tables}");
        let cols = sql_on(
            &conn,
            "SELECT name FROM pragma_table_info('users')",
            true,
        )
        .unwrap();
        assert!(cols.contains("id") && cols.contains("email"), "{cols}");
        let _ = fs::remove_file(&path);
    }

    #[test]
    fn sqlite_exec_roundtrip() {
        let dir = std::env::temp_dir().join(format!("lyn-sqlite-{}", std::process::id()));
        let _ = fs::create_dir_all(&dir);
        let path = dir.join("t.db");
        let _ = fs::remove_file(&path);
        let conn = PgConn {
            driver: "sqlite".into(),
            database: path.to_string_lossy().into(),
            ..PgConn::default()
        };
        sql_on(
            &conn,
            "CREATE TABLE t (id INTEGER PRIMARY KEY, name TEXT); INSERT INTO t VALUES (1, 'a');",
            false,
        )
        .unwrap();
        let out = sql_on(&conn, "SELECT id, name FROM t", false).unwrap();
        assert!(out.contains("id") || out.contains("1"), "{out}");
        let _ = fs::remove_file(&path);
    }
}

pub fn line(i: i64) -> String {
    CACHE.with(|slot| {
        slot.borrow()
            .lines
            .get(i as usize)
            .cloned()
            .unwrap_or_default()
    })
}

pub fn line_count() -> i64 {
    CACHE.with(|slot| slot.borrow().lines.len() as i64)
}

pub fn meta() -> String {
    CACHE.with(|slot| {
        let m = slot.borrow().meta.clone();
        if m.is_empty() {
            "F5 run".into()
        } else {
            m
        }
    })
}

pub fn health_badge() -> String {
    CACHE.with(|slot| {
        let h = slot.borrow().health.clone();
        if h.is_empty() {
            match ping() {
                Ok(_) => "✓".into(),
                Err(_) => "✗".into(),
            }
        } else {
            h
        }
    })
}

pub fn connected_status() -> String {
    let c = load_primary_source();
    let badge = health_badge();
    if badge == "✓" {
        format!("ok connected · {}", c.name)
    } else {
        format!("dead · {}", c.name)
    }
}

/// Resolve a CLI tool via `which` (PATH only). Empty string if missing.
pub fn which_on_path(tool: &str) -> String {
    let name = tool.trim();
    if name.is_empty() {
        return String::new();
    }
    match Command::new("which").arg(name).output() {
        Ok(o) if o.status.success() => String::from_utf8_lossy(&o.stdout).trim().to_string(),
        _ => String::new(),
    }
}

/// Prefer `which`, then common absolute candidates (existence check).
pub fn resolve_cli(tool: &str) -> String {
    let w = which_on_path(tool);
    if !w.is_empty() {
        return w;
    }
    let name = tool.trim();
    if name.is_empty() {
        return String::new();
    }
    for prefix in [
        "/usr/bin/",
        "/usr/local/bin/",
        "/opt/homebrew/bin/",
        "/usr/pgsql-16/bin/",
        "/usr/pgsql-15/bin/",
        "/usr/pgsql-14/bin/",
    ] {
        let p = format!("{prefix}{name}");
        if PathBuf::from(&p).is_file() {
            return p;
        }
    }
    String::new()
}

/// Filled explorer pack SQL for Lyn catalog fetch (`pg_schemas` / `table_list` / `columns_blob`).
pub fn explorer_pack_sql(kind: &str, schema: &str) -> String {
    let d = load_primary_source().driver;
    let schema = if schema.trim().is_empty() {
        "public"
    } else {
        schema.trim()
    };
    match kind {
        "pg_schemas" => crate::packs::pg_schemas().unwrap_or_default(),
        "table_list" => crate::packs::explorer_table_list(&d, schema).unwrap_or_default(),
        "columns_blob" => crate::packs::explorer_columns_blob(&d, schema).unwrap_or_default(),
        _ => String::new(),
    }
}
