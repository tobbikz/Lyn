//! Zap Database Studio **host bridge** (not Lyn core — ADR 0004).
//!
//! WHERE / ORDER BY, explain, txn buffer, history, export, console buffer edits.
//! Long-term ownership: Zap app; this module is the temporary runtime backing.

use std::cell::RefCell;
use std::fs;
use std::path::PathBuf;

use crate::db;
use lyn::error::{Error, Result};
use crate::tree;

#[derive(Debug, Default)]
struct Studio {
    where_sql: String,
    order_sql: String,
    /// Active relation for filter wells (db.schema.table).
    table_db: String,
    table_schema: String,
    table_name: String,
    /// PK column names for inline UPDATE (PG).
    pk_cols: Vec<String>,
    limit: i64,
    page: i64,
    /// 0 = idle, 1 = BEGIN opened (buffering runs until COMMIT/ROLLBACK).
    in_txn: i64,
    txn_buf: Vec<String>,
    history: Vec<String>,
    bookmarks: Vec<String>,
    /// Console buffer (editable from Lyn).
    console: String,
    status: String,
    /// Clipboard / yank
    yank: String,
    density_compact: i64,
    /// Pin first result columns in the grid chrome (UI hint).
    pin_columns: i64,
    /// Results cursor (row / col into structured grid).
    result_row: i64,
    result_col: i64,
    /// Inline cell-edit draft (Results · `e`).
    cell_draft: String,
    /// Queued UPDATE stmts from cell edits (Apply with `u`).
    pending_updates: Vec<String>,
    /// Queued DELETE stmts (Apply with `u`).
    pending_deletes: Vec<String>,
    /// Row count from last query — rows at/after this index are INSERT drafts.
    original_nrows: i64,
    /// Undo stack for cell/row mutations (before Apply).
    cell_undo: Vec<CellUndo>,
}

#[derive(Debug, Clone)]
enum CellUndo {
    /// Restore one cell; optionally pop last pending UPDATE.
    Cell {
        row: i64,
        col: i64,
        prev: String,
        queued_update: bool,
    },
    /// Discard trailing INSERT draft row.
    InsertRow,
    /// Re-insert a removed row; optionally pop last pending DELETE.
    DeleteRow {
        row: i64,
        cells: Vec<String>,
        was_original: bool,
        queued_delete: bool,
    },
}

thread_local! {
    static ST: RefCell<Studio> = const { RefCell::new(Studio {
        where_sql: String::new(),
        order_sql: String::new(),
        table_db: String::new(),
        table_schema: String::new(),
        table_name: String::new(),
        pk_cols: Vec::new(),
        limit: 50,
        page: 1,
        in_txn: 0,
        txn_buf: Vec::new(),
        history: Vec::new(),
        bookmarks: Vec::new(),
        console: String::new(),
        status: String::new(),
        yank: String::new(),
        density_compact: 0,
        pin_columns: 0,
        result_row: 0,
        result_col: 0,
        cell_draft: String::new(),
        pending_updates: Vec::new(),
        pending_deletes: Vec::new(),
        original_nrows: 0,
        cell_undo: Vec::new(),
    }) };
}

pub fn reset() {
    ST.with(|s| *s.borrow_mut() = Studio::default());
    ST.with(|s| {
        let mut g = s.borrow_mut();
        g.limit = 50;
        g.page = 1;
        g.console = tree::console_sql();
    });
}

fn with<T>(f: impl FnOnce(&mut Studio) -> T) -> T {
    ST.with(|s| f(&mut s.borrow_mut()))
}

pub fn status() -> String {
    with(|s| {
        if s.status.is_empty() {
            if s.in_txn != 0 {
                format!("txn open · {} stmts buffered", s.txn_buf.len())
            } else {
                db::connected_status()
            }
        } else {
            s.status.clone()
        }
    })
}

pub fn set_status(msg: &str) {
    with(|s| s.status = msg.into());
}

pub fn where_sql() -> String {
    with(|s| s.where_sql.clone())
}

pub fn order_sql() -> String {
    with(|s| s.order_sql.clone())
}

pub fn set_where(sql: &str) {
    with(|s| s.where_sql = sql.trim().to_string());
}

pub fn set_order(sql: &str) {
    with(|s| s.order_sql = sql.trim().to_string());
}

pub fn append_where(ch: &str) {
    with(|s| {
        if ch.chars().count() == 1 {
            s.where_sql.push_str(ch);
        }
    });
}

pub fn append_order(ch: &str) {
    with(|s| {
        if ch.chars().count() == 1 {
            s.order_sql.push_str(ch);
        }
    });
}

pub fn where_backspace() {
    with(|s| {
        s.where_sql.pop();
    });
}

pub fn order_backspace() {
    with(|s| {
        s.order_sql.pop();
    });
}

