//! Admin Explorer layout — loaded from Zap `app/ide_db/admin_tree.toml` (product data).

use std::fs;
use std::path::PathBuf;
use std::sync::OnceLock;

use serde::Deserialize;

use crate::db;

#[derive(Debug, Deserialize, Default)]
struct Root {
    #[serde(default)]
    capabilities: Capabilities,
    #[serde(default)]
    cli: std::collections::HashMap<String, String>,
    #[serde(default)]
    display: std::collections::HashMap<String, String>,
    #[serde(default)]
    folders: std::collections::HashMap<String, FolderSection>,
    #[serde(default)]
    leaves: std::collections::HashMap<String, std::collections::HashMap<String, Vec<Leaf>>>,
    /// AdminAction slug → driver → console SQL / seed (`_` fallback; `{db}` placeholder).
    #[serde(default)]
    actions: std::collections::HashMap<String, std::collections::HashMap<String, String>>,
}

#[derive(Debug, Deserialize, Default)]
struct Capabilities {
    #[serde(default)]
    dump: Vec<String>,
    #[serde(default)]
    compare: Vec<String>,
}

#[derive(Debug, Deserialize, Default)]
struct FolderSection {
    #[serde(default)]
    items: Vec<FolderItem>,
}

#[derive(Debug, Deserialize, Clone)]
struct FolderItem {
    label: String,
    slug: String,
}

#[derive(Debug, Deserialize, Clone)]
struct Leaf {
    label: String,
    id: String,
    #[serde(default)]
    pack: Option<String>,
    #[serde(default)]
    action: Option<String>,
}

static TREE: OnceLock<Root> = OnceLock::new();

fn tree_path() -> PathBuf {
    if let Ok(p) = std::env::var("ZAP_ADMIN_TREE") {
        return PathBuf::from(p);
    }
    let here = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let cand = here.join("../../../zap/app/ide_db/admin_tree.toml");
    if cand.is_file() {
        return cand;
    }
    PathBuf::from("app/ide_db/admin_tree.toml")
}

fn load() -> &'static Root {
    TREE.get_or_init(|| {
        let path = tree_path();
        match fs::read_to_string(&path) {
            Ok(text) => toml::from_str(&text).unwrap_or_else(|e| {
                eprintln!("admin_tree.toml parse error ({path}): {e}", path = path.display());
                Root::default()
            }),
            Err(e) => {
                eprintln!("admin_tree.toml missing ({path}): {e}", path = path.display());
                Root::default()
            }
        }
    })
}

pub fn driver_display(driver: &str) -> String {
    if let Some(d) = load().display.get(driver) {
        if !d.is_empty() {
            return d.clone();
        }
    }
    match driver {
        "postgres" => "PostgreSQL",
        "mysql" => "MySQL",
        "sqlite" => "SQLite",
        "redis" => "Redis",
        "mongo" => "MongoDB",
        "duckdb" => "DuckDB",
        "clickhouse" => "ClickHouse",
        "mssql" => "MSSQL",
        "elasticsearch" => "Elasticsearch",
        "trino" => "Trino",
        "snowflake" => "Snowflake",
        "bigquery" => "BigQuery",
        _ => "Unknown",
    }
    .into()
}

pub fn driver_cli_tool(driver: &str) -> String {
    if let Some(t) = load().cli.get(driver) {
        if !t.is_empty() {
            return t.clone();
        }
    }
    // Hardcoded mirror of product toml — used only if file missing.
    match driver {
        "postgres" => "psql",
        "mysql" => "mysql",
        "sqlite" => "sqlite3",
        "redis" => "redis-cli",
        "mongo" => "mongosh",
        "duckdb" => "duckdb",
        "clickhouse" => "clickhouse-client",
        "mssql" => "sqlcmd",
        "elasticsearch" | "trino" | "bigquery" => "curl",
        "snowflake" => "snowsql",
        _ => "",
    }
    .into()
}

pub fn supports_dump(driver: &str) -> bool {
    let caps = &load().capabilities.dump;
    if caps.is_empty() {
        return matches!(
            driver,
            "postgres" | "mysql" | "sqlite" | "mssql" | "clickhouse" | "duckdb"
        );
    }
    caps.iter().any(|d| d == driver)
}

