# ADR 0004 — Kit layering: Lyn core vs Zap Studio kit

## Status

Accepted (supersedes Cargo `feature = "studio"`)

## Context

Lyn’s runtime had grown a large `sql_*` / `db_tree_*` / `db_*` Studio surface that looks like “the SQL of Lyn,” but is shaped for Zap Database Studio. That contradicts Stroustrup discipline: **libraries ≠ core**, and **what you don’t use, you don’t pay for** — and it confuses agents into treating Zap UX as universal Lyn.

## Decision

1. **Lyn language core** lives in `crates/lyn`:
   - language surface (dense/verbose), IR, effects, eval/vm/native
   - generic kits: `io`/`fs`/`net`/`async`/`quantum`/`rea`/`stats`/`ml`
   - **OS kit** (`cli_run_env` / `env_get` / `read_file_soft` / `ensure_dir`) via `process_cli::ensure_os_kit`
2. **TUI library** lives in **`~/Projects/lyn-tui`** (`lyn-tui` crate) — buffer/scene/themes/widgets. Lyn only re-exports builtins (`tui_*` / `t_*`) + optional `result.*` dict bridge. Not Zap product code.
3. **Zap Studio / SQL product** lives in the **Zap repo** (`app/**/*.lyn`; run with `lyn` / Zap’s own thin launcher). **No** Lyn `apps/` mirror and **no** `crates/zap` launcher in this repo. **No** `zap-host` product kit; no `sql_*` / `db_*` in Lyn core.
4. **Package model:** libraries are separate crates/repos (C++/Python-shaped), path- or git-linked — not language-embedded product features.
5. Agents/docs: “what Lyn is” = language + generic kits + `lyn-tui` — not Zap SQL/Studio.

## Consequences

- `cargo test -p lyn` builds language + TUI dep; no Studio modules in-tree.
- Zap dogfood: `lyn ~/Projects/zap/app/main.lyn` / `LYN_TUI=dump` (set `ZAP_ROOT` if needed).
- Further kits follow HostCall registry (`process_cli` pattern).
