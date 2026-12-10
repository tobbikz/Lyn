# Lyn diagnostic catalog (E###)

Agents must prefer `--diagnose` / `--agent`. Codes are stable; hints are actionable.

| Code | When | Hint policy |
|------|------|-------------|
| **E100** | Lex | span + message |
| **E200** | Parse | span + message; effect list hint when relevant |
| **E300** | Check (generic) | type / other static errors |
| **E301** | Missing effect (`needs effect`) | declare `/io,fs` (or verbose `! io, fs`) |
| **E302** | Undefined function | spelling / `i math` / builtin |
| **E303** | Undefined name / assign to undefined | bind `n:=` / param / field in scope |
| **E304** | Task / await misuse | `spawn` then `~` / `await` |
| **E305** | Type var / param | generics |
| **E400** | Compile / lower (incl. AOT gaps) | actionable hint: use `--run`/`--vm`/`--native` or drop construct — [CODEGEN.md](CODEGEN.md) · F-LANG-02 |
| **E500** | Runtime | general |
| **E501** | Task runtime | async host / task errors |
| **E502** | Shared heap / Send | raw handle used on another OS thread — TLS only; pass owned Values via await/channels |
| **E503** | Contract `@pre` / `@post` | false or non-Bool — [CONTRACTS.md](CONTRACTS.md) |
| **E504** | Contract `@fuel` exhausted | raise fuel or shrink body |
| **E505** | Hard compute quota exhausted | `quota_set` / `quota_clear` — [QUOTA.md](QUOTA.md) |
| **E506** | Recursion limit exceeded | `recursion_limit` / `recursion_limit_clear` |
| **E507** | Sandbox denies capability | declare on `main` / `sandbox_grant` — [SANDBOX.md](SANDBOX.md) |
| **E508** | Constitution sealed | set keys before `constitution_seal` |
| **E509** | Entropy quota exhausted | `entropy_set` / `entropy_clear` |
| **E510** | Stagnation / loop detected | vary signal or raise limit |
| **E511** | Boundary schema mismatch | `boundary_admit` kind vs value |
| **E520** | FFI sandbox bad timeout | `timeout_ms` must be > 0 |
| **E521** | FFI sandbox spawn/wait | child process failed to start |
| **E522** | FFI sandbox nonzero exit | foreign process failed |
| **E523** | FFI sandbox timeout | hang/kill foreign; Lyn runtime survives |
| **E524** | FFI/Wasm memory cap | `memory_bytes`/`max_pages` invalid or guest over cap |
| **E525** | Wasm sandbox reject | bad module / unsupported opcode / missing export |
| **E526** | Wasm sandbox fuel | guest exceeded step fuel |
| **E527** | Device unavailable | `device_select` non-CPU (GPU/TPU/NPU → F-ML-23) |
| **E528** | FTP frame reject | bad magic / version / truncated binary tool frame |
| **E529** | Vendor compute unavailable | no Vulkan ICD / device / map failure |
| **E530** | Grammar reject (constrained decode) | sample not in dense GBNF / markdown |
| **E540** | Harness reject (non-wire inbox) | markdown/prose or non-`lyn_intent`/`lyn_ir` JSON |
| **E541** | Polyglot call reject | bad `py_call` module/attr/args_json |
| **E542** | Zap wire unhandled kind | `wire.handle` got intent without route |
| **E543** | browser_eval failed | Firefox/geckodriver/selenium missing or driver error |
| **E544** | Foreign runtime missing | `runtime_probe`; install ruby/php/R/java/… |
| **E545** | Quantum sim qubit cap | ≤3 qubits today; raise cap / kit — [QUANTUM.md](QUANTUM.md) |
| **E546** | Quantum bad qubit / cnot args | valid id in allocated range; control≠target |
| **E547** | Quantum measure breakpoint | `quantum_break_measure(0)` to clear |

Goldens: `tests/agent_contract.rs` `diagnose_*`.

```bash
lync --diagnose path.lyn
./scripts/lyn-eval.sh   # I3 requires this catalog
```
