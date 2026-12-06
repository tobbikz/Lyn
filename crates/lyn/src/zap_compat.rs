//! Temporary Zap host-compat builtins (migration shims).
//! Prefer rewriting call sites to `conn` / `packs` / `sql_on` / `cli_run_env`.
//! Registered with the OS kit so product `.lyn` that still calls `db_*` / `cli_run_in` typechecks.

use std::collections::HashMap;

use crate::ast::{Effect, Type};
use crate::batch;
use crate::error::Result;
use crate::eval::Value;
use crate::host_kits::{register_kit, HostHandler};
use crate::process_cli::{cli_run_env, ensure_dir, read_file_soft, write_file_soft};
use crate::stdlib::Builtin;

fn conn(key: &str) -> String {
    batch::dict_get(&format!("conn.{key}")).unwrap_or_default()
}

fn fill_tpl(mut sql: String, schema: &str, table: &str, database: &str, extra: &str) -> String {
    for (k, v) in [
        ("{schema}", schema),
        ("{table}", table),
        ("{database}", database),
        ("{extra}", extra),
        ("{rel_type}", ""),
        ("{table_type}", ""),
        ("{pknd}", ""),
        ("{mssql_kind}", ""),
    ] {
        sql = sql.replace(k, v);
    }
    sql
}

fn pack_paths(rel: &str) -> Vec<String> {
    let mut out = vec![
        format!("app/ide_db/{rel}"),
        format!("apps/zap/ide_db/{rel}"),
    ];
    if let Ok(root) = std::env::var("ZAP_ROOT") {
        if !root.is_empty() {
            out.push(format!("{root}/app/ide_db/{rel}"));
        }
    }
    out
}

fn read_pack(rel: &str) -> String {
    for p in pack_paths(rel) {
        let t = read_file_soft(&p);
        if !t.is_empty() {
            return t;
        }
    }
    String::new()
}

fn psql_run(dbn: &str, sql: &str, tuples: bool) -> String {
    let mut host = conn("host");
    if host.is_empty() {
        host = "127.0.0.1".into();
    }
    let mut port = conn("port");
    if port.is_empty() {
        port = "5432".into();
    }
    let mut user = conn("user");
    if user.is_empty() {
        user = std::env::var("USER").unwrap_or_else(|_| "postgres".into());
    }
    let mut db = dbn.to_string();
    if db.is_empty() {
        db = conn("database");
    }
    if db.is_empty() {
        db = "postgres".into();
    }
    let rs = '\u{1e}';
    let argv = if tuples {
        format!(
            "-h{rs}{host}{rs}-p{rs}{port}{rs}-U{rs}{user}{rs}-d{rs}{db}{rs}-t{rs}-A{rs}-v{rs}ON_ERROR_STOP=1{rs}-c{rs}{sql}"
        )
    } else {
        format!(
            "-h{rs}{host}{rs}-p{rs}{port}{rs}-U{rs}{user}{rs}-d{rs}{db}{rs}-v{rs}ON_ERROR_STOP=1{rs}-c{rs}{sql}"
        )
    };
    let mut env = String::new();
    let pw = conn("password");
    if !pw.is_empty() {
        env = format!("PGPASSWORD={pw}");
    }
    let driver = conn("driver_id");
    if driver == "sqlite" || driver == "duckdb" {
        let file = conn("database");
        let mode = if tuples { "-csv" } else { "" };
        let a = if mode.is_empty() {
            format!("{file}{rs}{sql}")
        } else {
            format!("{mode}{rs}{file}{rs}{sql}")
        };
        return cli_run_env("", "sqlite3", &a, "");
    }
    if driver == "mysql" {
        let a = format!(
            "-h{rs}{host}{rs}-P{rs}{port}{rs}-u{rs}{user}{rs}-D{rs}{db}{rs}-N{rs}-e{rs}{sql}"
        );
        let mut menv = String::new();
        if !pw.is_empty() {
            menv = format!("MYSQL_PWD={pw}");
        }
        return cli_run_env("", "mysql", &a, &menv);
    }
    cli_run_env("", "psql", &argv, &env)
}

fn es<'a>(values: &'a [Value], n: &str) -> crate::error::Result<&'a str> {
    match values.first() {
        Some(Value::Str(s)) => Ok(s.as_str()),
        _ => Err(crate::error::Error::Runtime {
            message: format!("{n} expects Str"),
        }),
    }
}

fn es_at<'a>(values: &'a [Value], i: usize, n: &str) -> crate::error::Result<&'a str> {
    match values.get(i) {
        Some(Value::Str(s)) => Ok(s.as_str()),
        _ => Err(crate::error::Error::Runtime {
            message: format!("{n}: arg {i} expects Str"),
        }),
    }
}

