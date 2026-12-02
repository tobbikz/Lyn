//! Zap-like Explorer tree (Source → Admin/DBs → Schema → Tables/Views → Table).
//! Owned by the Lyn host so Enter / j/k behave like Zap, not painted fakes.

use std::cell::RefCell;
use std::path::PathBuf;

use crate::db::{self, PgConn};
use lyn::error::Result;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Kind {
    Source,
    Admin,
    /// Zap Admin group (Health, Roles, …) — expand only.
    AdminFolder,
    /// Zap AdminQuery — Enter runs `sql`.
    AdminQuery,
    /// Zap AdminAction — Enter dispatches `folder` slug.
    AdminAction,
    Database,
    Schema,
    /// Zap object folder under a schema (`Tables`, `Views`, …).
    Folder,
    Table,
    View,
}

#[derive(Debug, Clone)]
struct Node {
    kind: Kind,
    label: String,
    database: String,
    schema: String,
    table: String,
    /// Folder slug / action slug / admin query id.
    folder: String,
    /// Canned SQL for AdminQuery.
    sql: String,
    depth: u8,
    expanded: bool,
}

#[derive(Debug, Default)]
struct TreeState {
    nodes: Vec<Node>,
    selected: usize,
    structure: Vec<String>,
    structure_title: String,
    console_sql: String,
    active_db: String,
    filter: String,
    /// 0=all 1=tables 2=views 3=matviews 4=routines 5=sequences
    type_filter: u8,
    /// Last AdminAction slug from Enter.
    last_action: String,
    ready: bool,
}

thread_local! {
    static TREE: RefCell<TreeState> = const { RefCell::new(TreeState {
        nodes: Vec::new(),
        selected: 0,
        structure: Vec::new(),
        structure_title: String::new(),
        console_sql: String::new(),
        active_db: String::new(),
        filter: String::new(),
        type_filter: 0,
        last_action: String::new(),
        ready: false,
    }) };
}

pub fn reset() {
    TREE.with(|t| *t.borrow_mut() = TreeState::default());
}

fn with_tree<T>(f: impl FnOnce(&mut TreeState) -> T) -> T {
    TREE.with(|t| f(&mut t.borrow_mut()))
}

fn ensure_dbs(conn: &PgConn) -> Result<Vec<String>> {
    let _ = db::refresh_databases()?;
    let n = db::db_count();
    let mut out = Vec::new();
    for i in 0..n {
        out.push(db::db_name(i));
    }
    if out.is_empty() {
        out.push(conn.database.clone());
    }
    Ok(out)
}

fn schemas_for(conn: &PgConn, database: &str) -> Result<Vec<String>> {
    match conn.driver.as_str() {
        "sqlite" | "duckdb" => Ok(vec!["main".into()]),
        "mysql" | "clickhouse" | "mongo" => Ok(vec![database.to_string()]),
        "redis" => Ok(vec!["db".into()]),
        "mssql" => Ok(vec!["dbo".into()]),
        "elasticsearch" => Ok(vec!["_all".into()]),
        "trino" => Ok(vec!["default".into()]),
        "snowflake" => Ok(vec!["PUBLIC".into()]),
        "bigquery" => Ok(vec![database.to_string()]),
        _ => {
            let mut c = conn.clone();
            c.database = database.to_string();
            let sql = crate::packs::pg_schemas().ok_or_else(|| lyn::error::Error::Runtime {
                message: "missing explorer pack pg_schemas".into(),
            })?;
            let text = db::sql_on(&c, &sql, true)?;
            let schemas: Vec<String> = text
                .lines()
                .map(|s| s.trim().to_string())
                .filter(|s| !s.is_empty())
                .collect();
            if schemas.is_empty() {
                Ok(vec!["public".into()])
            } else {
                Ok(schemas)
            }
        }
    }
}

