# ADR 0004 — Kit layering: Lyn core vs Zap Studio kit

## Status

Accepted (supersedes Cargo `feature = "studio"`)

## Context

Lyn’s runtime had grown a large `sql_*` / `db_tree_*` / `db_*` Studio surface that looks like “the SQL of Lyn,” but is shaped for Zap Database Studio. That contradicts Stroustrup discipline: **libraries ≠ core**, and **what you don’t use, you don’t pay for** — and it confuses agents into treating Zap UX as universal Lyn.

## Decision

1. **Lyn core + generic kits** live in the language distribution:
   - language surface (dense/verbose), IR, effects, eval/vm/native
   - generic kits: `io`/`fs`/`net`/`async`/`quantum`/`rea`/`stats`/`ml`
   - **TUI kit** (`tui_*`, alias `t_*`) — for **any** Lyn TUI app, not Zap-only
2. **Zap Studio DB kit** (`db_*`, `db_tree_*`, `sql_*`, aliases `dt_*` / `s_*`) lives in **`crates/zap-host`**, registered at process start via `host_kits::register_kit` / `Op::HostCall`. **Not** a Lyn Cargo feature.
3. **Product binary `zap`** (`crates/zap`) calls `zap_host::register()` then runs Lyn. Language CLI `lyn`/`lync` stays thin.
4. **Package model:** libraries are downloadable/linkable kits (C++/Python-shaped), not language-embedded features.
5. Agents/docs: “what Lyn is” = [`core_builtins`](../../crates/lyn/src/stdlib.rs) + TUI kit — not `sql_*`.

## Consequences

- `cargo test -p lyn` builds a **thin** Lyn (no Studio modules).
- Zap dogfood uses `cargo run -p zap` (or tests that call `zap_host::register()`).
- Further kits follow the same HostCall registry.
