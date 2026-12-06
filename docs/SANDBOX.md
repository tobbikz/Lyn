# Sandbox by default (F-AG-11)

Runtime capability gate on top of declare-to-pay effects. Sandbox is **on** at process start; `main`’s declared effects become grants.

## Grants

| Source | Effect |
|--------|--------|
| `main` effects (`/fs`, `/net`, …) | auto-granted at run start |
| `sandbox_grant(cap)` | add grant |
| `sandbox_revoke(cap)` | remove grant |
| `sandbox_enter()` | push grants, clear (nested untrusted) |
| `sandbox_leave()` | restore previous grants |

Caps: `fs`, `net`, `io`, `async`, `tui`, `quantum`, `rea`, `stats`, `ml`.

## Builtins

| Builtin | Sketch |
|---------|--------|
| `sandbox_active()` | → `B` |
| `sandbox_has(cap)` | → `B` |
| `sandbox_grant` / `sandbox_revoke` | mutate grants |
| `sandbox_enter` / `sandbox_leave` | nested strip/restore |
| `sandbox_depth()` | nest count |

Denied host ops (`read_file` / `write_file` / `http_get`) → **E507**.

Corpus: `corpus/sandbox.lyn`. Process time+mem: `run_capped` / `run_capped_limited` (F-TL-14/22). Wasm pages: [WASM_SANDBOX.md](WASM_SANDBOX.md).
