# Corpus AI

Programs for **machine authors**: IR envelope round-trips, diagnose regressions, eval≡vm≡native.

Policy: [AI_FIRST_100.md](../docs/AI_FIRST_100.md) · [DESIGN_STROUSTRUP.md](../docs/DESIGN_STROUSTRUP.md)

| File | Cluster |
|------|---------|
| `hello.lyn` | smoke + io |
| `control.lyn` | while / if |
| `data.lyn` | record + list |
| `effects.lyn` | pure vs `! io` |
| `for_range.lyn` | `for` / `range` |
| `closures.lyn` | closures + capture |
| `try_result.lyn` | `Result` + `?` |
| `enum_methods.lyn` | enum + methods/`Self` |
| `option_result.lyn` | Option/Result + record match |
| `generics_id.lyn` | generics fn/record |
| `stdlib_wave2.lyn` | Map / list / json |
| `match_int.lyn` | match ints |
| `quantum.lyn` | optional quantum |
| `fs_smoke.lyn` | `! fs` kit |
| `async_smoke.lyn` | `! async` kit |

```bash
cargo test -p lyn --test agent_contract
./scripts/lyn-eval.sh
```
