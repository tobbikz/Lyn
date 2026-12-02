# Introspection (F-NS-08)

Snapshot of live budgets, depths, and registries for agent self-checks.

## Type `Introspect`

| Field | Type | Meaning |
|-------|------|---------|
| `quota` | `I` | hard call quota left (`-1` unlimited) |
| `recursion` | `I` | current frame depth |
| `recursion_limit` | `I` | limit (`-1` unlimited) |
| `world` | `I` | `world_depth` |
| `sandbox` | `I` | nested sandbox depth |
| `sandbox_on` | `B` | sandbox active |
| `clock` | `I` | Lamport now |
| `fuel` | `I` | remaining `@fuel` (`-1` unlimited) |
| `lod` | `I` | current LOD 0/1/2 |
| `skills` | `I` | registered skill count |
| `scars` | `I` | negative-path scar count |

## Builtin

`introspect()` → `Introspect`

Corpus: `corpus/introspect.lyn`. Gaps: latency histograms, stale-context age.
