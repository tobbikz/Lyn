# Provenance on data / decisions (F-AG-09)

Lineage stamps for agent decisions and data. Complements epistemic trust ([EPISTEMIC.md](EPISTEMIC.md)) — provenance answers *who/why/from*, not *how clean*.

## Type `Provenance`

Builtin named type (not a user `record`). Fields:

| Field | Type | Role |
|-------|------|------|
| `source` | `Str` | Origin kind (`user`, `tool`, `agent`, `mem`, …) — non-empty |
| `agent` | `Str` | Actor id — non-empty |
| `reason` | `Str` | Decision / derivation note |
| `parent` | `Str` | Content-hash of parent stamp, or `""` for root |
| `step` | `I` | Monotonic lineage depth (`≥ 0`) |

## Builtins

| Builtin | Sketch |
|---------|--------|
| `provenance(source, agent, reason, parent, step)` | → `Provenance` |
| `provenance_ok(p)` | schema check → `B` |
| `provenance_hash(p)` | content-hash → `Str` (for chaining) |
| `provenance_extend(p, source, agent, reason)` | → child with `parent=hash(p)`, `step=p.step+1` |
| `provenance_wire(p)` | → JSON Str (`lyn_provenance` envelope) |
| `provenance_parse(s)` | JSON Str → `Provenance` |

Wire envelope: `{ "lyn_provenance": 1, "source", "agent", "reason", "parent", "step" }`.

Corpus: `corpus/provenance.lyn`. Gaps: attach-to-value wrapper type, graph query (F-HF-16), Merkle audit (F-TR-04).