pub fn bind_table(db: &str, schema: &str, table: &str) {
    with(|s| {
        s.table_db = db.into();
        s.table_schema = schema.into();
        s.table_name = table.into();
        s.where_sql.clear();
        s.order_sql.clear();
        s.page = 1;
        s.cell_draft.clear();
        s.pending_updates.clear();
        s.pending_deletes.clear();
        s.cell_undo.clear();
        s.original_nrows = 0;
        s.pk_cols.clear();
    });
    refresh_pk_cols();
}

fn sync_original_nrows() {
    with(|s| {
        s.original_nrows = db::result_row_count();
        s.pending_updates.clear();
        s.pending_deletes.clear();
        s.cell_draft.clear();
        s.cell_undo.clear();
    });
}

/// After host stores a fresh query grid (e.g. Explorer open_table).
pub fn note_result_snapshot() {
    sync_original_nrows();
}

fn sql_value_or_null(s: &str) -> String {
    let t = s.trim();
    if t.is_empty() || t.eq_ignore_ascii_case("NULL") {
        "NULL".into()
    } else {
        sql_literal(t)
    }
}

fn refresh_pk_cols() {
    let (dbn, schema, table) = with(|s| {
        (
            s.table_db.clone(),
            s.table_schema.clone(),
            s.table_name.clone(),
        )
    });
    if table.is_empty() {
        return;
    }
    let mut c = db::load_primary_source();
    if !dbn.is_empty() && c.driver != "sqlite" {
        c.database = dbn;
    }
    let sql = match c.driver.as_str() {
        "mysql" => format!(
            "SELECT COLUMN_NAME FROM information_schema.KEY_COLUMN_USAGE \
             WHERE TABLE_SCHEMA = '{}' AND TABLE_NAME = '{}' AND CONSTRAINT_NAME = 'PRIMARY' \
             ORDER BY ORDINAL_POSITION",
            schema.replace('\'', "''"),
            table.replace('\'', "''")
        ),
        "sqlite" => format!(
            "SELECT name FROM pragma_table_info('{}') WHERE pk > 0 ORDER BY pk",
            table.replace('\'', "''")
        ),
        _ => {
            let reg = format!(
                "\"{}\".\"{}\"",
                schema.replace('"', "\"\""),
                table.replace('"', "\"\"")
            );
            format!(
                "SELECT a.attname \
                 FROM pg_index i \
                 JOIN pg_attribute a ON a.attrelid = i.indrelid AND a.attnum = ANY (i.indkey) \
                 WHERE i.indrelid = to_regclass('{reg}') AND i.indisprimary \
                 ORDER BY array_position(i.indkey, a.attnum)"
            )
        }
    };
    let pks = match db::sql_on(&c, &sql, true) {
        Ok(text) => text
            .lines()
            .map(|l| l.trim().to_string())
            .filter(|l| !l.is_empty())
            .collect::<Vec<_>>(),
        Err(_) => Vec::new(),
    };
    with(|s| s.pk_cols = pks);
}

fn sql_literal(s: &str) -> String {
    format!("'{}'", s.replace('\'', "''"))
}

fn active_driver() -> String {
    db::load_primary_source().driver
}

fn quote_ident(s: &str) -> String {
    db::quote_ident(&active_driver(), s)
}

fn table_qual(schema: &str, table: &str) -> String {
    if active_driver() == "sqlite" || schema.is_empty() {
        quote_ident(table)
    } else {
        format!("{}.{}", quote_ident(schema), quote_ident(table))
    }
}

pub fn limit() -> i64 {
    with(|s| s.limit)
}

pub fn cycle_limit() -> i64 {
    with(|s| {
        // Match ide_db.query_paging.select_limit_presets: 50,100,200,500,0
        s.limit = match s.limit {
            50 => 100,
            100 => 200,
            200 => 500,
            500 => 0,
            _ => 50,
        };
        s.limit
    })
}

pub fn page() -> i64 {
    with(|s| s.page)
}

pub fn page_next() -> i64 {
    with(|s| {
        s.page += 1;
        s.page
    })
}

pub fn page_prev() -> i64 {
    with(|s| {
        if s.page > 1 {
            s.page -= 1;
        }
        s.page
    })
}

/// Build Zap-style table data SQL from wells.
pub fn build_table_sql() -> String {
    with(|s| {
        if s.table_name.is_empty() {
            return tree::console_sql();
        }
        let driver = active_driver();
        let from = if driver == "sqlite" || s.table_schema.is_empty() {
            quote_ident(&s.table_name)
        } else {
            format!("{}.{}", quote_ident(&s.table_schema), quote_ident(&s.table_name))
        };
        let mut sql = format!("SELECT * FROM {from}");
        if !s.where_sql.is_empty() {
            sql.push_str(" WHERE ");
            sql.push_str(&s.where_sql);
        }
        if !s.order_sql.is_empty() {
            sql.push_str(" ORDER BY ");
            sql.push_str(&s.order_sql);
        }
        let page_sz = if s.limit > 0 { s.limit } else { 5000 };
        let offset = (s.page.max(1) - 1) * page_sz;
        sql.push_str(&format!(" LIMIT {} OFFSET {}", page_sz, offset));
        sql
    })
}

