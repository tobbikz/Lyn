# Lyn TUI kit

Terminal UI library crate **`lyn-tui`** (`~/Projects/lyn-tui`). Apps (e.g. Zap) call `tui_*` builtins; Lyn re-exports the crate and may install a `ResultsProvider` for `result.*` dict grids. **SQL/Studio product stays in Zap `.lyn`.**

`crossterm` is the TTY I/O adapter (alternate screen, keys, put cells). **ratatui is not a product API**. Prefer `Buffer` cells end-to-end.

## Layers

| Layer | Where | Role |
|-------|--------|------|
| Kit buffer | `lyn-tui` `buffer.rs` | cells `{ch,fg,bg,attrs}`, blit, dump text |
| Kit scene | `lyn-tui` `scene.rs` | Home / Studio layout, modal state |
| Kit paint | `lyn-tui` `widgets.rs` | grid, box, masthead, footer, modal |
| Themes | `lyn-tui` `theme.rs` | palettes + semantic roles |
| Escape hatch | Lyn `screen` + `tui_put` | char cells for games |
| TTY adapter | Lyn `screen.rs` | open/close alt-screen, present buffer, keys (poll sleeps — no busy-spin) |
| Apps | Zap repo `app/` | compose `tui_*` + Lyn OS / product `.lyn` |

## Hosts

- **Live TTY** (default when stdout is a terminal): kit paints into Lyn `Buffer`, adapter flushes cells.
- **Dump** (`LYN_TUI=dump` / pipes): kit emits a text chrome snapshot for CI.

## Builtins (`! tui`)

| Builtin | Args | Notes |
|---------|------|--------|
| `tui_open` / `tui_close` | cols, rows | session |
| `tui_clear` / `tui_present` | — | clear scene+cells / draw |
| `tui_theme` | Str | `black` `dark` `nord` `mocha` `tokyo` `dracula` `white` |
| `tui_layout` | Str | `home` (tabs+body) or `studio` (Explorer\|Structure\|Console\|Results) |
| `tui_masthead` | Str | quiet brand line |
| `tui_status` / `tui_title` | Str | status strip under masthead |
| `tui_tabs` | Str, Int | CSV labels + active index (home) |
| `tui_pane` | Str, Int | studio column title + focus pane index |
| `tui_focus` | Int | accent pane 0..3 |
| `tui_section` | Str | accent section header |
| `tui_list_row` | Int, Str | selection rail when Int≠0 |
| `tui_line` | Str | body / pane text |
| `tui_aside` | Str | secondary lines (home) |
| `tui_footer_brand` | Str | inverted brand chip in footer (e.g. `Zap`) |
| `tui_footer` | Str | key chips (`Enter open · A add`) |
| `tui_modal` | Str, Str | title + body overlay |
| `tui_modal_clear` / `tui_modal_open` | — | dismiss / query |
| `tui_modal_results` | Str | modal with last SQL grid |
| `tui_results_grid` | — | push last SQL grid into write pane |
| `tui_put` | Int, Int, Str | raw cells (game escape hatch) |
| `tui_poll_key` / `tui_push_key` | — | input + scripted inject |
| `tui_live` | — | `1` if alternate-screen host |

## Design rules (kit)

- One focus owner at the app level.
- Surfaces L0 (canvas) → L3 (modal).
- Selection = left rail or inverted wash per theme roles — kit-owned, not third-party widgets.
- Footer = contextual key chips.
- Shrink-wrap modals to content; grids use Lyn column widths (header wash + zebra rows).

## Host naming (freeze)

Neutral host APIs only: `tui_*`, `sql_*`, `db_*`, `sql_tree_*` / `db_tree_*` (tree rename when cheap). **Do not** add `zap_*` or `db_studio_*` builtins. Zap only orchestrates in `.lyn`.

## Dogfood

Zap (`~/Projects/zap/app`) is a **consumer** of this kit (plus SQL/tree host builtins)—not a port of Zap’s Rust `ide-ui`.
