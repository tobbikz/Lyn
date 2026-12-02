# Dogfood log (Lyn-first)

**Product under test: Lyn.** Apps prove the kernel and host kits. Zap is one Studio driver — see [KERNEL.md](KERNEL.md).

## Apps (language / kits)

| App | Role |
|-----|------|
| `examples/hello.lyn` | smoke |
| `examples/dogfood_offline.lyn` | fs + JSON + enum (CI-safe) |
| `examples/dogfood_fetch.lyn` | net (online) |
| `examples/game_min.lyn` | TUI escape / games surface |
| `examples/tui_hello.lyn` | kit/framebuffer |
| `examples/web_ui.lyn` / `ui_click.lyn` | web subset |
| `examples/zap_studio.lyn` | Zap-lite TUI (optional) |
| `apps/zap/` | Database Studio driver on Lyn hosts |

## Agent loop (prefer over ad-hoc paste)

```bash
# Build the Lyn toolchain once (Rust). Then run .lyn without cargo:
cargo install --path crates/lync --root ~/.local --force   # installs `lyn` + `lync`
lyn examples/hello.lyn                    # default = run
lyn --check examples/hello.lyn
lyn --diagnose examples/hello.lyn
lyn --ir-envelope examples/hello.lyn
lyn --vm examples/hello.lyn
lyn --agent examples/hello.lyn
```

Gates: `cargo test -p lyn --test agent_contract`

## Run dogfood

```bash
lync --run examples/dogfood_offline.lyn
lync --run examples/dogfood_fetch.lyn   # needs net
lync --run examples/game_min.lyn
LYN_TUI=dump lyn apps/zap/main.lyn          # optional Studio driver
```

## Pain (language / host)

| # | Symptom | Surface | Severity |
|---|---------|---------|----------|
| 1 | Bare unit enum runtime until Name→variant wiring | enum | high (fixed) |
| 2 | rustc `dead_code` on native host ABI stubs | DX/CLI | low (fixed) |
| 3 | Dogfood needs live net; offline CI fragile | net tests | med (fixed: offline fixture) |
| 4 | `--web` silent raw `tui_*` JS | host subset | high (fixed: hard-error) |
| 5 | Web lacks net/async/tui/games | pilar 1 | closed — [WEB_SUBSET.md](WEB_SUBSET.md) |
| 6 | `match` arms cloned env → assigns stuck | eval | high (fixed) |
| 7 | `--native` discarded eval stdout | native CLI | med (fixed) |
| 8 | Imported sibling calls unresolved | load | high (fixed) |
| 9 | `--vm`/`--native` ignored `import` | CLI | high (fixed) |
| 10 | Empty list `[]` → E300 | parse/check | med (fixed: `([]: List[T])`) |
| 11 | `spawn` reserved blocked fn names | lex | low (fixed: soft keyword) |
| 12 | No `Float` | types | med (fixed) |
| 13 | TUI product widgets via third-party Table | tui kit | high (fixed: Lyn Buffer painters) |
| 14 | Agent path was “paste strings” only | agent | med (fixed: IR envelope + `agent_contract`) |

## Follow-up

- [x] Agent IR envelope + diagnose gates (`agent_contract`)
- [x] Kernel vs driver docs ([KERNEL.md](KERNEL.md))
- [ ] More corpus files per feature cluster
- [ ] AOT: Float + richer dogfood surface
- [ ] Physical remove of `~/Projects/zap` only after Studio checklist (driver concern, not Lyn identity)