fn relations_for(conn: &PgConn, database: &str, schema: &str, folder: &str) -> Result<Vec<String>> {
    let mut c = conn.clone();
    if conn.driver != "sqlite" {
        c.database = database.to_string();
    }
    let sql = match conn.driver.as_str() {
        "redis" => {
            if folder == "views" || folder == "matviews" {
                return Ok(Vec::new());
            }
            "SCAN".into()
        }
        "mongo" => {
            if folder == "views" || folder == "matviews" {
                return Ok(Vec::new());
            }
            format!(
                "db.getSiblingDB('{}').getCollectionNames().join('\n')",
                database.replace('\'', "\'")
            )
        }
        "elasticsearch" => {
            if folder == "views" || folder == "matviews" {
                return Ok(Vec::new());
            }
            "GET /_cat/indices?h=index".into()
        }
        "trino" => {
            if folder == "matviews" {
                return Ok(Vec::new());
            }
            format!("SHOW TABLES FROM {database}.{schema}")
        }
        "snowflake" => {
            if folder == "matviews" {
                return Ok(Vec::new());
            }
            if folder == "views" {
                format!("SHOW VIEWS IN SCHEMA {schema}")
            } else {
                format!("SHOW TABLES IN SCHEMA {schema}")
            }
        }
        "bigquery" => {
            if folder == "views" || folder == "matviews" {
                return Ok(Vec::new());
            }
            format!("SELECT table_name FROM `{schema}.INFORMATION_SCHEMA.TABLES`")
        }
        other => match crate::packs::explorer_relation(other, folder, schema, database) {
            Some(s) if s.is_empty() => return Ok(Vec::new()),
            Some(s) => s,
            None => {
                return Err(lyn::error::Error::Runtime {
                    message: format!("explorer: no relation SQL for {other}"),
                });
            }
        },
    };
    let text = db::sql_on(&c, &sql, true)?;
    Ok(text
        .lines()
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty())
        .collect())
}

fn columns_for(conn: &PgConn, database: &str, schema: &str, table: &str) -> Result<Vec<String>> {
    let mut c = conn.clone();
    if conn.driver != "sqlite" {
        c.database = database.to_string();
    }
    let sql = match conn.driver.as_str() {
        "redis" => return Ok(vec![format!("TYPE {table}"), "TTL".into(), "VALUE".into()]),
        "mongo" => return Ok(vec!["_id ObjectId".into(), "(schema-less)".into()]),
        "elasticsearch" => {
            return Ok(vec![format!("GET /{table}/_mapping")]);
        }
        "trino" => format!("SHOW COLUMNS FROM {database}.{schema}.{table}"),
        "snowflake" => format!("DESCRIBE TABLE {schema}.{table}"),
        "bigquery" => format!(
            "SELECT column_name || ' ' || data_type FROM `{schema}.INFORMATION_SCHEMA.COLUMNS` \
             WHERE table_name = '{table}'"
        ),
        "clickhouse" => format!(
            "SELECT name || ' ' || type FROM system.columns \
             WHERE database = '{}' AND table = '{}' ORDER BY position",
            database.replace('\'', "''"),
            table.replace('\'', "''")
        ),
        "mssql" => format!(
            "SELECT c.name + ' ' + t.name FROM sys.columns c \
             JOIN sys.types t ON t.user_type_id = c.user_type_id \
             JOIN sys.tables tb ON tb.object_id = c.object_id \
             JOIN sys.schemas s ON s.schema_id = tb.schema_id \
             WHERE s.name = '{}' AND tb.name = '{}' ORDER BY c.column_id",
            schema.replace('\'', "''"),
            table.replace('\'', "''")
        ),
        other => match crate::packs::explorer_columns(other, schema, table) {
            Some(s) => s,
            None => format!(
                "SELECT column_name || ' ' || data_type \
                 FROM information_schema.columns \
                 WHERE table_schema = '{}' AND table_name = '{}' \
                 ORDER BY ordinal_position",
                schema.replace('\'', "''"),
                table.replace('\'', "''")
            ),
        },
    };
    let text = db::sql_on(&c, &sql, true)?;
    Ok(text
        .lines()
        .map(|s| s.trim().to_string())
        .filter(|s| !s.is_empty())
        .collect())
}

fn node(
    kind: Kind,
    label: impl Into<String>,
    database: impl Into<String>,
    schema: impl Into<String>,
    table: impl Into<String>,
    folder: impl Into<String>,
    depth: u8,
) -> Node {
    Node {
        kind,
        label: label.into(),
        database: database.into(),
        schema: schema.into(),
        table: table.into(),
        folder: folder.into(),
        sql: String::new(),
        depth,
        expanded: false,
    }
}

fn aq(label: &str, id: &str, sql: impl Into<String>, depth: u8) -> Node {
    Node {
        kind: Kind::AdminQuery,
        label: label.into(),
        database: String::new(),
        schema: String::new(),
        table: id.into(),
        folder: id.into(),
        sql: sql.into(),
        depth,
        expanded: false,
    }
}

