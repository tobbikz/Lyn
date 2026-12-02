# Information-flow labels (F-HF-23)

`public` ⊑ `internal` ⊑ `secret` — cleaner may flow into dirtier; never reverse.

| Builtin | Sketch |
|---------|--------|
| `label(lab, v)` | → `Labeled[T]` |
| `label_of` / `label_unwrap` / `label_ok` | query |
| `label_flows(src, dst)` | → `B` iff src may enter dst |

Corpus: `corpus/label.lyn`. Gaps: compile-time leak ban on assigns.