fn dispatch(name: &str, values: &[Value], _out: &mut dyn std::io::Write) -> Result<Value> {
    Ok(match name {
        "cli_run_in" => {
            let cwd = es(values, name)?;
            let tool = es_at(values, 1, name)?;
            let argv = es_at(values, 2, name)?;
            Value::Str(cli_run_env(cwd, tool, argv, ""))
        }
        "db_driver" => Value::Str(conn("driver_id")),
        "db_conn_prop" => {
            let k = es(values, name)?;
            let v = match k {
                "driver" => {
                    let id = conn("driver_id");
                    match id.as_str() {
                        "postgres" => "PostgreSQL".into(),
                        "mysql" => "MySQL".into(),
                        "sqlite" => "SQLite".into(),
                        other => other.to_string(),
                    }
                }
                "raw_driver" | "driver_id" => conn("driver_id"),
                other => conn(other),
            };
            Value::Str(v)
        }
        "db_conn_name" => Value::Str(conn("name")),
        "db_tree_active_db" => {
            let d = batch::dict_get("tree.active_db").unwrap_or_default();
            if d.is_empty() {
                Value::Str(conn("database"))
            } else {
                Value::Str(d)
            }
        }
        "db_ping" => {
            let t = psql_run("", "SELECT 1", true);
            if t.starts_with("err:") {
                Value::Str(t)
            } else {
                Value::Str("ok".into())
            }
        }
        "db_session_status" => Value::Str("ready".into()),
        "db_sql" => {
            let sql = es(values, name)?;
            Value::Str(psql_run("", sql, true))
        }
        "db_sql_db" => {
            let db = es(values, name)?;
            let sql = es_at(values, 1, name)?;
            Value::Str(psql_run(db, sql, true))
        }
        "db_explorer_pack_sql" => {
            let name_p = es(values, name)?;
            let schema = values
                .get(1)
                .and_then(|v| match v {
                    Value::Str(s) => Some(s.as_str()),
                    _ => None,
                })
                .unwrap_or("");
            let driver = conn("driver_id");
            let file = match name_p {
                "table_list" => match driver.as_str() {
                    "mysql" => "mysql_tables",
                    "sqlite" | "duckdb" => "sqlite_relations",
                    _ => "pg_tables",
                },
                "columns_blob" => match driver.as_str() {
                    "mysql" => "mysql_columns",
                    "sqlite" | "duckdb" => "sqlite_columns",
                    _ => "pg_columns_blob",
                },
                "pg_schemas" => "pg_schemas",
                other => other,
            };
            let tpl = read_pack(&format!("explorer_sql/{file}.sql"));
            Value::Str(fill_tpl(tpl, schema, "", &conn("database"), ""))
        }
        "db_compare_pack_sql" => {
            let kind = es(values, name)?;
            let schema = es_at(values, 1, name).unwrap_or("");
            let table = values
                .get(2)
                .and_then(|v| match v {
                    Value::Str(s) => Some(s.as_str()),
                    _ => None,
                })
                .unwrap_or("");
            let extra = values
                .get(3)
                .and_then(|v| match v {
                    Value::Str(s) => Some(s.as_str()),
                    _ => None,
                })
                .unwrap_or("");
            let mut driver = conn("driver_id");
            if driver == "duckdb" {
                driver = "sqlite".into();
            }
            if driver.is_empty() {
                driver = "postgres".into();
            }
            let tpl = read_pack(&format!("compare_sql/{kind}_{driver}.sql"));
            Value::Str(fill_tpl(tpl, schema, table, &conn("database"), extra))
        }
        "db_store_diff_tsv" => {
            let meta = es(values, name)?;
            let tsv = es_at(values, 1, name)?;
            batch::dict_set("compare.diff_meta", meta);
            batch::dict_set("compare.diff_tsv", tsv);
            let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
            let dir = format!("{home}/.cache/zap-lyn");
            let _ = ensure_dir(&dir);
            let path = format!("{dir}/compare-diff.tsv");
            let _ = write_file_soft(&path, tsv);
            let n = tsv.lines().filter(|l| !l.trim().is_empty()).count() as i64;
            Value::Int(n)
        }
        "db_result_rows" => {
            let n = batch::dict_get("result.nrows")
                .and_then(|s| s.parse().ok())
                .unwrap_or(0);
            Value::Int(n)
        }
        "db_result_row_tsv" => {
            let i = match values.first() {
                Some(Value::Int(n)) => *n,
                Some(Value::Str(s)) => s.parse().unwrap_or(0),
                _ => 0,
            };
            Value::Str(batch::dict_get(&format!("result.row.{i}")).unwrap_or_default())
        }
        "db_cache_file" => {
            let name = es(values, name)?;
            let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
            let dir = format!("{home}/.cache/zap-lyn");
            let _ = ensure_dir(&dir);
            let safe = name.replace('/', "_");
            Value::Str(format!("{dir}/{safe}"))
        }
        "cli_run" => {
            let tool = es(values, name)?;
            let argv = es_at(values, 1, name)?;
            Value::Str(cli_run_env("", tool, argv, ""))
        }
        "which_tool" => {
            let tool = es(values, name)?;
            Value::Str(crate::process_cli::which_tool(tool))
        }
        "fs_list_dir" => {
            let root = es(values, name)?;
            let mut lines = Vec::new();
            if let Ok(rd) = std::fs::read_dir(root) {
                for ent in rd.flatten() {
                    let name = ent.file_name().to_string_lossy().into_owned();
                    let tag = if ent.file_type().map(|t| t.is_dir()).unwrap_or(false) {
                        "D"
                    } else {
                        "F"
                    };
                    lines.push(format!("{tag}\t{name}"));
                }
            }
            lines.sort();
            Value::Str(lines.join("\n"))
        }
        "sql_console" => {
            let c = batch::dict_get("tree.console_sql").unwrap_or_default();
            if c.is_empty() {
                Value::Str("SELECT 1".into())
            } else {
                Value::Str(c)
            }
        }
        "db_health" => {
            let h = batch::dict_get("result.health").unwrap_or_default();
            if h.is_empty() {
                Value::Str(psql_run("", "SELECT 1", true))
            } else {
                Value::Str(h)
            }
        }
        "db_exec" => {
            let sql = es(values, name)?;
            Value::Str(psql_run("", sql, false))
        }
        "open_url" => {
            let _url = es(values, name)?;
            Value::Str("ok".into())
        }
        "sql_set_console" => {
            let sql = es(values, name)?;
            batch::dict_set("tree.console_sql", sql);
            Value::Unit
        }
        "ide_search_rg" => {
            let root = es(values, name)?;
            let query = es_at(values, 1, name)?;
            let max = match values.get(2) {
                Some(Value::Int(n)) => *n,
                Some(Value::Str(s)) => s.parse().unwrap_or(20),
                _ => 20,
            };
            let argv = format!("--no-heading\n-n\n--max-count\n{max}\n-e\n{query}\n{root}");
            Value::Str(cli_run_env("", "rg", &argv, ""))
        }
        "sql_set_status" => {
            let msg = es(values, name)?;
            batch::dict_set("studio.status", msg);
            Value::Unit
        }
        "zap_config_path" => {
            let name = match values.first() {
                Some(Value::Str(s)) if !s.is_empty() => s.as_str(),
                _ => "config.toml",
            };
            let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
            Value::Str(format!("{home}/.config/zap/{name}"))
        }
        "zap_read_config" => {
            let name = match values.first() {
                Some(Value::Str(s)) if !s.is_empty() => s.as_str(),
                _ => "config.toml",
            };
            let home = std::env::var("HOME").unwrap_or_else(|_| ".".into());
            let p = format!("{home}/.config/zap/{name}");
            Value::Str(read_file_soft(&p))
        }
        other => {
            return Err(crate::error::Error::Runtime {
                message: format!("zap_compat: unhandled `{other}`"),
            })
        }
    })
}