fn aa(label: &str, slug: &str, depth: u8) -> Node {
    Node {
        kind: Kind::AdminAction,
        label: label.into(),
        database: String::new(),
        schema: String::new(),
        table: slug.into(),
        folder: slug.into(),
        sql: String::new(),
        depth,
        expanded: false,
    }
}

fn afolder(label: &str, slug: &str, depth: u8) -> Node {
    node(Kind::AdminFolder, label, "", "", "", slug, depth)
}

/// Bootstrap tree: Source (expanded) + Admin + databases.
pub fn boot() -> Result<()> {
    let conn = db::load_primary_source();
    let dbs = ensure_dbs(&conn)?;
    with_tree(|st| {
        st.nodes.clear();
        st.nodes.push(Node {
            kind: Kind::Source,
            label: format!("●  {} [{}]", conn.name, conn.role),
            database: conn.database.clone(),
            schema: String::new(),
            table: String::new(),
            folder: String::new(),
            sql: String::new(),
            depth: 0,
            expanded: true,
        });
        st.nodes.push(node(Kind::Admin, "❖ Admin", "", "", "", "admin", 1));
        for dbn in &dbs {
            st.nodes.push(node(Kind::Database, dbn.clone(), dbn.clone(), "", "", "", 1));
        }
        st.selected = 0;
        st.ready = true;
        st.active_db = conn.database.clone();
        st.console_sql = format!("-- {}\nSELECT 1 AS ok;", conn.name);
        fill_structure(st, &conn);
    });
    Ok(())
}

fn fill_structure(st: &mut TreeState, conn: &PgConn) {
    let Some(n) = st.nodes.get(st.selected).cloned() else {
        st.structure.clear();
        return;
    };
    match n.kind {
        Kind::Source | Kind::Admin => {
            st.structure_title = format!("structure · {} · properties", conn.name);
            st.structure = vec![
                "CONNECTION".into(),
                format!("name: {}", conn.name),
                format!("driver: {}", crate::db::driver_display(&conn.driver)),
                format!("role: {}", conn.role),
                format!(
                    "read-only: {}",
                    if conn.read_only { "yes" } else { "no" }
                ),
                format!("host: {}", conn.host),
                format!("port: {}", conn.port),
                format!("user: {}", conn.user),
                format!("database: {}", conn.database),
                format!("ssl: {}", conn.ssl_mode),
                String::new(),
                "CREATE".into(),
                "n New object".into(),
                "e edit connection".into(),
                String::new(),
                format!(
                    "{} · {}:{}",
                    crate::db::driver_display(&conn.driver),
                    conn.host,
                    conn.port
                ),
            ];
        }
        Kind::AdminFolder => {
            st.structure_title = format!("structure · Admin · {}", n.label);
            st.structure = vec![
                "ADMIN".into(),
                format!("folder: {}", n.label),
                "Enter expand".into(),
            ];
        }
        Kind::AdminQuery => {
            st.structure_title = format!("structure · Admin · {}", n.label);
            st.structure = vec![
                "ADMIN QUERY".into(),
                format!("{}", n.label),
                String::new(),
                "SQL".into(),
            ];
            for line in n.sql.lines().take(12) {
                st.structure.push(line.to_string());
            }
            st.structure.push(String::new());
            st.structure.push("Enter run · results".into());
        }
        Kind::AdminAction => {
            st.structure_title = format!("structure · Admin · {}", n.label);
            st.structure = vec![
                "ADMIN ACTION".into(),
                format!("{}", n.label),
                format!("slug: {}", n.folder),
                "Enter run action".into(),
            ];
        }
        Kind::Database => {
            st.structure_title = format!("structure · {} · database", n.database);
            st.structure = vec![
                "DATABASE".into(),
                format!("name: {}", n.database),
                format!("host: {}", conn.host),
                "Enter expand · schemas".into(),
            ];
        }
        Kind::Schema => {
            st.structure_title = format!("structure · {} · schema", n.schema);
            st.structure = vec![
                "SCHEMA".into(),
                format!("database: {}", n.database),
                format!("schema: {}", n.schema),
                "Enter expand · Tables / Views".into(),
            ];
        }
        Kind::Folder => {
            st.structure_title = format!("structure · {} · {}", n.schema, n.label);
            st.structure = vec![
                "FOLDER".into(),
                format!("{}", n.label),
                format!("{}.{}", n.database, n.schema),
                "Enter expand · objects".into(),
            ];
        }
        Kind::Table | Kind::View => {
            let kind_l = if n.kind == Kind::View { "VIEW" } else { "TABLE" };
            st.structure_title = format!("structure · {} · columns", n.table);
            st.structure = vec![
                kind_l.into(),
                format!("{}.{}", n.schema, n.table),
                String::new(),
                "COLUMNS".into(),
            ];
            if let Ok(cols) = columns_for(conn, &n.database, &n.schema, &n.table) {
                for c in cols {
                    st.structure.push(c);
                }
            }
            st.structure.push(String::new());
            st.structure.push("Enter open · SELECT * LIMIT".into());
        }
    }
}

