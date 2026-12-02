# Stagnation / loop detection (F-PH-10)

Repeated identical signals trip **E510**.

| Builtin | Sketch |
|---------|--------|
| `stagnation_limit(n)` | max streak (default 3) |
| `stagnation_observe(sig)` | → `B`; errors at limit |
| `stagnation_streak()` | current streak |
| `stagnation_clear()` | reset |
| `stagnation_limit_get()` | → limit |

Corpus: `corpus/stagnation.lyn`.
