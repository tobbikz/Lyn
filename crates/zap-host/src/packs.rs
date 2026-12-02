//! Thin product-file loader for Zap `app/ide_db/{admin,compare,explorer}_sql/*.sql`.
//! Temporary host shim — product SQL lives in those dirs, not in Rust.

use std::fs;
use std::path::PathBuf;

fn home_config() -> PathBuf {
    std::env::var_os("HOME")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from("."))
        .join(".config/zap")
}

fn dir(kind: &str, env_key: &str) -> PathBuf {
    if let Ok(p) = std::env::var(env_key) {
        return PathBuf::from(p);
    }
    let here = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    let cand = here.join(format!("../../../zap/app/ide_db/{kind}"));
    if cand.is_dir() {
        return cand;
    }
    let cwd = PathBuf::from(format!("app/ide_db/{kind}"));
    if cwd.is_dir() {
        return cwd;
    }
    home_config().join(kind)
}

fn read(dir: PathBuf, name: &str) -> Option<String> {
    let key = name.trim().to_ascii_lowercase();
    if key.is_empty() {
        return None;
    }
    fs::read_to_string(dir.join(format!("{key}.sql")))
        .ok()
        .filter(|s| !s.trim().is_empty())
}

fn esc(s: &str) -> String {
    s.replace('\'', "''")
}

fn fill_vars(template: &str, vars: &[(&str, &str)]) -> String {
    let mut out = template.to_string();
    for (k, v) in vars {
        out = out.replace(&format!("{{{k}}}"), &esc(v));
    }
    out
}

// ── admin ──────────────────────────────────────────────────────────────

pub fn admin(name: &str) -> String {
    match read(dir("admin_sql", "ZAP_ADMIN_SQL_DIR"), name) {
        Some(s) => s,
        None => format!("-- missing admin pack `{name}`\n"),
    }
}

// ── compare ────────────────────────────────────────────────────────────

fn compare_raw(kind: &str, driver: &str) -> Option<String> {
    let d = match driver {
        "duckdb" => "sqlite",
        other => other,
    };
    read(
        dir("compare_sql", "ZAP_COMPARE_SQL_DIR"),
        &format!("{kind}_{d}"),
    )
}

pub fn compare_list_tables(driver: &str, schema: &str) -> Option<String> {
    compare_raw("list_tables", driver).map(|t| fill_vars(&t, &[("schema", schema)]))
}

pub fn compare_columns(driver: &str, schema: &str, table: &str) -> Option<String> {
    compare_raw("columns", driver)
        .map(|t| fill_vars(&t, &[("schema", schema), ("table", table)]))
}

pub fn compare_indexes(driver: &str, schema: &str) -> Option<String> {
    compare_raw("indexes", driver).map(|t| fill_vars(&t, &[("schema", schema)]))
}

pub fn compare_fk(driver: &str, schema: &str) -> Option<String> {
    compare_raw("fk", driver).map(|t| fill_vars(&t, &[("schema", schema)]))
}

pub fn compare_constraints(driver: &str, schema: &str, kind: &str) -> Option<String> {
    let mssql_kind = if kind == "PRIMARY KEY" { "PK" } else { "UQ" };
    compare_raw("constraints", driver).map(|t| {
        fill_vars(
            &t,
            &[
                ("schema", schema),
                ("kind", kind),
                ("mssql_kind", mssql_kind),
            ],
        )
    })
}

pub fn compare_checks(driver: &str, schema: &str) -> Option<String> {
    compare_raw("checks", driver).map(|t| fill_vars(&t, &[("schema", schema)]))
}

// ── explorer ───────────────────────────────────────────────────────────

fn explorer(name: &str, vars: &[(&str, &str)]) -> Option<String> {
    read(dir("explorer_sql", "ZAP_EXPLORER_SQL_DIR"), name).map(|t| fill_vars(&t, vars))
}

pub fn pg_schemas() -> Option<String> {
    explorer("pg_schemas", &[])
}

pub fn pg_databases() -> Option<String> {
    explorer("pg_databases", &[])
}