fn type_filter_label(f: u8) -> &'static str {
    match f {
        1 => "tables",
        2 => "views",
        3 => "matviews",
        4 => "routines",
        5 => "sequences",
        _ => "all",
    }
}

fn node_matches_type_filter(st: &TreeState, n: &Node) -> bool {
    match st.type_filter {
        0 => true,
        1 => match n.kind {
            Kind::Table => true,
            Kind::Folder => n.folder == "tables",
            Kind::View => false,
            Kind::Source
            | Kind::Admin
            | Kind::AdminFolder
            | Kind::AdminQuery
            | Kind::AdminAction
            | Kind::Database
            | Kind::Schema => true,
        },
        2 => match n.kind {
            Kind::View => n.folder == "views",
            Kind::Folder => n.folder == "views",
            Kind::Table => false,
            Kind::Source
            | Kind::Admin
            | Kind::AdminFolder
            | Kind::AdminQuery
            | Kind::AdminAction
            | Kind::Database
            | Kind::Schema => true,
        },
        3 => match n.kind {
            Kind::View => n.folder == "matviews",
            Kind::Folder => n.folder == "matviews",
            Kind::Table => false,
            Kind::Source
            | Kind::Admin
            | Kind::AdminFolder
            | Kind::AdminQuery
            | Kind::AdminAction
            | Kind::Database
            | Kind::Schema => true,
        },
        4 => match n.kind {
            Kind::Folder => n.folder == "routines" || n.folder == "functions",
            Kind::Table | Kind::View => false,
            Kind::Source
            | Kind::Admin
            | Kind::AdminFolder
            | Kind::AdminQuery
            | Kind::AdminAction
            | Kind::Database
            | Kind::Schema => true,
        },
        5 => match n.kind {
            Kind::Folder => n.folder == "sequences",
            Kind::Table | Kind::View => false,
            Kind::Source
            | Kind::Admin
            | Kind::AdminFolder
            | Kind::AdminQuery
            | Kind::AdminAction
            | Kind::Database
            | Kind::Schema => true,
        },
        _ => true,
    }
}

fn visible_indices(st: &TreeState) -> Vec<usize> {
    let f = st.filter.trim().to_lowercase();
    let mut keep = vec![false; st.nodes.len()];
    for (i, n) in st.nodes.iter().enumerate() {
        if !node_matches_type_filter(st, n) {
            continue;
        }
        let text_ok = f.is_empty()
            || format!("{} {} {}", n.label, n.table, n.schema)
                .to_lowercase()
                .contains(&f);
        if text_ok {
            keep[i] = true;
            let mut depth = n.depth;
            for j in (0..i).rev() {
                if st.nodes[j].depth < depth {
                    keep[j] = true;
                    depth = st.nodes[j].depth;
                    if depth == 0 {
                        break;
                    }
                }
            }
        }
    }
    // When type filter is active, drop Table/View/Folder leaves that don't match
    // even if kept as ancestors (ancestors already marked above only for matches).
    if st.type_filter != 0 {
        for (i, n) in st.nodes.iter().enumerate() {
            if keep[i]
                && matches!(n.kind, Kind::Table | Kind::View | Kind::Folder)
                && !node_matches_type_filter(st, n)
            {
                keep[i] = false;
            }
        }
    }
    keep.iter()
        .enumerate()
        .filter_map(|(i, k)| if *k { Some(i) } else { None })
        .collect()
}

pub fn cycle_type_filter() -> String {
    with_tree(|st| {
        st.type_filter = match st.type_filter {
            0 => 1,
            1 => 2,
            2 => 3,
            3 => 4,
            4 => 5,
            _ => 0,
        };
        let label = type_filter_label(st.type_filter).to_string();
        let vis = visible_indices(st);
        if !vis.is_empty() && !vis.contains(&st.selected) {
            st.selected = vis[0];
        }
        label
    })
}

