# Constitutional invariants (F-TR-03)

Immutable key/value rules at the runtime root. After `constitution_seal()`, sets fail with **E508**.

| Builtin | Sketch |
|---------|--------|
| `constitution_set(k,v)` | before seal only |
| `constitution_seal()` | lock |
| `constitution_sealed()` | → `B` |
| `constitution_has` / `get` / `ok` / `len` | query |

Corpus: `corpus/constitution.lyn`.