pub fn apply_table_filters() -> Result<i64> {
    let sql = build_table_sql();
    let dbn = with(|s| {
        s.console = if s.table_name.is_empty() {
            sql.clone()
        } else {
            format!(
                "-- {}.{}.{}\n{};",
                s.table_db, s.table_schema, s.table_name, sql
            )
        };
        tree::set_console_sql(&s.console);
        s.table_db.clone()
    });
    run_sql_on(&dbn, &sql)
}

pub fn console() -> String {
    with(|s| {
        if s.console.is_empty() {
            tree::console_sql()
        } else {
            s.console.clone()
        }
    })
}

pub fn set_console(sql: &str) {
    with(|s| {
        s.console = sql.to_string();
        tree::set_console_sql(sql);
    });
}

pub fn console_push(ch: &str) {
    with(|s| {
        if ch == "Enter" {
            s.console.push('\n');
        } else if ch.chars().count() == 1 {
            s.console.push_str(ch);
        }
        tree::set_console_sql(&s.console);
    });
}

pub fn console_backspace() {
    with(|s| {
        s.console.pop();
        tree::set_console_sql(&s.console);
    });
}

fn run_sql_on(database: &str, sql: &str) -> Result<i64> {
    let mut c = db::load_primary_source();
    if !database.is_empty() {
        c.database = database.to_string();
    }
    push_history(sql);
    match db::sql_on(&c, sql, false) {
        Ok(text) => {
            db::store_query_result(&c.name, &text);
            sync_original_nrows();
            Ok(db::line_count())
        }
        Err(e) => {
            let msg = format!("{e}");
            set_status(&format!("sql error · {}", msg.chars().take(80).collect::<String>()));
            db::store_query_result(&c.name, &format!("ERROR\n{msg}"));
            sync_original_nrows();
            // Soft fail — never panic the Studio loop.
            Ok(0)
        }
    }
}

fn push_history(sql: &str) {
    let trimmed = sql.trim();
    if trimmed.is_empty() {
        return;
    }
    with(|s| {
        s.history.retain(|h| h != trimmed);
        s.history.insert(0, trimmed.to_string());
        if s.history.len() > 40 {
            s.history.truncate(40);
        }
    });
}

pub fn history_count() -> i64 {
    with(|s| s.history.len() as i64)
}

pub fn history_line(i: i64) -> String {
    with(|s| s.history.get(i as usize).cloned().unwrap_or_default())
}

pub fn bookmark_console() -> i64 {
    with(|s| {
        let sql = if s.console.is_empty() {
            tree::console_sql()
        } else {
            s.console.clone()
        };
        if sql.trim().is_empty() {
            return 0;
        }
        s.bookmarks.retain(|b| b != &sql);
        s.bookmarks.insert(0, sql);
        if s.bookmarks.len() > 40 {
            s.bookmarks.truncate(40);
        }
        s.status = "bookmarked SQL ★".into();
        s.bookmarks.len() as i64
    })
}

pub fn bookmark_count() -> i64 {
    with(|s| s.bookmarks.len() as i64)
}

pub fn bookmark_line(i: i64) -> String {
    with(|s| s.bookmarks.get(i as usize).cloned().unwrap_or_default())
}

pub fn run_console() -> Result<i64> {
    let (sql, dbn, in_txn) = with(|s| {
        let sql = if s.console.is_empty() {
            tree::console_sql()
        } else {
            s.console.clone()
        };
        let dbn = if s.table_db.is_empty() {
            tree::active_db()
        } else {
            s.table_db.clone()
        };
        (sql, dbn, s.in_txn)
    });
    // Connection edit form (key=value) — apply instead of SQL.
    if sql.lines().any(|l| l.starts_with("name="))
        && sql.lines().any(|l| l.starts_with("host="))
        && !sql.to_uppercase().contains("SELECT")
        && !sql.to_uppercase().contains("VACUUM")
    {
        let msg = db::apply_conn_kv(&sql)?;
        set_status(&msg);
        db::store_query_result("conn", &msg);
        return Ok(1);
    }
    if in_txn != 0 {
        with(|s| {
            s.txn_buf.push(sql.clone());
            s.status = format!("txn · buffered stmt {}", s.txn_buf.len());
        });
        return Ok(0);
    }
    run_sql_on(&dbn, &sql)
}

pub fn explain() -> Result<i64> {
    let (sql, dbn) = with(|s| {
        let raw = if s.console.is_empty() {
            tree::console_sql()
        } else {
            s.console.clone()
        };
        // Strip leading comments for EXPLAIN
        let body = raw
            .lines()
            .filter(|l| !l.trim_start().starts_with("--"))
            .collect::<Vec<_>>()
            .join("\n");
        let body = body.trim().trim_end_matches(';');
        let dbn = if s.table_db.is_empty() {
            tree::active_db()
        } else {
            s.table_db.clone()
        };
        (format!("EXPLAIN {body}"), dbn)
    });
    run_sql_on(&dbn, &sql)
}