pub fn type_filter_get() -> String {
    with_tree(|st| type_filter_label(st.type_filter).to_string())
}

fn sel_visible_pos(st: &TreeState) -> usize {
    let vis = visible_indices(st);
    vis.iter().position(|&i| i == st.selected).unwrap_or(0)
}

pub fn count() -> i64 {
    if !with_tree(|st| st.ready) {
        let _ = boot();
    }
    with_tree(|st| visible_indices(st).len() as i64)
}

pub fn selected() -> i64 {
    with_tree(|st| sel_visible_pos(st) as i64)
}

pub fn label(i: i64) -> String {
    with_tree(|st| {
        let vis = visible_indices(st);
        let Some(&idx) = vis.get(i as usize) else {
            return String::new();
        };
        st.nodes.get(idx).map(format_label).unwrap_or_default()
    })
}

fn format_label(n: &Node) -> String {
    let pad = "  ".repeat(n.depth as usize);
    let mark = match n.kind {
        Kind::Source
        | Kind::Admin
        | Kind::AdminQuery
        | Kind::AdminAction
        | Kind::Table
        | Kind::View => "",
        Kind::AdminFolder | Kind::Database | Kind::Schema | Kind::Folder if n.expanded => "▾ ",
        Kind::AdminFolder | Kind::Database | Kind::Schema | Kind::Folder => "▸ ",
    };
    format!("{pad}{mark}{}", n.label)
}

pub fn kind(i: i64) -> String {
    with_tree(|st| {
        let vis = visible_indices(st);
        let Some(&idx) = vis.get(i as usize) else {
            return "none".into();
        };
        st.nodes
            .get(idx)
            .map(|n| match n.kind {
                Kind::Source => "source",
                Kind::Admin => "admin",
                Kind::AdminFolder => "admin_folder",
                Kind::AdminQuery => "admin_query",
                Kind::AdminAction => "admin_action",
                Kind::Database => "database",
                Kind::Schema => "schema",
                Kind::Folder => "folder",
                Kind::Table => "table",
                Kind::View => "view",
            })
            .unwrap_or("none")
            .to_string()
    })
}

pub fn move_sel(delta: i64) {
    with_tree(|st| {
        let vis = visible_indices(st);
        if vis.is_empty() {
            return;
        }
        let mut pos = sel_visible_pos(st) as i64 + delta;
        if pos < 0 {
            pos = 0;
        }
        if pos >= vis.len() as i64 {
            pos = vis.len() as i64 - 1;
        }
        st.selected = vis[pos as usize];
        if let Some(node) = st.nodes.get(st.selected) {
            if !node.database.is_empty() {
                st.active_db = node.database.clone();
            }
        }
        let conn = db::load_primary_source();
        fill_structure(st, &conn);
    });
}

pub fn structure_title() -> String {
    with_tree(|st| {
        if st.structure_title.is_empty() {
            "structure · properties".into()
        } else {
            st.structure_title.clone()
        }
    })
}

pub fn structure_count() -> i64 {
    with_tree(|st| st.structure.len() as i64)
}

pub fn structure_line(i: i64) -> String {
    with_tree(|st| {
        st.structure
            .get(i as usize)
            .cloned()
            .unwrap_or_default()
    })
}

pub fn console_sql() -> String {
    with_tree(|st| {
        if st.console_sql.is_empty() {
            "SELECT 1 AS ok;".into()
        } else {
            st.console_sql.clone()
        }
    })
}

pub fn set_console_sql(sql: &str) {
    with_tree(|st| {
        st.console_sql = sql.to_string();
    });
}

pub fn last_action() -> String {
    with_tree(|st| st.last_action.clone())
}

/// Database / schema / table of current selection (for studio filter wells).
pub fn active_db() -> String {
    with_tree(|st| {
        if st.active_db.is_empty() {
            db::load_primary_source().database
        } else {
            st.active_db.clone()
        }
    })
}

pub fn filter_get() -> String {
    with_tree(|st| st.filter.clone())
}

pub fn filter_set(s: &str) {
    with_tree(|st| {
        st.filter = s.to_string();
        let vis = visible_indices(st);
        if !vis.is_empty() && !vis.contains(&st.selected) {
            st.selected = vis[0];
        }
        let conn = db::load_primary_source();
        fill_structure(st, &conn);
    });
}

