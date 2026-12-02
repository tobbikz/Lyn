# Graceful degradation (F-WD-05)

Re-route primary → fallback when mode is `degraded` or `safe`.

| Builtin | Sketch |
|---------|--------|
| `degrade_set(primary, fallback)` | register |
| `degrade_mode(m)` | `normal`\|`degraded`\|`safe` |
| `degrade_mode_get()` | → mode |
| `degrade_route(primary)` | → routed name |
| `degrade_len()` | fallback count |

Corpus: `corpus/degrade.lyn`.
