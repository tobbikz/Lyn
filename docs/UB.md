# Lyn undefined / defined behavior (v0)

Goal: shrink “nasal demons” — prefer **defined runtime errors** (E5xx) or **static reject** (E3xx) over silent wrong answers.

## Defined (must soft-fail or diagnose)

| Situation | Behavior |
|-----------|----------|
| Division by zero (eval/vm/**native/AOT**) | Runtime error `"division by zero"` (`lyn_int_div`) |
| `i64::MIN / -1` (eval/vm/**native/AOT**) | Runtime error `"integer overflow in division"` (not panic/abort) |
| List index OOB (`xs[i]`, `get`, `lyn_list_get`) | Runtime error containing `out of bounds` |
| Null C string to host box/print | **Defined:** treat as `""` / no-op print |
| Foreign / non-interned C string ptr | **Defined refuse:** error + `""` (no deref of caller-owned / non-NUL memory) — [ABI.md](ABI.md) |
| Concurrent shared heap / data races | **Unsupported (v0):** TLS heap per worker — do not share handles across OS threads; sync only via `await` values / channels (owned Values). See [MEMORY_MODEL.md](MEMORY_MODEL.md) |
| Multi-thread heaps / Send of handles | **E502:** `get_value` on a handle still owned by another OS worker → runtime `E502: heap handle … another OS thread`; TLS isolation + owner map |
| Missing effect | E301 |
| Undefined fn / name | E302 / E303 |
| Bad / dangling heap handle in host API | Runtime error `bad/dangling heap handle` |
| `await` non-Task | E304 |
| Native after first host soft-fail / failed assert | **Fail-stop:** further `lyn_*` ABI entry points no-op (`host_aborted`); error still reported at end of `run_main` — parity with eval/vm (no trailing prints/effects) |
| Nested `spawn` inside spawned worker | eval / **vm** / native all OK (VM worker `SpawnFn` clones program + `spawn_work`) |

## Currently inconsistent / gaps (agent pressure list)

| Situation | Today | Target |
|-----------|-------|--------|
| eval≡vm Zap Admin frames with live DB | session/frames locked; pixel dump can drift | keep stabilize / frame-count; avoid false fails |

## Forbidden (host bugs, not Lyn programs)

- GC freeing a rooted handle  
- IR pretty-print that fails check (compatibility)  
- Inventing builtins without corpus/tests  

## Agent feedback loop

See [AGENT_STANDARDS_LOOP.md](AGENT_STANDARDS_LOOP.md): every session can add one gap row → one test → one fix.