pub fn filter_push(ch: &str) {
    with_tree(|st| {
        if ch.chars().count() == 1 {
            st.filter.push_str(ch);
        }
        let vis = visible_indices(st);
        if !vis.is_empty() && !vis.contains(&st.selected) {
            st.selected = vis[0];
        }
        let conn = db::load_primary_source();
        fill_structure(st, &conn);
    });
}

pub fn filter_backspace() {
    with_tree(|st| {
        st.filter.pop();
        let vis = visible_indices(st);
        if !vis.is_empty() && !vis.contains(&st.selected) {
            st.selected = vis[0];
        }
        let conn = db::load_primary_source();
        fill_structure(st, &conn);
    });
}

pub fn filter_clear() {
    filter_set("");
}

/// Enter on selection — Zap `toggle_selected` / open table.
pub fn enter() -> Result<String> {
    if !with_tree(|st| st.ready) {
        boot()?;
    }
    let conn = db::load_primary_source();
    let (kind, sel, n) = with_tree(|st| {
        let sel = st.selected;
        let node = st.nodes.get(sel).cloned();
        let kind = node.as_ref().map(|x| x.kind);
        (kind, sel, node)
    });
    let Some(kind) = kind else {
        return Ok("noop".into());
    };
    let n = n.unwrap();
    match kind {
        Kind::Source => {
            with_tree(|st| {
                st.nodes[sel].expanded = !st.nodes[sel].expanded;
            });
            with_tree(|st| rebuild_source_children(st, &conn))?;
            with_tree(|st| fill_structure(st, &conn));
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            Ok(if expanded {
                "expand".into()
            } else {
                "collapse".into()
            })
        }
        Kind::Admin => {
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            if expanded {
                with_tree(|st| {
                    collapse_children(st, sel);
                    st.nodes[sel].expanded = false;
                    fill_structure(st, &conn);
                });
                Ok("collapse".into())
            } else {
                with_tree(|st| {
                    st.nodes[sel].expanded = true;
                    insert_admin_root_children(st, sel + 1);
                    fill_structure(st, &conn);
                });
                Ok("expand".into())
            }
        }
        Kind::AdminFolder => {
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            let slug = n.folder.clone();
            if expanded {
                with_tree(|st| {
                    collapse_children(st, sel);
                    st.nodes[sel].expanded = false;
                    fill_structure(st, &conn);
                });
                Ok("collapse".into())
            } else {
                with_tree(|st| {
                    st.nodes[sel].expanded = true;
                    insert_admin_folder_children(st, sel + 1, &slug, n.depth + 1);
                    fill_structure(st, &conn);
                });
                Ok("expand".into())
            }
        }
        Kind::AdminQuery => {
            with_tree(|st| {
                st.console_sql = format!("-- Admin · {}\n{}", n.label, n.sql);
            });
            let c = conn.clone();
            // Admin queries run against the connection default DB (any driver).
            match db::sql_on(&c, &n.sql, false) {
                Ok(text) => db::store_query_result(&c.name, &text),
                Err(e) => db::store_query_result(&c.name, &format!("{e}")),
            }
            with_tree(|st| fill_structure(st, &conn));
            // Stdlib behavior (Zap-parity): AdminQuery opens a modal grid — not only Results.
            let title = n.label.trim().to_string();
            lyn::tui::modal_results(&title);
            Ok("open_admin".into())
        }
        Kind::AdminAction => {
            with_tree(|st| st.last_action = n.folder.clone());
            Ok("admin_action".into())
        }
        Kind::Database => {
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            if expanded {
                with_tree(|st| {
                    collapse_children(st, sel);
                    st.nodes[sel].expanded = false;
                    fill_structure(st, &conn);
                });
                Ok("collapse".into())
            } else {
                let schemas = schemas_for(&conn, &n.database)?;
                with_tree(|st| {
                    st.nodes[sel].expanded = true;
                    st.active_db = n.database.clone();
                    let mut at = sel + 1;
                    for sch in schemas {
                        st.nodes.insert(
                            at,
                            node(
                                Kind::Schema,
                                sch.clone(),
                                n.database.clone(),
                                sch,
                                "",
                                "",
                                2,
                            ),
                        );
                        at += 1;
                    }
                    fill_structure(st, &conn);
                });
                Ok("expand".into())
            }
        }
        Kind::Schema => {
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            if expanded {
                with_tree(|st| {
                    collapse_children(st, sel);
                    st.nodes[sel].expanded = false;
                    fill_structure(st, &conn);
                });
                Ok("collapse".into())
            } else {
                // Zap: schema → Tables / Views / Matviews / Routines / Sequences
                let tables = relations_for(&conn, &n.database, &n.schema, "tables")?;
                let views = relations_for(&conn, &n.database, &n.schema, "views")?;
                let matviews = relations_for(&conn, &n.database, &n.schema, "matviews")
                    .unwrap_or_default();
                let routines = relations_for(&conn, &n.database, &n.schema, "routines")
                    .unwrap_or_default();
                let sequences = relations_for(&conn, &n.database, &n.schema, "sequences")
                    .unwrap_or_default();
                with_tree(|st| {
                    st.nodes[sel].expanded = true;
                    st.active_db = n.database.clone();
                    let mut at = sel + 1;
                    for (label, slug, nonempty) in [
                        ("Tables", "tables", !tables.is_empty()),
                        ("Views", "views", !views.is_empty()),
                        ("Materialized views", "matviews", !matviews.is_empty()),
                        ("Routines", "routines", !routines.is_empty()),
                        ("Sequences", "sequences", !sequences.is_empty()),
                    ] {
                        if !nonempty {
                            continue;
                        }
                        st.nodes.insert(
                            at,
                            node(
                                Kind::Folder,
                                label,
                                n.database.clone(),
                                n.schema.clone(),
                                "",
                                slug,
                                3,
                            ),
                        );
                        at += 1;
                    }
                    fill_structure(st, &conn);
                });
                Ok("expand".into())
            }
        }
        Kind::Folder => {
            let expanded = with_tree(|st| st.nodes[sel].expanded);
            if expanded {
                with_tree(|st| {
                    collapse_children(st, sel);
                    st.nodes[sel].expanded = false;
                    fill_structure(st, &conn);
                });
                Ok("collapse".into())
            } else {
                let rels = relations_for(&conn, &n.database, &n.schema, &n.folder)?;
                let as_view = n.folder == "views" || n.folder == "matviews";
                with_tree(|st| {
                    st.nodes[sel].expanded = true;
                    st.active_db = n.database.clone();
                    let mut at = sel + 1;
                    for t in rels {
                        let kind = if as_view { Kind::View } else { Kind::Table };
                        st.nodes.insert(
                            at,
                            node(
                                kind,
                                t.clone(),
                                n.database.clone(),
                                n.schema.clone(),
                                t,
                                n.folder.clone(),
                                4,
                            ),
                        );
                        at += 1;
                    }
                    fill_structure(st, &conn);
                });
                Ok("expand".into())
            }
        }
        Kind::Table | Kind::View => {
            crate::studio::bind_table(&n.database, &n.schema, &n.table);
            let sql = crate::studio::build_table_sql();
            with_tree(|st| {
                st.active_db = n.database.clone();
                st.console_sql = format!(
                    "-- {}.{}.{}\n{};",
                    n.database, n.schema, n.table, sql
                );
            });
            crate::studio::set_console(&format!(
                "-- {}.{}.{}\n{};",
                n.database, n.schema, n.table, sql
            ));
            let mut c = conn.clone();
            c.database = n.database.clone();
            match db::sql_on(&c, &sql, false) {
                Ok(text) => db::store_query_result(&c.name, &text),
                Err(e) => db::store_query_result(&c.name, &format!("{e}")),
            }
            crate::studio::note_result_snapshot();
            with_tree(|st| fill_structure(st, &conn));
            Ok("open_table".into())
        }
    }
}

