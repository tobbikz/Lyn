//! Schema / data compare (port of archive `run_schema_diff` / `run_data_compare`).

use lyn::error::{Error, Result};

#[derive(Debug, Clone)]
struct DiffSide {
    database: Option<String>,
    schema: String,
}


fn parse_diff_side(raw: &str, default_db: Option<&str>) -> Result<DiffSide> {
    let s = raw.trim();
    if s.is_empty() {
        return Err(Error::Runtime {
            message: "empty diff side".into(),
        });
    }
    if let Some((db, sch)) = s.split_once('.') {
        Ok(DiffSide {
            database: Some(db.trim().into()),
            schema: sch.trim().into(),
        })
    } else {
        Ok(DiffSide {
            database: default_db.map(|d| d.to_string()),
            schema: s.into(),
        })
    }
}

pub fn parse_schema_diff_spec(spec: &str, default_db: Option<&str>) -> Result<(DiffSide, DiffSide)> {
    let spec = spec.trim();
    let (left_raw, right_raw) = if let Some((a, b)) = spec.split_once("..") {
        (a.trim(), b.trim())
    } else if let Some((a, b)) = spec.split_once("->") {
        (a.trim(), b.trim())
    } else if let Some((a, b)) = spec.split_once(" vs ") {
        (a.trim(), b.trim())
    } else {
        return Err(Error::Runtime {
            message: "use left..right (schema or database.schema)".into(),
        });
    };
    if left_raw.is_empty() || right_raw.is_empty() {
        return Err(Error::Runtime {
            message: "both sides required: left..right".into(),
        });
    }
    Ok((
        parse_diff_side(left_raw, default_db)?,
        parse_diff_side(right_raw, default_db)?,
    ))
}

#[derive(Debug, Clone)]
struct TableSide {
    database: Option<String>,
    schema: String,
    table: String,
}


fn parse_table_side(raw: &str, default_db: Option<&str>) -> Result<TableSide> {
    let s = raw.trim();
    let parts: Vec<&str> = s
        .split('.')
        .map(str::trim)
        .filter(|p| !p.is_empty())
        .collect();
    match parts.len() {
        3 => Ok(TableSide {
            database: Some(parts[0].into()),
            schema: parts[1].into(),
            table: parts[2].into(),
        }),
        2 => Ok(TableSide {
            database: default_db.map(|d| d.to_string()),
            schema: parts[0].into(),
            table: parts[1].into(),
        }),
        _ => Err(Error::Runtime {
            message: "use schema.table or database.schema.table".into(),
        }),
    }
}

pub fn parse_table_compare_spec(
    spec: &str,
    default_db: Option<&str>,
) -> Result<(TableSide, TableSide)> {
    let spec = spec.trim();
    let (left_raw, right_raw) = if let Some((a, b)) = spec.split_once("..") {
        (a.trim(), b.trim())
    } else if let Some((a, b)) = spec.split_once("->") {
        (a.trim(), b.trim())
    } else {
        return Err(Error::Runtime {
            message: "use left_table..right_table".into(),
        });
    };
    if left_raw.is_empty() || right_raw.is_empty() {
        return Err(Error::Runtime {
            message: "both tables required: left..right".into(),
        });
    }
    Ok((
        parse_table_side(left_raw, default_db)?,
        parse_table_side(right_raw, default_db)?,
    ))
}

/// First non-comment line that looks like a `left..right` spec.
pub fn extract_spec(console: &str) -> Option<String> {
    for line in console.lines() {
        let t = line.trim();
        if t.is_empty() || t.starts_with("--") || t.starts_with('#') {
            continue;
        }
        if t.contains("..") || t.contains("->") || t.contains(" vs ") {
            return Some(t.to_string());
        }
    }
    None
}

/// Schema diff engine lives in Lyn (`ide_db.compare.run_schema_diff`).
/// Host only supplies sql/pack/grid IO (`db_sql_db`, `db_compare_pack_sql`, `db_store_diff_tsv`).
pub fn run_schema_diff(spec: &str) -> Result<String> {
    let _ = spec;
    Err(Error::Runtime {
        message: "schema-diff engine moved to ide_db.compare (Lyn)".into(),
    })
}

/// Schema-diff DDL lives in Lyn (`ide_db.compare.schema_diff_ddl_from_grid`).
pub fn schema_diff_ddl_from_grid() -> String {
    "-- schema-diff DDL moved to ide_db.compare (Lyn)\n".into()
}

/// Data compare lives in Lyn (`ide_db.compare.run_data_compare`).
pub fn run_data_compare(spec: &str) -> Result<String> {
    let _ = spec;
    Err(Error::Runtime {
        message: "data-compare engine moved to ide_db.compare (Lyn)".into(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parse_schema_sides() {
        let (l, r) = parse_schema_diff_spec("public..other", Some("db")).unwrap();
        assert_eq!(l.schema, "public");
        assert_eq!(r.schema, "other");
        assert_eq!(l.database.as_deref(), Some("db"));
        let (l2, r2) = parse_schema_diff_spec("a.public..b.public", None).unwrap();
        assert_eq!(l2.database.as_deref(), Some("a"));
        assert_eq!(r2.database.as_deref(), Some("b"));
    }

    #[test]
    fn parse_table_sides() {
        let (l, r) = parse_table_compare_spec("public.t1..public.t2", Some("db")).unwrap();
        assert_eq!(l.table, "t1");
        assert_eq!(r.table, "t2");
    }

    #[test]
    fn extract_ignores_comments() {
        let c = "-- schema-diff\n-- use left..right\npublic..staging\n";
        assert_eq!(extract_spec(c).as_deref(), Some("public..staging"));
    }
}
