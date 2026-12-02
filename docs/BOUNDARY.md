# Boundary guards (F-HF-25)

Foreign values enter as **TAINTED**; VERIFIED only via `verify_gate`.

| Builtin | Sketch |
|---------|--------|
| `foreign(v)` | → `Tainted[T]` |
| `boundary_admit(kind, v)` | schema check then Tainted; else **E511** |
| `is_foreign(v)` | → `B` |

Kinds: `int` `str` `bool` `float` `list` `record` `map` …

Corpus: `corpus/boundary.lyn`.
