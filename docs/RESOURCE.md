# Resource accounting + entropy (F-PH-05 · F-HF-19)

| Builtin | Sketch |
|---------|--------|
| `resource_compute()` | user-fn call counter (bumps on enter) |
| `resource_compute_clear()` | reset counter |
| `entropy_set(n)` | RNG draw budget |
| `entropy_left` / `entropy_used` / `entropy_clear` | query / disable |
| `random_int` | burns 1 entropy when set → **E509** if empty |

Corpus: `corpus/resource.lyn`. Gaps: wall/energy meters, bit-exact replay seeds beyond `random_seed`.
