# Causal audit log (F-TR-04)

Hash-chained event log (Merkle-lite).

| Builtin | Sketch |
|---------|--------|
| `audit_append(event)` | → entry hash `Str` |
| `audit_root()` | tip hash (`"0"` if empty) |
| `audit_len()` | → `I` |
| `audit_verify()` | recompute chain → `B` |

Corpus: `corpus/audit_log.lyn`.