pub fn txn_begin() -> i64 {
    with(|s| {
        s.in_txn = 1;
        s.txn_buf.clear();
        s.status = "BEGIN · statements buffer until C commit / R rollback".into();
        1
    })
}

pub fn txn_commit() -> Result<i64> {
    let (buf, dbn) = with(|s| {
        let dbn = if s.table_db.is_empty() {
            tree::active_db()
        } else {
            s.table_db.clone()
        };
        let buf = s.txn_buf.clone();
        s.in_txn = 0;
        s.txn_buf.clear();
        (buf, dbn)
    });
    if buf.is_empty() {
        set_status("COMMIT · empty txn");
        return Ok(0);
    }
    let mut script = String::from("BEGIN;\n");
    for stmt in &buf {
        script.push_str(stmt.trim().trim_end_matches(';'));
        script.push_str(";\n");
    }
    script.push_str("COMMIT;");
    let n = run_sql_on(&dbn, &script)?;
    set_status(&format!("COMMIT · {} stmts", buf.len()));
    Ok(n)
}

pub fn txn_rollback() -> i64 {
    with(|s| {
        let n = s.txn_buf.len();
        s.in_txn = 0;
        s.txn_buf.clear();
        s.status = format!("ROLLBACK · dropped {n} stmts");
        0
    })
}

pub fn in_txn() -> i64 {
    with(|s| s.in_txn)
}

pub fn toggle_pin_columns() -> i64 {
    with(|s| {
        s.pin_columns = if s.pin_columns == 0 { 1 } else { 0 };
        let on = s.pin_columns;
        s.status = if on != 0 {
            "pin columns · on".into()
        } else {
            "pin columns · off".into()
        };
        on
    })
}

pub fn pin_columns() -> i64 {
    with(|s| s.pin_columns)
}

/// Export focused result grid as SQL INSERT statements.
pub fn export_sql() -> Result<String> {
    if !db::result_has_grid() {
        set_status("export sql · no result grid");
        return Ok("err".into());
    }
    let headers = db::result_columns();
    if headers.is_empty() {
        set_status("export sql · empty columns");
        return Ok("err".into());
    }
    let (schema, table) = with(|s| (s.table_schema.clone(), s.table_name.clone()));
    let table_sql = if table.is_empty() {
        "exported_rows".into()
    } else if schema.is_empty() || active_driver() == "sqlite" {
        quote_ident(&table)
    } else {
        table_qual(&schema, &table)
    };
    let cols = headers
        .iter()
        .map(|c| quote_ident(c))
        .collect::<Vec<_>>()
        .join(", ");
    let mut out = String::new();
    for i in 0..db::result_row_count() {
        let row = db::result_row(i);
        let vals = headers
            .iter()
            .enumerate()
            .map(|(ci, _)| {
                let v = row.get(ci).map(|s| s.as_str()).unwrap_or("NULL");
                if v == "NULL" || v.is_empty() {
                    "NULL".into()
                } else {
                    sql_literal(v)
                }
            })
            .collect::<Vec<_>>()
            .join(", ");
        out.push_str(&format!("INSERT INTO {table_sql} ({cols}) VALUES ({vals});\n"));
    }
    let path = export_path("zap-export.sql");
    fs::write(&path, &out).map_err(|e| Error::Runtime {
        message: format!("export sql: {e}"),
    })?;
    let msg = format!("exported {}", path.display());
    set_status(&msg);
    with(|s| s.yank = out.clone());
    Ok(msg)
}

pub fn export_csv() -> Result<String> {
    let mut out = String::new();
    if db::result_has_grid() {
        let headers = db::result_columns();
        out.push_str(
            &headers
                .iter()
                .map(|c| format!("\"{}\"", c.replace('"', "\"\"")))
                .collect::<Vec<_>>()
                .join(","),
        );
        out.push('\n');
        for i in 0..db::result_row_count() {
            let row = db::result_row(i);
            out.push_str(
                &row.iter()
                    .map(|c| format!("\"{}\"", c.replace('"', "\"\"")))
                    .collect::<Vec<_>>()
                    .join(","),
            );
            out.push('\n');
        }
    } else {
        let n = db::line_count();
        for i in 0..n {
            let line = db::line(i);
            if line.contains('|') {
                let cells: Vec<_> = line
                    .split('|')
                    .map(|c| c.trim().replace('"', "\"\""))
                    .collect();
                out.push_str(
                    &cells
                        .iter()
                        .map(|c| format!("\"{c}\""))
                        .collect::<Vec<_>>()
                        .join(","),
                );
            } else {
                out.push_str(&line);
            }
            out.push('\n');
        }
    }
    let path = export_path("zap-export.csv");
    fs::write(&path, &out).map_err(|e| Error::Runtime {
        message: format!("export csv: {e}"),
    })?;
    let msg = format!("exported {}", path.display());
    set_status(&msg);
    with(|s| s.yank = out.clone());
    Ok(msg)
}

fn export_path(name: &str) -> PathBuf {
    PathBuf::from(db::cache_file(name))
}