fn insert_admin_root_children(st: &mut TreeState, at: usize) {
    let driver = db::load_primary_source().driver;
    let folders = crate::admin_tree::root_folders(&driver);
    let mut at = at;
    for (label, slug) in folders {
        st.nodes.insert(at, afolder(&label, &slug, 2));
        at += 1;
    }
}

fn insert_admin_folder_children(st: &mut TreeState, at: usize, slug: &str, depth: u8) {
    let driver = db::load_primary_source().driver;
    let mut kids: Vec<Node> = Vec::new();

    // Dynamic folders stay in the host (filesystem / session state).
    match slug {
        "saved" => {
            let dir = std::env::var_os("HOME")
                .map(PathBuf::from)
                .map(|h| h.join(".config/zap/queries"));
            let mut found = false;
            if let Some(dir) = dir {
                if let Ok(rd) = std::fs::read_dir(dir) {
                    let mut files: Vec<_> = rd.filter_map(|e| e.ok()).collect();
                    files.sort_by_key(|e| e.file_name());
                    for (i, e) in files.into_iter().take(40).enumerate() {
                        let path = e.path();
                        if path.extension().and_then(|x| x.to_str()) != Some("sql") {
                            continue;
                        }
                        let name = path
                            .file_stem()
                            .and_then(|s| s.to_str())
                            .unwrap_or("query")
                            .to_string();
                        let body = std::fs::read_to_string(&path).unwrap_or_default();
                        kids.push(aq(&name, &format!("file-{i}"), &body, depth));
                        found = true;
                    }
                }
            }
            if !found {
                kids.push(aq(
                    "(no saved queries)",
                    "saved-empty",
                    "-- save .sql under ~/.config/zap/queries",
                    depth,
                ));
            }
        }
        "history" => {
            let hn = crate::studio::history_count();
            let bn = crate::studio::bookmark_count();
            for i in 0..bn {
                let sql = crate::studio::bookmark_line(i);
                kids.push(aq(
                    &format!("★ {}", left(&sql, 40)),
                    &format!("bookmark-{i}"),
                    &sql,
                    depth,
                ));
            }
            for i in 0..hn.min(40) {
                let sql = crate::studio::history_line(i);
                kids.push(aq(
                    &format!("hist {}", left(&sql, 40)),
                    &format!("hist-{i}"),
                    &sql,
                    depth,
                ));
            }
            if bn == 0 && hn == 0 {
                kids.push(aq(
                    "(empty history)",
                    "hist-empty",
                    "-- run queries to fill history",
                    depth,
                ));
            }
        }
        _ => {
            for leaf in crate::admin_tree::folder_leaves(&driver, slug) {
                match leaf {
                    crate::admin_tree::AdminLeaf::Query { label, id, sql } => {
                        kids.push(aq(&label, &id, &sql, depth));
                    }
                    crate::admin_tree::AdminLeaf::Action { label, slug } => {
                        kids.push(aa(&label, &slug, depth));
                    }
                }
            }
        }
    }

    let mut at = at;
    for k in kids {
        st.nodes.insert(at, k);
        at += 1;
    }
}