pub fn mssql_databases() -> Option<String> {
    explorer("mssql_databases", &[])
}

pub fn explorer_relation(
    driver: &str,
    folder: &str,
    schema: &str,
    database: &str,
) -> Option<String> {
    match driver {
        "sqlite" => {
            if folder == "matviews" {
                return Some(String::new());
            }
            let rel = if folder == "views" { "view" } else { "table" };
            explorer(
                "sqlite_relations",
                &[("schema", schema), ("database", database), ("rel_type", rel)],
            )
        }
        "mysql" => {
            if folder == "matviews" {
                return Some(String::new());
            }
            let ty = if folder == "views" {
                "VIEW"
            } else {
                "BASE TABLE"
            };
            explorer(
                "mysql_tables",
                &[
                    ("schema", schema),
                    ("database", database),
                    ("table_type", ty),
                ],
            )
        }
        "duckdb" => {
            if folder == "matviews" {
                return Some(String::new());
            }
            let ty = if folder == "views" {
                "VIEW"
            } else {
                "BASE TABLE"
            };
            explorer(
                "duckdb_tables",
                &[
                    ("schema", schema),
                    ("database", database),
                    ("table_type", ty),
                ],
            )
        }
        "clickhouse" => {
            if folder == "matviews" || folder == "views" {
                return Some(String::new());
            }
            explorer(
                "ch_tables",
                &[("schema", schema), ("database", database)],
            )
        }
        "mssql" => {
            if folder == "matviews" {
                return Some(String::new());
            }
            let pack = if folder == "views" {
                "mssql_views"
            } else {
                "mssql_tables"
            };
            explorer(pack, &[("schema", schema), ("database", database)])
        }
        "redis" | "mongo" | "elasticsearch" | "trino" | "snowflake" | "bigquery" => None,
        _ => {
            let pack = match folder {
                "views" => "pg_views",
                "matviews" => "pg_matviews",
                "sequences" => "pg_sequences",
                "routines" | "functions" => "pg_routines",
                _ => "pg_tables",
            };
            explorer(pack, &[("schema", schema), ("database", database)])
        }
    }
}

pub fn explorer_columns(driver: &str, schema: &str, table: &str) -> Option<String> {
    match driver {
        "sqlite" | "duckdb" => {
            explorer("sqlite_columns", &[("schema", schema), ("table", table)])
        }
        "mysql" => explorer("mysql_columns", &[("schema", schema), ("table", table)]),
        "redis" | "mongo" | "elasticsearch" | "trino" | "snowflake" | "bigquery" | "clickhouse"
        | "mssql" => None,
        _ => explorer("pg_columns", &[("schema", schema), ("table", table)]),
    }
}

pub fn explorer_columns_blob(driver: &str, schema: &str) -> Option<String> {
    match driver {
        "postgres" => explorer("pg_columns_blob", &[("schema", schema)]),
        "mysql" => explorer("mysql_columns_blob", &[("schema", schema)]),
        _ => None,
    }
}

pub fn explorer_table_list(driver: &str, schema: &str) -> Option<String> {
    match driver {
        "postgres" => explorer("pg_tables", &[("schema", schema)]),
        "mysql" => explorer(
            "mysql_tables",
            &[("schema", schema), ("table_type", "BASE TABLE")],
        ),
        "sqlite" => explorer("sqlite_relations", &[("schema", schema), ("rel_type", "table")]),
        "duckdb" => explorer("duckdb_tables_all", &[("schema", schema)]),
        "clickhouse" => explorer("ch_tables", &[("schema", schema), ("database", schema)]),
        "mssql" => explorer("mssql_tables", &[("schema", schema)]),
        _ => None,
    }
}

/// Live ping / readiness probe SQL for a driver.
pub fn probe_sql(driver: &str) -> String {
    let name = match driver {
        "postgres" | "postgresql" | "pg" => "probe_postgres",
        "mysql" | "mariadb" => "probe_mysql",
        "sqlite" | "sqlite3" => "probe_sqlite",
        _ => "probe_generic",
    };
    explorer(name, &[]).unwrap_or_else(|| "SELECT 1".into())
}
