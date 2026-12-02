# Variable fidelity LOD (F-PH-08 · F-HF-08)

Response detail levels: **0** terse · **1** normal (default) · **2** verbose.

| Builtin | Sketch |
|---------|--------|
| `lod_set(n)` | `n ∈ {0,1,2}` |
| `lod_get()` | → current |
| `lod_pick(lo, mid, hi)` | → Str by current LOD |

Corpus: `corpus/lod.lyn`.
