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
| **E400** | Compile / lower | bytecode / native bridge |
| **E500** | Runtime | general |
| **E501** | Task runtime | async host / task errors |
| **E502** | Shared heap / Send | raw handle used on another OS thread — TLS only; pass owned Values via await/channels |

Goldens: `tests/agent_contract.rs` `diagnose_*`.

```bash
lync --diagnose path.lyn
./scripts/lyn-eval.sh   # I3 requires this catalog
```