fn clamp_result_cursor(s: &mut Studio) {
    let nrows = db::result_row_count().max(0);
    let ncols = db::result_columns().len() as i64;
    if nrows == 0 || ncols == 0 {
        s.result_row = 0;
        s.result_col = 0;
        return;
    }
    s.result_row = s.result_row.clamp(0, nrows - 1);
    s.result_col = s.result_col.clamp(0, ncols - 1);
}

pub fn result_move(drow: i64, dcol: i64) -> i64 {
    with(|s| {
        s.result_row += drow;
        s.result_col += dcol;
        clamp_result_cursor(s);
        s.result_row
    })
}

pub fn result_row() -> i64 {
    with(|s| {
        clamp_result_cursor(s);
        s.result_row
    })
}

pub fn result_col() -> i64 {
    with(|s| {
        clamp_result_cursor(s);
        s.result_col
    })
}

pub fn current_cell() -> String {
    with(|s| {
        clamp_result_cursor(s);
        if !db::result_has_grid() {
            return db::line(1);
        }
        let row = db::result_row(s.result_row);
        row.get(s.result_col as usize)
            .cloned()
            .unwrap_or_default()
    })
}

pub fn current_row_text() -> String {
    with(|s| {
        clamp_result_cursor(s);
        if !db::result_has_grid() {
            return db::line(1);
        }
        db::result_row(s.result_row).join(" | ")
    })
}

pub fn yank_cell() -> String {
    let cell = current_cell();
    with(|s| {
        s.yank = cell.clone();
        s.status = format!("yanked cell r{} c{}", s.result_row, s.result_col);
    });
    cell
}

pub fn yank_row() -> String {
    let row = current_row_text();
    with(|s| {
        s.yank = row.clone();
        s.status = format!("yanked row {}", s.result_row);
    });
    row
}

/// Open kit modal with the focused cell (inspect).
pub fn inspect_cell() -> String {
    let cell = current_cell();
    let (row_i, col_i) = with(|s| {
        clamp_result_cursor(s);
        (s.result_row, s.result_col)
    });
    let headers = db::result_columns();
    let col_name = headers
        .get(col_i as usize)
        .cloned()
        .unwrap_or_else(|| format!("col{col_i}"));
    let body = format!(
        "row {row_i} · {col_name}\n\n{cell}\n\n(y yank · Esc dismiss)"
    );
    lyn::tui::modal("Cell", &body);
    with(|s| {
        s.yank = cell.clone();
        s.status = format!("inspect r{row_i} · {col_name}");
    });
    cell
}

pub fn yank_get() -> String {
    with(|s| s.yank.clone())
}

pub fn toggle_density() -> i64 {
    with(|s| {
        s.density_compact = if s.density_compact == 0 { 1 } else { 0 };
        s.density_compact
    })
}

pub fn density() -> i64 {
    with(|s| s.density_compact)
}

pub fn filter_bar() -> String {
    with(|s| {
        let n = s.pending_updates.len() + s.pending_deletes.len();
        let inserts = (db::result_row_count() - s.original_nrows).max(0) as usize;
        let n = n + inserts;
        let pending = if n == 0 {
            String::new()
        } else {
            format!(" · pending {n}")
        };
        let pin = if s.pin_columns != 0 { " · pin" } else { "" };
        format!(
            "where [{}] · order [{}] · lim {} · page {}{pending}{pin}",
            s.where_sql, s.order_sql, s.limit, s.page
        )
    })
}

pub fn cell_edit_draft() -> String {
    with(|s| s.cell_draft.clone())
}

pub fn cell_edit_begin() -> String {
    let cell = current_cell();
    with(|s| {
        clamp_result_cursor(s);
        s.cell_draft = cell.clone();
        s.status = format!(
            "edit cell r{} c{} · Enter queue · u apply · Esc cancel",
            s.result_row, s.result_col
        );
    });
    cell
}

pub fn cell_edit_push(ch: &str) {
    with(|s| {
        if ch == "Enter" {
            // confirm handled by Lyn app
        } else if ch.chars().count() == 1 {
            s.cell_draft.push_str(ch);
        }
    });
}

pub fn cell_edit_backspace() {
    with(|s| {
        s.cell_draft.pop();
    });
}

