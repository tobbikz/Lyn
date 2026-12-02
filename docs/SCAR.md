# Negative decision trees / scars (F-WD-03)

Remember paths that failed so agents skip them.

| Builtin | Sketch |
|---------|--------|
| `scar_record(path, reason)` | upsert failure note |
| `scar_has(path)` | → `B` |
| `scar_why(path)` | → `Option[Str]` |
| `scar_clear(path)` | remove |
| `scar_len()` | → count |

Corpus: `corpus/scar.lyn`. Gaps: tree structure, cross-process persistence, SCAR_SHARE (F-XC-25).
