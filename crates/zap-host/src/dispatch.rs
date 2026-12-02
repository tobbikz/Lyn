//! Zap Studio dispatch — moved out of Lyn eval.
use std::io::Write;
use lyn::error::{Error, Result};
use lyn::eval::Value;

pub fn studio_call(name: &str, values: &[Value], _out: &mut dyn Write) -> Result<Value> {
    if name == "db_ping" {
        return Ok(Value::Str(crate::db::ping()?));
    }
    if name == "db_session_status" {
        return Ok(Value::Str(crate::db::session_status()));
    }
    if name == "db_source" {
        return Ok(Value::Str(crate::db::sources_label()));
    }
    if name == "db_source_count" {
        return Ok(Value::Int(crate::db::source_count()));
    }
    if name == "db_source_at" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_source_at expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::source_at(*i)));
    }
    if name == "db_driver" {
        return Ok(Value::Str(
            crate::db::driver_display(&crate::db::load_primary_source().driver).into(),
        ));
    }
    if name == "db_source_row" {
        let Some(Value::Int(sel)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_source_row expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::source_row(*sel != 0)));
    }
    if name == "db_health" {
        return Ok(Value::Str(crate::db::health_badge()));
    }
    if name == "db_exec" {
        let Some(Value::Str(sql)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_exec expects Str".into(),
            });
        };
        return Ok(Value::Int(crate::db::exec(sql)?));
    }
    if name == "db_line" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_line expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::line(*i)));
    }
    if name == "db_lines" {
        return Ok(Value::Int(crate::db::line_count()));
    }
    if name == "db_meta" {
        return Ok(Value::Str(crate::db::meta()));
    }
    if name == "db_conn_name" {
        return Ok(Value::Str(crate::db::conn_name()));
    }
    if name == "db_conn_prop" {
        let Some(Value::Str(k)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_conn_prop expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::conn_prop(k)));
    }
    if name == "db_status" {
        return Ok(Value::Str(crate::db::connected_status()));
    }
    if name == "db_refresh" {
        return Ok(Value::Int(crate::db::refresh_databases()?));
    }
    if name == "db_count" {
        return Ok(Value::Int(crate::db::db_count()));
    }
    if name == "db_name" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_name expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::db_name(*i)));
    }
    if name == "db_tree_boot" {
        crate::tree::boot()?;
        return Ok(Value::Int(0));
    }
    if name == "db_tree_count" {
        return Ok(Value::Int(crate::tree::count()));
    }
    if name == "db_tree_selected" {
        return Ok(Value::Int(crate::tree::selected()));
    }
    if name == "db_tree_label" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_label expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::tree::label(*i)));
    }
    if name == "db_tree_kind" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_kind expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::tree::kind(*i)));
    }
    if name == "db_tree_move" {
        let Some(Value::Int(d)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_move expects Int".into(),
            });
        };
        crate::tree::move_sel(*d);
        return Ok(Value::Unit);
    }
    if name == "db_tree_enter" {
        return Ok(Value::Str(crate::tree::enter()?));
    }
    if name == "db_tree_structure_title" {
        return Ok(Value::Str(crate::tree::structure_title()));
    }
    if name == "db_tree_structure_count" {
        return Ok(Value::Int(crate::tree::structure_count()));
    }
    if name == "db_tree_structure_line" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_structure_line expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::tree::structure_line(*i)));
    }
    if name == "db_tree_console" {
        return Ok(Value::Str(crate::tree::console_sql()));
    }
    if name == "db_tree_collapse_all" {
        crate::tree::collapse_all()?;
        return Ok(Value::Int(0));
    }
    if name == "db_tree_run" {
        return Ok(Value::Int(crate::tree::run_console()?));
    }
    if name == "db_tree_active_db" {
        return Ok(Value::Str(crate::tree::active_db()));
    }
    if name == "db_tree_filter" {
        return Ok(Value::Str(crate::tree::filter_get()));
    }
    if name == "db_tree_filter_set" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_filter_set expects Str".into(),
            });
        };
        crate::tree::filter_set(s);
        return Ok(Value::Unit);
    }
    if name == "db_tree_filter_push" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_tree_filter_push expects Str".into(),
            });
        };
        crate::tree::filter_push(s);
        return Ok(Value::Unit);
    }
    if name == "db_tree_filter_backspace" {
        crate::tree::filter_backspace();
        return Ok(Value::Unit);
    }
    if name == "db_tree_filter_clear" {
        crate::tree::filter_clear();
        return Ok(Value::Unit);
    }
    if name == "db_tree_last_action" {
        return Ok(Value::Str(crate::tree::last_action()));
    }
    if name == "db_tree_cycle_type_filter" {
        return Ok(Value::Str(crate::tree::cycle_type_filter()));
    }
    if name == "db_tree_type_filter" {
        return Ok(Value::Str(crate::tree::type_filter_get()));
    }
    if name == "zap_config_path" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "zap_config_path expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::config_path(name)));
    }
    if name == "zap_read_config" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "zap_read_config expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::read_config(name)));
    }
    if name == "db_active_source_index" {
        return Ok(Value::Int(crate::db::active_source_index()));
    }
    if name == "db_set_active_source" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_set_active_source expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::set_active_source_index(*i)?));
    }
    if name == "db_cycle_source" {
        return Ok(Value::Str(crate::db::cycle_active_source()?));
    }
    if name == "open_url" {
        let Some(Value::Str(url)) = values.first() else {
            return Err(Error::Runtime {
                message: "open_url expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::open_url(url)));
    }
    if name == "cli_run" {
        let (Some(Value::Str(tool)), Some(Value::Str(argv))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "cli_run expects (Str tool, Str argv_lines)".into(),
            });
        };
        return Ok(Value::Str(crate::db::cli_run(tool, argv)));
    }
    if name == "cli_run_in" {
        let (Some(Value::Str(cwd)), Some(Value::Str(tool)), Some(Value::Str(argv))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "cli_run_in expects (Str cwd, Str tool, Str argv_lines)".into(),
            });
        };
        return Ok(Value::Str(crate::db::cli_run_in(cwd, tool, argv)));
    }
    if name == "cli_run_env" {
        let (
            Some(Value::Str(cwd)),
            Some(Value::Str(tool)),
            Some(Value::Str(argv)),
            Some(Value::Str(envb)),
        ) = (
            values.first(),
            values.get(1),
            values.get(2),
            values.get(3),
        )
        else {
            return Err(Error::Runtime {
                message: "cli_run_env expects (Str cwd, Str tool, Str argv, Str env)".into(),
            });
        };
        return Ok(Value::Str(crate::db::cli_run_env(cwd, tool, argv, envb)));
    }
    if name == "db_cache_file" {
        let Some(Value::Str(name)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_cache_file expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::cache_file(name)));
    }
    if name == "fs_list_dir" {
        let Some(Value::Str(path)) = values.first() else {
            return Err(Error::Runtime {
                message: "fs_list_dir expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::fs_list_dir(path)));
    }
    if name == "ide_search_rg" {
        let (Some(Value::Str(root)), Some(Value::Str(query)), Some(Value::Int(max))) =
            (values.first(), values.get(1), values.get(2))
        else {
            return Err(Error::Runtime {
                message: "ide_search_rg expects (Str root, Str query, Int max)".into(),
            });
        };
        return Ok(Value::Str(crate::db::ide_search_rg(root, query, *max)));
    }
    if name == "which_tool" {
        let Some(Value::Str(tool)) = values.first() else {
            return Err(Error::Runtime {
                message: "which_tool expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::resolve_cli(tool)));
    }
    if name == "db_explorer_pack_sql" {
        let (Some(Value::Str(kind)), Some(Value::Str(schema))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "db_explorer_pack_sql expects (Str kind, Str schema)".into(),
            });
        };
        return Ok(Value::Str(crate::db::explorer_pack_sql(kind, schema)));
    }
    if name == "sql_status" { return Ok(Value::Str(crate::studio::status())); }
    if name == "sql_where" { return Ok(Value::Str(crate::studio::where_sql())); }
    if name == "sql_order" { return Ok(Value::Str(crate::studio::order_sql())); }
    if name == "sql_set_where" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_set_where expects Str".into() }); }; crate::studio::set_where(s); return Ok(Value::Unit); }
    if name == "sql_set_order" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_set_order expects Str".into() }); }; crate::studio::set_order(s); return Ok(Value::Unit); }
    if name == "sql_where_push" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_where_push expects Str".into() }); }; crate::studio::append_where(s); return Ok(Value::Unit); }
    if name == "sql_order_push" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_order_push expects Str".into() }); }; crate::studio::append_order(s); return Ok(Value::Unit); }
    if name == "sql_where_backspace" { crate::studio::where_backspace(); return Ok(Value::Unit); }
    if name == "sql_order_backspace" { crate::studio::order_backspace(); return Ok(Value::Unit); }
    if name == "sql_apply_filters" { return Ok(Value::Int(crate::studio::apply_table_filters()?)); }
    if name == "sql_filter_bar" { return Ok(Value::Str(crate::studio::filter_bar())); }
    if name == "sql_console" { return Ok(Value::Str(crate::studio::console())); }
    if name == "sql_set_console" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_set_console expects Str".into() }); }; crate::studio::set_console(s); return Ok(Value::Unit); }
    if name == "sql_console_push" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_console_push expects Str".into() }); }; crate::studio::console_push(s); return Ok(Value::Unit); }
    if name == "sql_console_backspace" { crate::studio::console_backspace(); return Ok(Value::Unit); }
    if name == "sql_run" { return Ok(Value::Int(crate::studio::run_console()?)); }
    if name == "sql_explain" { return Ok(Value::Int(crate::studio::explain()?)); }
    if name == "sql_txn_begin" { return Ok(Value::Int(crate::studio::txn_begin())); }
    if name == "sql_txn_commit" { return Ok(Value::Int(crate::studio::txn_commit()?)); }
    if name == "sql_txn_rollback" { return Ok(Value::Int(crate::studio::txn_rollback())); }
    if name == "sql_in_txn" { return Ok(Value::Int(crate::studio::in_txn())); }
    if name == "sql_export_csv" { return Ok(Value::Str(crate::studio::export_csv()?)); }
    if name == "sql_export_sql" { return Ok(Value::Str(crate::studio::export_sql()?)); }
    if name == "sql_toggle_pin" { return Ok(Value::Int(crate::studio::toggle_pin_columns())); }
    if name == "sql_pin_columns" { return Ok(Value::Int(crate::studio::pin_columns())); }
    if name == "sql_yank" { return Ok(Value::Str(crate::studio::yank_cell())); }
    if name == "sql_yank_row" { return Ok(Value::Str(crate::studio::yank_row())); }
    if name == "sql_inspect_cell" { return Ok(Value::Str(crate::studio::inspect_cell())); }
    if name == "sql_result_move" {
        let (Some(Value::Int(drow)), Some(Value::Int(dcol))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "sql_result_move expects (Int, Int)".into(),
            });
        };
        return Ok(Value::Int(crate::studio::result_move(*drow, *dcol)));
    }
    if name == "sql_bookmark" { return Ok(Value::Int(crate::studio::bookmark_console())); }
    if name == "sql_cycle_limit" { return Ok(Value::Int(crate::studio::cycle_limit())); }
    if name == "sql_limit" { return Ok(Value::Int(crate::studio::limit())); }
    if name == "sql_page" { return Ok(Value::Int(crate::studio::page())); }
    if name == "sql_page_next" { return Ok(Value::Int(crate::studio::page_next())); }
    if name == "sql_page_prev" { return Ok(Value::Int(crate::studio::page_prev())); }
    if name == "sql_admin_action" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_admin_action expects Str".into() }); }; return Ok(Value::Str(crate::studio::admin_action(s)?)); }
    if name == "db_schema_diff" {
        let Some(Value::Str(spec)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_schema_diff expects Str".into(),
            });
        };
        return Ok(Value::Str(match crate::compare::run_schema_diff(spec) {
            Ok(s) => s,
            Err(e) => format!("err:{e}"),
        }));
    }
    if name == "db_data_compare" {
        let Some(Value::Str(spec)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_data_compare expects Str".into(),
            });
        };
        return Ok(Value::Str(match crate::compare::run_data_compare(spec) {
            Ok(s) => s,
            Err(e) => format!("err:{e}"),
        }));
    }
    if name == "db_schema_diff_ddl" {
        return Ok(Value::Str(crate::compare::schema_diff_ddl_from_grid()));
    }
    if name == "db_sql" {
        let Some(Value::Str(sql)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_sql expects Str".into(),
            });
        };
        return Ok(Value::Str(crate::db::sql_text(sql)));
    }
    if name == "db_sql_db" {
        let (Some(Value::Str(db)), Some(Value::Str(sql))) = (values.first(), values.get(1)) else {
            return Err(Error::Runtime {
                message: "db_sql_db expects (Str database, Str sql)".into(),
            });
        };
        return Ok(Value::Str(crate::db::sql_text_db(db, sql)));
    }
    if name == "db_compare_pack_sql" {
        let (
            Some(Value::Str(kind)),
            Some(Value::Str(schema)),
            Some(Value::Str(table)),
            Some(Value::Str(extra)),
        ) = (
            values.first(),
            values.get(1),
            values.get(2),
            values.get(3),
        )
        else {
            return Err(Error::Runtime {
                message: "db_compare_pack_sql expects (kind, schema, table, extra)".into(),
            });
        };
        return Ok(Value::Str(crate::db::compare_pack_sql(
            kind, schema, table, extra,
        )));
    }
    if name == "db_store_diff_tsv" {
        let (Some(Value::Str(meta)), Some(Value::Str(tsv))) = (values.first(), values.get(1))
        else {
            return Err(Error::Runtime {
                message: "db_store_diff_tsv expects (Str meta, Str tsv)".into(),
            });
        };
        return Ok(Value::Int(crate::db::store_diff_tsv(meta, tsv)));
    }
    if name == "db_result_rows" {
        return Ok(Value::Int(crate::db::result_row_count()));
    }
    if name == "db_result_row_tsv" {
        let Some(Value::Int(i)) = values.first() else {
            return Err(Error::Runtime {
                message: "db_result_row_tsv expects Int".into(),
            });
        };
        return Ok(Value::Str(crate::db::result_row(*i).join("\t")));
    }
    if name == "sql_toggle_density" { return Ok(Value::Int(crate::studio::toggle_density())); }
    if name == "sql_cell_edit_begin" { return Ok(Value::Str(crate::studio::cell_edit_begin())); }
    if name == "sql_cell_edit_draft" { return Ok(Value::Str(crate::studio::cell_edit_draft())); }
    if name == "sql_cell_edit_push" { let Some(Value::Str(s)) = values.first() else { return Err(Error::Runtime { message: "sql_cell_edit_push expects Str".into() }); }; crate::studio::cell_edit_push(s); return Ok(Value::Unit); }
    if name == "sql_cell_edit_backspace" { crate::studio::cell_edit_backspace(); return Ok(Value::Unit); }
    if name == "sql_cell_edit_confirm" { return Ok(Value::Int(crate::studio::cell_edit_confirm())); }
    if name == "sql_pending_count" { return Ok(Value::Int(crate::studio::pending_count())); }
    if name == "sql_pending_preview" { return Ok(Value::Str(crate::studio::pending_preview())); }
    if name == "sql_apply_row_updates" { return Ok(Value::Int(crate::studio::apply_row_updates()?)); }
    if name == "sql_insert_result_row" { return Ok(Value::Int(crate::studio::insert_result_row())); }
    if name == "sql_delete_result_row" { return Ok(Value::Int(crate::studio::delete_result_row())); }
    if name == "sql_undo_cell_edit" { return Ok(Value::Int(crate::studio::undo_last_cell_edit())); }
    if name == "sql_result_col_cells" {
        return Ok(Value::Str(crate::studio::result_col_cells()));
    }
    if name == "sql_result_col_name" {
        return Ok(Value::Str(crate::studio::result_col_name()));
    }
    if name == "sql_set_status" {
        let Some(Value::Str(s)) = values.first() else {
            return Err(Error::Runtime {
                message: "sql_set_status expects Str".into(),
            });
        };
        crate::studio::set_status_msg(s);
        return Ok(Value::Unit);
    }

    Err(Error::Runtime {
        message: format!("zap-host: unhandled `{name}`"),
    })
}
