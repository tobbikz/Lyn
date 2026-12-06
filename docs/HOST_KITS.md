# Host kits (libraries, not the language)

Stroustrup: grow the **library**, not the grammar. Declare the effect or you don't pay for the kit.

**Contracts:** ADR [0004](adr/0004-kit-layering.md) (layering) · ADR [0005](adr/0005-host-kit-contract.md) (register / lifecycle) · ADR [0006](adr/0006-stats-ml-kits.md) (stats/ML).

| Layer | What | Who uses it |
|-------|------|-------------|
| **Lyn core** | language + IR + effects | every Lyn program |
| **Lyn generic kits** | `io` / `fs` / `net` / `async` / `quantum` / `rea` / **`stats`** / **`ml`** + **TUI** | any Lyn app |
| **Zap Studio kit** | `db_*` / `db_tree_*` / `sql_*` | **Zap only** — `crates/zap-host`, registered by `zap` |

```mermaid
flowchart TB
  App[Any Lyn app] --> Core[Lyn core]
  App --> Tui[TUI kit]
  Zap[Zap binary] --> Core
  Zap --> Tui
  Zap --> Bridge[zap-host Studio kit]
```

## Package / HostCall contract (ADR 0005)

A kit **must**:

1. Provide `Vec<Builtin>` (name, params, ret, effects) for check.
2. Provide `HashMap<String, HostHandler>` with a handler for **every** builtin name.
3. Call `host_kits::register_kit(builtins, handlers)?` before running Lyn that uses those names.
4. Soft-reset product TLS via its own `reset()` between dogfood backends; call `reset_kits()` only when intentionally unloading the kit.

If a name is compiled as `HostCall` but not registered → runtime:  
`host kit function \`name\` not registered (use the Zap binary / kit)`.

Unknown name at check → ordinary E302 (not in `builtins()`).

## Package model (like C++ / Python)

Lyn does **not** bake product libraries into the language. Want SQL Studio? Use the **Zap** host (or a future downloadable kit via `lyn.toml` / registry).

- Language CLI: `lyn` / `lync` — core + generic kits only
- Product CLI: `zap` — `zap_host::register()` then Lyn
- Runtime hook: `Op::HostCall` + [`host_kits`](../crates/lyn/src/host_kits.rs)

## Short aliases (not grammar)

| Alias | Expands to | When |
|-------|------------|------|
| `t_*` | `tui_*` | Always (Lyn TUI in core kits) |
| `dt_*` | `db_tree_*` | **Only if** a kit registered `db_tree_*` |
| `s_*` | `sql_*` | **Only if** a kit registered `sql_*` |

`canonicalize` only rewrites when the long name exists in `builtins()` after registration. Thin `lyn` → `s_run` stays a plain ident / E302.

## Lyn generic kits

| Kit | Effect | Builtins | Smoke |
|-----|--------|----------|-------|
| TUI | `/tui` | `tui_*` / `t_*` | `agent_contract` tui smoke |
| FS | `/fs` | `read_file`, `write_file` | `corpus/fs_smoke.lyn` |
| Async | `/async` | `sleep_ms`, `spawn`, `~`/`await`, chan_* | `corpus/async_smoke.lyn` |
| Net | `/net` | `http_get` | **live** F-PL-12 · [NET_KIT.md](NET_KIT.md) · `scripts/net_kit_smoke.sh` |
| Quantum | `/quantum` | `qalloc`, `h`, `x`, `measure` | `corpus/quantum.lyn` |
| REA | `/rea` | `rea_available`, `rea_analyze` | `examples/rea_probe.lyn` |
| Stats | `/stats` | `stats_available` (v0 stub → `false`) | `corpus/stats_ml_stub.lyn` — [STATS_ML.md](STATS_ML.md) |
| ML | `/ml` | `ml_available` (v0 stub → `false`) | same |
| time / rng | `/async` / `/io` | `now_ms`, `random_*` | `corpus/packs_time_rng.lyn` — [STDLIB_PACKS.md](STDLIB_PACKS.md) |

Rule: pure programs need no kits. Measure with `stdlib::core_builtins()`.

## Zap Studio kit (`crates/zap-host`)

| Surface | Names | Notes |
|---------|-------|-------|
| Datasources / exec | `db_*` | datasources.toml |
| Explorer tree | `db_tree_*` (`dt_*`) | only after `zap_host::register()` |
| SQL console / results | `sql_*` (`s_*`) | same |

## Parity (eval ≡ vm ≡ native) with kits

Kit + product TLS are process-local. Between backends in one test:

1. run eval  
2. `zap_host::reset()` + `tui::reset()` (product)  
3. `zap_host::register()` again  
4. run vm  

Do **not** expect `host::reset()` to unload kits (registration survives runs by design).

## Port wrap demo (F-TL-09)

See [PORT_WRAP.md](PORT_WRAP.md) — `register_oracle_kit` + native migration equivalence.
