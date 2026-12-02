# Time-travel state (F-PH-04)

Ring history of checkpoints. `k=0` is newest (`@state[t-k]` analogue).

| Builtin | Sketch |
|---------|--------|
| `state_checkpoint()` | `checkpoint()` + push → id |
| `state_at(k)` | → id at lag `k` |
| `state_rewind(k)` | rewind to that snap |
| `state_len` / `state_cap(n)` | length / max ring size |

Corpus: `corpus/state.lyn`. Builds on [CHECKPOINT.md](CHECKPOINT.md).