fn left(s: &str, n: usize) -> String {
    let t = s.split_whitespace().collect::<Vec<_>>().join(" ");
    if t.chars().count() <= n {
        t
    } else {
        format!("{}…", t.chars().take(n).collect::<String>())
    }
}

pub fn run_console() -> Result<i64> {
    if !with_tree(|st| st.ready) {
        boot()?;
    }
    let (sql, dbname) = with_tree(|st| {
        let dbname = if st.active_db.is_empty() {
            db::load_primary_source().database
        } else {
            st.active_db.clone()
        };
        (st.console_sql.clone(), dbname)
    });
    let mut c = db::load_primary_source();
    c.database = dbname;
    match db::sql_on(&c, &sql, false) {
        Ok(text) => db::store_query_result(&c.name, &text),
        Err(e) => db::store_query_result(&c.name, &format!("{e}")),
    }
    Ok(db::line_count())
}

fn collapse_children(st: &mut TreeState, parent: usize) {
    let depth = st.nodes[parent].depth;
    let i = parent + 1;
    while i < st.nodes.len() {
        if st.nodes[i].depth <= depth {
            break;
        }
        st.nodes.remove(i);
    }
}

pub fn collapse_all() -> Result<()> {
    let conn = db::load_primary_source();
    with_tree(|st| {
        if st.nodes.is_empty() {
            return;
        }
        st.nodes[0].expanded = true;
        st.selected = 0;
    });
    with_tree(|st| rebuild_source_children(st, &conn))?;
    with_tree(|st| fill_structure(st, &conn));
    Ok(())
}

fn rebuild_source_children(st: &mut TreeState, conn: &PgConn) -> Result<()> {
    if !st.nodes.is_empty() {
        st.nodes.truncate(1);
    }
    if st.nodes[0].expanded {
        st.nodes
            .push(node(Kind::Admin, "❖ Admin", "", "", "", "admin", 1));
        for dbn in ensure_dbs(conn)? {
            st.nodes
                .push(node(Kind::Database, dbn.clone(), dbn, "", "", "", 1));
        }
    }
    if st.selected >= st.nodes.len() {
        st.selected = st.nodes.len().saturating_sub(1);
    }
    Ok(())
}
