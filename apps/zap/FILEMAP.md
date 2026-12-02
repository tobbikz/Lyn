# Zap → Lyn file map (honest)

- **Canonical Studio:** this app + Lyn host. Rust Zap is [deprecated](RUST_ARCHIVE.md).
- **Runnable live path:** `main.lyn` → `app.lyn` + `keymap`/`theme`/`engines`/`ide_core` + host `db`/`tree`/`studio`/`tui`
- **Host APIs (freeze):** only `sql_*` / `db_*` / `db_tree_*` (→ `sql_tree_*` when cheap) / `tui_*`. Zap orchestrates. **Never** add `zap_*` or `db_studio_*` host builtins.
- **Delete Rust Zap:** [DELETE_RUST_CHECKLIST.md](DELETE_RUST_CHECKLIST.md) — daily-loop only; IDE mirrors stay stub.
- **Do not treat nested `ide_*` mirrors as done** unless status is `live`.

Status key: **live** = used by main and behaves · **partial** = some real behavior · **stub** = demo strings · **missing** = not ported

| Zap | Lyn | Status |
|-----|-----|--------|
| `ide-app/app.rs` | `app.lyn` | **partial** — Studio loop + Admin/WHERE/ORDER/txn/explain/export/cell modal + **inline cell edit → Apply (`u`)** |
| `ide-app/main.rs` | `main.lyn` | live (thin) |
| `ide-app/host.rs` | `ide_app/host.lyn` | stub |
| `ide-db/lib.rs` (tree/admin/query) | `crates/lyn/src/{db,tree,studio,admin_sql}.rs` | **partial** — PG full; mysql/sqlite catalog + deeper Admin (health/roles/indexes) |
| `ide-db/engines.rs` | `engines.lyn` | **partial** — live source labels; host exec **postgres/mysql/sqlite** |
| `ide-db/*` other modules | `ide_db/*.lyn` | stub |
| `ide-ui/keymap.rs` | `keymap.lyn` | partial — mapped; actions handled in `app.lyn` |
| `ide-ui/lib.rs` render | `crates/lyn/src/tui/*` | **live** — Lyn `Buffer` kit (grid/modal/pane); crossterm TTY adapter; no ratatui |
| `ide-ui/theme.rs` | `theme.lyn` | partial |
| `ide-ui/palette.rs` | palette in `app.lyn` | partial — dispatch 1–6 |
| `ide-ui/db_connect_form.rs` | `sql_admin_action("edit-connection")` + F5 `apply_conn_kv` | **live** (primary source write-back) |
| `ide-ui/create_*` | OpenCreateMenu → SQL template | partial |
| `ide-core` | `ide_core.lyn` | live |
| `ide-buffer` | console edit_mode insert | partial |
| `ide-config` | `~/.config/zap/datasources.toml` | live (read+write primary) |
| `ide-{fs,git,lsp,nvim,dap,term,plugins,agents,search,sessions,syntax}` | `ide_*.lyn` | stub / out of Database-studio dogfood |

## Live studio capabilities

- Explorer: Source → Admin → DBs → Schema → Tables/Views → open table
- AdminQuery Enter → Lyn kit modal (`tui_modal_results`) shrink-wrapped
- Results: Lyn grid · WHERE/ORDER · paging · density · CSV export · yank cell/row · **cell inspect** · **`e`/`I`/`D` edit·insert·delete · `U` undo · `u` apply**
- Conn form: edit-connection → F5 writes `datasources.toml`
- AdminAction: vacuum/dump/grant templates + `pg_dump`
- F5/`r` run · explain · txn buffer · soft SQL errors (no panic)
- CI: `LYN_TUI=dump` + `cargo test -p lyn --test zap_app` (eval≡vm smoke)