pub fn register_zap_compat_kit() -> Result<()> {
    let builtins = vec![
        Builtin {
            name: "cli_run_in",
            params: &[Type::Str, Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_driver",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_conn_prop",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_conn_name",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_tree_active_db",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_ping",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_session_status",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_sql",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_sql_db",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_explorer_pack_sql",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_compare_pack_sql",
            params: &[Type::Str, Type::Str, Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_store_diff_tsv",
            params: &[Type::Str, Type::Str],
            ret: Type::Int,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_result_rows",
            params: &[],
            ret: Type::Int,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_result_row_tsv",
            params: &[Type::Int],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_cache_file",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "cli_run",
            params: &[Type::Str, Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "which_tool",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "fs_list_dir",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "sql_console",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_health",
            params: &[],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "db_exec",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "open_url",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "sql_set_console",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "ide_search_rg",
            params: &[Type::Str, Type::Str, Type::Int],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "sql_set_status",
            params: &[Type::Str],
            ret: Type::Unit,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "zap_config_path",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
        Builtin {
            name: "zap_read_config",
            params: &[Type::Str],
            ret: Type::Str,
            effects: &[Effect::Io],
        },
    ];
    let handler: HostHandler = dispatch;
    let mut handlers: HashMap<String, HostHandler> = HashMap::new();
    for b in &builtins {
        handlers.insert(b.name.to_string(), handler);
    }
    register_kit(builtins, handlers)
}
