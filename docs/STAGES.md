# Etapas Lyn (pipeline)

Basado en [Crafting Interpreters — A Map of the Territory](https://craftinginterpreters.com/a-map-of-the-territory.html) + modelo front/mid/back-end.

| # | Etapa | Estado | Crate / módulo | Tests |
|---|--------|--------|----------------|-------|
| 0 | Spec AI-first + ejemplos | hecho | `docs/`, `examples/` | smoke parse |
| 1 | Lex (scanning) | hecho | `lyn::lex` | vía parse |
| 2 | Parse → AST / IR JSON | hecho | `lyn::parse`, `ast` | `tests/parse_hello.rs` |
| 3 | Resolve + typecheck | hecho | `lyn::check` | `tests/check_*.rs` |
| 3b | Control flow (`if`/`while`, ops, assign) | hecho | parse/check/eval | `tests/control_flow.rs` |
| 4 | Eval tree-walk (prototipo) | hecho | `lyn::eval` | `tests/eval_*.rs` |
| 5 | Lower a bytecode + VM | hecho | `lyn::compile`, `lyn::vm` | `tests/control_flow.rs` |
| 6 | Codegen nativo (Cranelift JIT → machine code) | hecho | `lyn::native` | `tests/native_jit.rs` |
| 6b | AOT object + link (`cc` + `lyn_rt.c`) | hecho | `lyn::aot` | `tests/aot_hot.rs` |
| 6c | Hot-patch bytecode (mutar fns en vivo) | hecho | `lyn::hot` | `tests/aot_hot.rs` |
| 6d | Native hot-reload (recompilar módulo) | hecho | `run_native_with_reload` | `tests/effects_stdlib.rs` |
| 7 | Stdlib + efectos (`! io`, print/assert) | hecho | `stdlib`, `check` | `tests/effects_stdlib.rs` |
| 8 | Backend web (HTML host + JS) | hecho | `lyn::web` | `tests/web_emit.rs` |
| 8b | UI Lyn (`heading`/`text`/`page_title`) | hecho | `stdlib` + web runtime | `tests/web_emit.rs` |
| 9 | Cuántica (efecto + sim CPU ≤3q) | hecho | `lyn::quantum`, effect `quantum` | `tests/quantum_sim.rs` |
| 10 | Tooling AI (format, LSP, corpus) | hecho | `lyn::format`, `lyn::lsp`, `corpus/` | `tests/format_lsp.rs` |
| 11 | Datos + módulos (`record`, `List[T]`, `import`) | hecho | `ast`/`load`, tree-walk + web | `tests/data_modules.rs` |
| 12 | Bucle agente (IR↔fmt, diagnose, errores E###) | hecho | `lyn::agent`, CLI `--agent/--diagnose/--from-ir/--ir-envelope` | `tests/agent_ui_fs.rs`, `tests/agent_contract.rs` — ver [KERNEL.md](KERNEL.md) |
| 13 | UI interactiva (`button`/`on_click`) | hecho | stdlib + `web_runtime.js` | `tests/agent_ui_fs.rs` |
| 14 | Efectos `fs` / `net` | hecho | `read_file`/`write_file`/`http_get` | `tests/agent_ui_fs.rs` |
| 15 | Parity run ≡ vm ≡ native (datos/q/fs/ui) | hecho | `vm` ops + `host` heap ABI | `tests/data_modules.rs`, `quantum_sim.rs` |
| 16 | AOT heap parity (`liblyn.a` host) | hecho | `aot` boxed + `runtime/lyn_rt.c` thin | `tests/aot_hot.rs`, `next_level.rs` |
| 17 | Strings + `match` | hecho | `str_*`, `Stmt::Match` | `tests/next_level.rs` |
| 18 | Paquetes / `std.*` | hecho | `lyn.toml`, `std/`, `load` | `tests/next_level.rs` |
| 19 | HTTPS + `async` (`sleep_ms`) | hecho | `ureq` TLS, effect `async` | `tests/next_level.rs` |
| 20 | Tasks `spawn`/`await` + `Task[T]` | hecho | eval/vm (+native eager) | `tests/next_level.rs` |
| 21 | Generics `fn`/`record` + infer | hecho | `check` subst/unify | `tests/next_level.rs` |
| 22 | Paquetes `[deps]` version/path | hecho | `load` + `lyn.toml` | `tests/next_level.rs` |
| 23 | Async concurrente + Task host ABI | hecho | `task`, `lyn_task_*` | `tests/next_level.rs` |
| 24 | Lockfile + `lync --vendor` | hecho | `pkg`, `lyn.lock` | `tests/next_level.rs` |
| 25 | Option/Result + match ctor/record | hecho | eval patterns | `tests/next_level.rs` |
| 26 | LSP completion/definition/hover + E### | hecho | `lsp`, `error` | `tests/format_lsp.rs` |
| 27 | Host arena API (`heap_len`/reset) | hecho | `host` | `tests/next_level.rs` |
| 28 | Match ctor/record/bind en VM/native/AOT | hecho | `RecordName`, `branch_pattern` | `tests/next_level.rs` |
| 29 | Registry remoto/file + fetch vendor | hecho | `pkg` + `[registry]` / `LYN_REGISTRY` | `tests/next_level.rs` |
| 30 | `str_format` | hecho | stdlib/eval/vm | — |
| 31 | GC host mark-sweep + freelist | hecho | `host::gc_collect`, `lyn_gc` | `tests/gc_debug_opts.rs` |
| 32 | Debugger + sourcemaps (`line_table`) | hecho | `debug`, CLI `--debug`/`--disasm` | `tests/gc_debug_opts.rs` |
| 33 | Opts VM peephole (dead ops, int fold) | hecho | `optimize_chunk` | `tests/gc_debug_opts.rs` |
| 34 | Registry index rico (`index.json` + `files.json` object) | hecho | `pkg`, CLI `--registry` | `tests/maturity.rs` |
| 35 | Opts VM agresivas (cmp/div fold, jump thread) | hecho | `optimize_chunk` | `tests/maturity.rs` |
| 36 | GC auto + raíces JIT (shadow stack / frames) | hecho | `host` roots + `native` frames | `tests/maturity.rs` |
| — | **Language v1** | — | — | — |
| 37 | `for`/`in` + `range` | hecho | parse/check/eval/vm (+native bridge) | `tests/language_v1.rs` |
| 38 | Closures first-class | hecho | `Expr::Closure`, `Fn` types | `tests/language_v1.rs` |
| 39 | Operador `?` (Result) | hecho | `Expr::Try` + early return | `tests/language_v1.rs` |
| 40 | `Map[K,V]` + map_* builtins | hecho | `Type::Map`, `Value::Map` | `tests/stdlib_wave2.rs` |
| 41 | Math + list helpers (`list_map`/`filter`) | hecho | abs/min/max/clamp, list_* | `tests/stdlib_wave2.rs` |
| 42 | `json_parse` / `json_stringify` | hecho | serde_json ↔ Value | `tests/stdlib_wave2.rs` |
| 43 | `join` / `join_all` / `timeout_ms` | hecho | `task` await + poll | `tests/concurrency_wave3.rs` |
| 44 | `Chan[T]` send/recv/try | hecho | `channel` MPSC registry | `tests/concurrency_wave3.rs` |
| 45 | `select_ms` / `select2_ms` | hecho | timed / multi-chan poll | `tests/concurrency_wave3.rs` |
| 46 | `enum` de usuario + match | hecho | `Item::Enum`, variant Records | `tests/types_wave4.rs` |
| 47 | Métodos + `Self` | hecho | `Type.method` / `obj.method()` | `tests/types_wave4.rs` |
| 48 | `pub` / visibilidad import | hecho | solo `pub` cruza módulos | `tests/types_wave4.rs` |
| 49 | TUI framebuffer (`! tui`) | hecho | `screen`, tui_* builtins | `tests/tui_games.rs` |
| 50 | Games surface (RNG / now_ms + TUI) | hecho | random_*, now_ms | `tests/tui_games.rs` |
| 51 | Zap-lite TUI app + match-assign fix | hecho | `examples/zap_studio.lyn`, eval match env | `tests/tui_games.rs` |
| 52 | Zap full crate mirror + REA bridge | hecho | `apps/zap/`, `! rea` | `tests/zap_app.rs`, `tests/rea_bridge.rs` |
| 53 | Dogfood holes #2–3,#5,#10–13 | hecho | Float, `[]:`, soft spawn, offline fixture, WEB_SUBSET, live TUI | `tests/holes_closed.rs` |
| 54 | Lyn-native TUI kit | hecho | `tui/` themes+scene+widgets; kit builtins; Zap dogfood | `docs/TUI.md`, `tests/zap_app.rs` |
| 55 | TUI Buffer + Zap maturity | hecho | Lyn `Buffer` paint; drop ratatui; cell modal; conn write-back; zap_app gates; Rust Zap deprecated | `tui/buffer.rs`, `DELETE_RUST_CHECKLIST.md` |
| 56 | Stroustrup kernel gates | hecho | DESIGN_STROUSTRUP; corpus waves; agent_contract eval≡vm; IR format fix called-closure | `docs/DESIGN_STROUSTRUP.md`, `tests/agent_contract.rs` |
| 57 | AI-first 100% bar | hecho | AI_FIRST_100; full v1 corpus; native parity core; generics/record IR format; HOST_KITS | `docs/AI_FIRST_100.md`, `tests/agent_contract.rs` |
| 58 | Industrial 100% | hecho | lyn-eval harness; ERRORS; ADRs; fs/async corpus; crafts→gates; Zap unlocked | `docs/INDUSTRIAL_100.md`, `scripts/lyn-eval.sh` |

## Por qué intérprete antes que asm

Los pros (Crafting Interpreters, createlang.rs) validan semántica con un **tree-walk o VM** antes de pelear con codegen nativo. La velocidad máxima llega en la etapa 6; la corrección llega antes.

## Definición de “done” por etapa

- Código en módulo dedicado
- Tests que fallen si se rompe el contrato
- CLI o API pública para ejercitarla
- Fila de esta tabla actualizada
