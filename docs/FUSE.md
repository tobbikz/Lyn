# Multi-agent answer fuse (F-NS-06)

Conflict resolve for parallel agent outputs.

## Builtins

| Builtin | Sketch |
|---------|--------|
| `fuse_answers(xs, mode)` | `List[Str]` → `Str`; mode = `majority` \| `first` \| `concat` |
| `fuse_intents(xs)` | `List[Intent]` → `Option[Intent]`; same `kind`, max confidence; mixed kinds → `None` |

Corpus: `corpus/fuse.lyn`. Gaps: weighted votes, proof-carrying merge, latent fuse (F-NS-07).