/// Confirm cell draft → queue UPDATE, or mutate INSERT draft row.
pub fn cell_edit_confirm() -> i64 {
    let (schema, table, pk_cols, row_i, col_i, draft, original_nrows) = with(|s| {
        clamp_result_cursor(s);
        (
            s.table_schema.clone(),
            s.table_name.clone(),
            s.pk_cols.clone(),
            s.result_row,
            s.result_col,
            s.cell_draft.clone(),
            s.original_nrows,
        )
    });
    if table.is_empty() {
        set_status("edit cell · open a table first");
        return -1;
    }
    if !db::result_has_grid() {
        set_status("edit cell · no result grid");
        return -1;
    }
    let headers = db::result_columns();
    let Some(col_name) = headers.get(col_i as usize).cloned() else {
        set_status("edit cell · bad column");
        return -1;
    };
    let prev = db::result_row(row_i)
        .get(col_i as usize)
        .cloned()
        .unwrap_or_default();
    // New INSERT draft row — only mutate grid; INSERT SQL on Apply.
    if row_i >= original_nrows {
        let _ = db::set_result_cell(row_i, col_i, &draft);
        with(|s| {
            s.cell_undo.push(CellUndo::Cell {
                row: row_i,
                col: col_i,
                prev,
                queued_update: false,
            });
            s.status = format!("insert draft r{row_i} · {col_name} set · press u to apply");
            s.cell_draft.clear();
        });
        return 1;
    }
    if pk_cols.is_empty() {
        set_status("edit cell · table has no PRIMARY KEY");
        return -1;
    }
    if pk_cols.iter().any(|p| p == &col_name) {
        set_status("edit cell · refuse editing PK column");
        return -1;
    }
    let row = db::result_row(row_i);
    let mut where_parts = Vec::new();
    for pk in &pk_cols {
        let Some(pk_i) = headers.iter().position(|h| h == pk) else {
            set_status(&format!("edit cell · PK `{pk}` not in result grid"));
            return -1;
        };
        let Some(pk_val) = row.get(pk_i) else {
            set_status("edit cell · missing PK value");
            return -1;
        };
        where_parts.push(format!("{} = {}", quote_ident(pk), sql_literal(pk_val)));
    }
    let stmt = format!(
        "UPDATE {} SET {} = {} WHERE {}",
        table_qual(&schema, &table),
        quote_ident(&col_name),
        sql_literal(&draft),
        where_parts.join(" AND ")
    );
    let _ = db::set_result_cell(row_i, col_i, &draft);
    with(|s| {
        s.pending_updates.push(stmt);
        s.cell_undo.push(CellUndo::Cell {
            row: row_i,
            col: col_i,
            prev,
            queued_update: true,
        });
        s.status = format!(
            "queued UPDATE · {} pending · press u to apply · U undo",
            s.pending_updates.len() + s.pending_deletes.len()
        );
        s.cell_draft.clear();
    });
    1
}

fn build_insert_stmts() -> Vec<String> {
    let (schema, table, original_nrows) = with(|s| {
        (
            s.table_schema.clone(),
            s.table_name.clone(),
            s.original_nrows,
        )
    });
    if table.is_empty() {
        return Vec::new();
    }
    let headers = db::result_columns();
    if headers.is_empty() {
        return Vec::new();
    }
    let cols = headers
        .iter()
        .map(|c| quote_ident(c))
        .collect::<Vec<_>>()
        .join(", ");
    let mut stmts = Vec::new();
    let n = db::result_row_count();
    for i in original_nrows.max(0)..n {
        let row = db::result_row(i);
        let vals = (0..headers.len())
            .map(|ci| sql_value_or_null(row.get(ci).map(|s| s.as_str()).unwrap_or("")))
            .collect::<Vec<_>>()
            .join(", ");
        stmts.push(format!(
            "INSERT INTO {} ({cols}) VALUES ({vals})",
            table_qual(&schema, &table),
        ));
    }
    stmts
}

pub fn pending_count() -> i64 {
    with(|s| {
        let inserts = (db::result_row_count() - s.original_nrows).max(0);
        (s.pending_updates.len() as i64) + (s.pending_deletes.len() as i64) + inserts
    })
}

pub fn pending_preview() -> String {
    let (updates, deletes) = with(|s| (s.pending_updates.clone(), s.pending_deletes.clone()));
    let inserts = build_insert_stmts();
    let mut all = Vec::new();
    all.extend(deletes);
    all.extend(updates);
    all.extend(inserts);
    if all.is_empty() {
        "(no pending mutations)".into()
    } else {
        all.join(";\n")
    }
}

/// Insert blank result row (draft → INSERT on Apply).
pub fn insert_result_row() -> i64 {
    if with(|s| s.table_name.is_empty()) {
        set_status("insert row · open a table first");
        return -1;
    }
    if !db::result_has_grid() {
        set_status("insert row · no result grid");
        return -1;
    }
    let idx = db::result_append_blank_row();
    if idx < 0 {
        set_status("insert row · failed");
        return -1;
    }
    with(|s| {
        s.result_row = idx;
        s.result_col = 0;
        s.cell_undo.push(CellUndo::InsertRow);
    });
    let n = pending_count();
    set_status(&format!(
        "row inserted · edit cells · u apply INSERT · U undo · pending {n}"
    ));
    idx
}

