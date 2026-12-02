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
| **E503** | Contract `@pre` / `@post` | false or non-Bool — [CONTRACTS.md](CONTRACTS.md) |
| **E504** | Contract `@fuel` exhausted | raise fuel or shrink body |
| **E505** | Hard compute quota exhausted | `quota_set` / `quota_clear` — [QUOTA.md](QUOTA.md) |
| **E506** | Recursion limit exceeded | `recursion_limit` / `recursion_limit_clear` |
| **E507** | Sandbox denies capability | declare on `main` / `sandbox_grant` — [SANDBOX.md](SANDBOX.md) |
| **E508** | Constitution sealed | set keys before `constitution_seal` |
| **E509** | Entropy quota exhausted | `entropy_set` / `entropy_clear` |
| **E510** | Stagnation / loop detected | vary signal or raise limit |
| **E511** | Boundary schema mismatch | `boundary_admit` kind vs value |

Goldens: `tests/agent_contract.rs` `diagnose_*`.

```bash
lync --diagnose path.lyn
./scripts/lyn-eval.sh   # I3 requires this catalog
```
