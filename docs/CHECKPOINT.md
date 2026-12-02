# Checkpoints / reversibility (F-AG-12)

Snapshot **mem world stack** + Lamport clock + LOD; rewind by id.

| Builtin | Sketch |
|---------|--------|
| `checkpoint()` | → id `Str` |
| `checkpoint_has(id)` | → `B` |
| `rewind(id)` | restore snap |
| `checkpoint_len()` | stored count |

Corpus: `corpus/checkpoint.lyn`. Gaps: full TLS (scars/skills), hot-patch IR rewind.