/// Delete focused result row (queue DELETE for original rows).
pub fn delete_result_row() -> i64 {
    let (table, pk_cols, row_i, original_nrows, schema) = with(|s| {
        clamp_result_cursor(s);
        (
            s.table_name.clone(),
            s.pk_cols.clone(),
            s.result_row,
            s.original_nrows,
            s.table_schema.clone(),
        )
    });
    if table.is_empty() {
        set_status("delete row · open a table first");
        return -1;
    }
    if !db::result_has_grid() || db::result_row_count() == 0 {
        set_status("delete row · no rows");
        return -1;
    }
    let cells = db::result_row(row_i);
    if row_i >= original_nrows {
        let _ = db::result_remove_row(row_i);
        with(|s| {
            s.cell_undo.push(CellUndo::DeleteRow {
                row: row_i,
                cells,
                was_original: false,
                queued_delete: false,
            });
            clamp_result_cursor(s);
            s.status = "discarded unsaved insert row · U undo".into();
        });
        return 1;
    }
    if pk_cols.is_empty() {
        set_status("delete row · table has no PRIMARY KEY");
        return -1;
    }
    let headers = db::result_columns();
    let mut where_parts = Vec::new();
    for pk in &pk_cols {
        let Some(pk_i) = headers.iter().position(|h| h == pk) else {
            set_status(&format!("delete row · PK `{pk}` not in grid"));
            return -1;
        };
        let Some(pk_val) = cells.get(pk_i) else {
            set_status("delete row · missing PK value");
            return -1;
        };
        where_parts.push(format!("{} = {}", quote_ident(pk), sql_literal(pk_val)));
    }
    let stmt = format!(
        "DELETE FROM {} WHERE {}",
        table_qual(&schema, &table),
        where_parts.join(" AND ")
    );
    let _ = db::result_remove_row(row_i);
    with(|s| {
        s.pending_deletes.push(stmt);
        s.original_nrows = (s.original_nrows - 1).max(0);
        s.cell_undo.push(CellUndo::DeleteRow {
            row: row_i,
            cells,
            was_original: true,
            queued_delete: true,
        });
        clamp_result_cursor(s);
        s.status = format!(
            "queued DELETE · {} delete(s) · u apply · U undo",
            s.pending_deletes.len()
        );
    });
    1
}

/// Undo last cell/row mutation (before Apply). Returns 1 if undone.
pub fn undo_last_cell_edit() -> i64 {
    let op = with(|s| s.cell_undo.pop());
    let Some(op) = op else {
        set_status("undo · nothing to undo");
        return 0;
    };
    match op {
        CellUndo::Cell {
            row,
            col,
            prev,
            queued_update,
        } => {
            let _ = db::set_result_cell(row, col, &prev);
            with(|s| {
                if queued_update {
                    s.pending_updates.pop();
                }
                s.result_row = row;
                s.result_col = col;
                s.status = "cell edit undone".into();
            });
            1
        }
        CellUndo::InsertRow => {
            let n = with(|s| s.original_nrows);
            let cur = db::result_row_count();
            if cur > n {
                let _ = db::result_truncate_rows(cur - 1);
            }
            with(|s| {
                clamp_result_cursor(s);
                s.status = "insert row undone".into();
            });
            1
        }
        CellUndo::DeleteRow {
            row,
            cells,
            was_original,
            queued_delete,
        } => {
            if !db::result_insert_row(row, &cells) {
                set_status("undo · restore row failed");
                return -1;
            }
            with(|s| {
                if queued_delete {
                    s.pending_deletes.pop();
                }
                if was_original {
                    s.original_nrows += 1;
                }
                s.result_row = row;
                s.result_col = 0;
                s.status = "delete row undone".into();
            });
            1
        }
    }
}

/// Apply queued DELETE/UPDATE/INSERT in one transaction, then refresh.
pub fn apply_row_updates() -> Result<i64> {
    let (updates, deletes, dbn, table) = with(|s| {
        let dbn = if s.table_db.is_empty() {
            tree::active_db()
        } else {
            s.table_db.clone()
        };
        (
            s.pending_updates.clone(),
            s.pending_deletes.clone(),
            dbn,
            s.table_name.clone(),
        )
    });
    let inserts = build_insert_stmts();
    if updates.is_empty() && deletes.is_empty() && inserts.is_empty() {
        set_status("apply · nothing pending");
        return Ok(0);
    }
    let mut script = String::from("BEGIN;\n");
    for stmt in deletes.iter().chain(updates.iter()).chain(inserts.iter()) {
        script.push_str(stmt.trim().trim_end_matches(';'));
        script.push_str(";\n");
    }
    script.push_str("COMMIT;");
    let n = run_sql_on(&dbn, &script)?;
    with(|s| {
        s.pending_updates.clear();
        s.pending_deletes.clear();
    });
    if !table.is_empty() {
        let _ = apply_table_filters()?;
    }
    set_status(&format!(
        "applied {} mutation(s)",
        deletes.len() + updates.len() + inserts.len()
    ));
    Ok(n)
}

/// Pipe-joined cells for the focused result column (Lyn chart helpers).
pub fn result_col_cells() -> String {
    let col = with(|s| s.result_col);
    if !db::result_has_grid() {
        return String::new();
    }
    let mut cells = Vec::new();
    for i in 0..db::result_row_count() {
        let row = db::result_row(i);
        cells.push(
            row.get(col as usize)
                .cloned()
                .unwrap_or_else(|| "NULL".into()),
        );
    }
    cells.join("|")
}