pub fn supports_compare(driver: &str) -> bool {
    let caps = &load().capabilities.compare;
    if caps.is_empty() {
        return matches!(
            driver,
            "postgres" | "mysql" | "sqlite" | "mssql" | "clickhouse" | "duckdb"
        );
    }
    caps.iter().any(|d| d == driver)
}

/// Root Admin folders for a driver (plus dump/compare/saved/history/settings).
pub fn root_folders(driver: &str) -> Vec<(String, String)> {
    let t = load();
    let mut out: Vec<(String, String)> = t
        .folders
        .get(driver)
        .or_else(|| t.folders.get("postgres"))
        .map(|s| {
            s.items
                .iter()
                .map(|i| (i.label.clone(), i.slug.clone()))
                .collect()
        })
        .unwrap_or_else(|| {
            vec![
                ("Health".into(), "health".into()),
                ("Connection".into(), "connection".into()),
            ]
        });
    if supports_dump(driver) {
        out.push(("Dump & restore".into(), "dump-restore".into()));
    }
    if supports_compare(driver) {
        out.push(("Compare".into(), "compare".into()));
    }
    out.push(("Saved queries".into(), "saved".into()));
    out.push(("History".into(), "history".into()));
    out.push(("Settings".into(), "settings".into()));
    out
}

#[derive(Debug, Clone)]
pub enum AdminLeaf {
    Query { label: String, id: String, sql: String },
    Action { label: String, slug: String },
}

fn leaf_vec<'a>(t: &'a Root, driver: &str, slug: &str) -> Option<&'a Vec<Leaf>> {
    if let Some(v) = t.leaves.get(driver).and_then(|m| m.get(slug)) {
        return Some(v);
    }
    // Shared product actions (connection / dump / compare).
    if let Some(v) = t.leaves.get("default").and_then(|m| m.get(slug)) {
        return Some(v);
    }
    // Old `(_, slug)` catch-all: missing slug → postgres packs (e.g. Settings on redis).
    if matches!(slug, "saved" | "history") {
        return None;
    }
    t.leaves.get("postgres").and_then(|m| m.get(slug))
}

/// Leaves for driver + folder slug.
pub fn folder_leaves(driver: &str, slug: &str) -> Vec<AdminLeaf> {
    let t = load();
    let mut out = Vec::new();
    let Some(items) = leaf_vec(t, driver, slug) else {
        return out;
    };
    for leaf in items {
        if let Some(action) = &leaf.action {
            out.push(AdminLeaf::Action {
                label: leaf.label.clone(),
                slug: action.clone(),
            });
        } else if let Some(pack) = &leaf.pack {
            out.push(AdminLeaf::Query {
                label: leaf.label.clone(),
                id: leaf.id.clone(),
                sql: crate::packs::admin(pack),
            });
        }
    }
    out
}

/// Active driver session CLI from product toml.
pub fn session_cli_for_active() -> String {
    let d = db::load_primary_source().driver;
    driver_cli_tool(&d)
}

/// Console template for an AdminAction slug (product `[actions.*]`).
pub fn action_sql(slug: &str, driver: &str) -> Option<String> {
    let t = load();
    let by = t.actions.get(slug)?;
    by.get(driver)
        .or_else(|| by.get("_"))
        .cloned()
        .filter(|s| !s.is_empty())
}

/// Seed / template with `{db}` substituted.
pub fn action_sql_for_db(slug: &str, driver: &str, db: &str) -> Option<String> {
    action_sql(slug, driver).map(|s| {
        let d = if db.is_empty() { "default" } else { db };
        s.replace("{db}", d)
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn loads_product_toml() {
        assert!(supports_dump("postgres"));
        assert!(!supports_dump("redis"));
        assert_eq!(driver_cli_tool("mysql"), "mysql");
        assert_eq!(driver_display("postgres"), "PostgreSQL");
        let folders = root_folders("sqlite");
        assert!(folders.iter().any(|(_, s)| s == "indexes"));
        let leaves = folder_leaves("mysql", "health");
        assert!(leaves.len() >= 5);
        let conn = folder_leaves("redis", "connection");
        assert!(conn.iter().any(|l| matches!(l, AdminLeaf::Action { slug, .. } if slug == "edit-connection")));
    }
}