pub fn result_col_name() -> String {
    let col = with(|s| s.result_col);
    db::result_columns()
        .get(col as usize)
        .cloned()
        .unwrap_or_default()
}

pub fn set_status_msg(msg: &str) {
    set_status(msg);
}

/// Run a maintenance action slug (AdminAction).
pub fn admin_action(slug: &str) -> Result<String> {
    let conn = db::load_primary_source();
    let dbn = tree::active_db();

    // Product console templates — `admin_tree.toml` `[actions.*]`
    if let Some(sql) = crate::admin_tree::action_sql_for_db(slug, &conn.driver, &dbn) {
        if slug == "reset-pg-stat-statements" {
            let _ = run_sql_on(&dbn, &sql)?;
            set_status("pg_stat_statements reset");
            return Ok("ok".into());
        }
        set_console(&sql);
        set_status(&format!("{slug} loaded · edit · F5 run"));
        return Ok("prompt".into());
    }

    match slug {
        "dump" | "restore" => {
            set_status("dump/restore moved to ide_db.dump_restore (Lyn)");
            Ok("lyn".into())
        }
        "edit-connection" => {
            set_console(&db::conn_edit_form());
            set_status("edit connection · F5 applies key=value to datasources.toml");
            Ok("prompt".into())
        }
        "duplicate-connection" => match db::duplicate_active_source() {
            Ok(msg) => {
                set_status(&msg);
                set_console(&format!(
                    "-- {msg}\n-- path: {}\n-- cycle source with [ ] to switch\n",
                    db::datasources_path().display()
                ));
                Ok("ok".into())
            }
            Err(e) => {
                set_status(&format!("duplicate · {e}"));
                Ok("err".into())
            }
        },
        "delete-connection" => match db::delete_active_source() {
            Ok(msg) => {
                set_status(&msg);
                set_console(&format!("-- {msg}\n"));
                let _ = tree::boot();
                Ok("ok".into())
            }
            Err(e) => {
                set_status(&format!("delete · {e}"));
                Ok("err".into())
            }
        },
        "schema-diff" | "schema-diff-ddl" | "data-compare" => {
            set_status("compare moved to ide_db.compare (Lyn)");
            Ok("lyn".into())
        }
        _ => {
            set_status(&format!("unknown admin action: {slug}"));
            Ok("unknown".into())
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn cell_edit_queues_pk_update() {
        reset();
        with(|s| {
            s.table_db = "db".into();
            s.table_schema = "public".into();
            s.table_name = "t".into();
            s.pk_cols = vec!["id".into()];
            s.result_row = 0;
            s.result_col = 1;
            s.original_nrows = 1;
        });
        db::store_query_result("t", " id | name \n----+------\n 1  | old \n(1 row)");
        with(|s| s.original_nrows = 1);
        let _ = cell_edit_begin();
        with(|s| s.cell_draft = "new".into());
        assert_eq!(cell_edit_confirm(), 1);
        assert_eq!(pending_count(), 1);
        let preview = pending_preview();
        assert!(preview.contains("UPDATE"), "{preview}");
        assert!(preview.contains("\"name\""), "{preview}");
        assert!(preview.contains("'new'"), "{preview}");
        assert!(preview.contains("\"id\" = '1'"), "{preview}");
    }

    #[test]
    fn undo_restores_cell_and_pending() {
        reset();
        with(|s| {
            s.table_db = "db".into();
            s.table_schema = "public".into();
            s.table_name = "t".into();
            s.pk_cols = vec!["id".into()];
            s.original_nrows = 1;
            s.result_row = 0;
            s.result_col = 1;
        });
        db::store_query_result("t", " id | name \n----+------\n 1  | old \n(1 row)");
        with(|s| s.original_nrows = 1);
        with(|s| s.cell_draft = "new".into());
        assert_eq!(cell_edit_confirm(), 1);
        assert_eq!(pending_count(), 1);
        assert_eq!(undo_last_cell_edit(), 1);
        assert_eq!(pending_count(), 0);
        assert_eq!(db::result_row(0).get(1).map(|s| s.as_str()), Some("old"));
    }

    #[test]
    fn insert_and_delete_queue_mutations() {
        reset();
        with(|s| {
            s.table_db = "db".into();
            s.table_schema = "public".into();
            s.table_name = "t".into();
            s.pk_cols = vec!["id".into()];
            s.original_nrows = 1;
            s.result_row = 0;
            s.result_col = 0;
        });
        db::store_query_result("t", " id | name \n----+------\n 1  | old \n(1 row)");
        with(|s| s.original_nrows = 1);
        assert!(insert_result_row() >= 0);
        assert_eq!(db::result_row_count(), 2);
        assert!(pending_preview().contains("INSERT"), "{}", pending_preview());
        with(|s| {
            s.result_row = 0;
            s.result_col = 0;
        });
        assert_eq!(delete_result_row(), 1);
        assert!(pending_preview().contains("DELETE"), "{}", pending_preview());
        assert_eq!(with(|s| s.original_nrows), 0);
    }
}
