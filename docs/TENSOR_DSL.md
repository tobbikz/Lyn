# Tensor DSL for fast prototypes (F-ML-10)

Short `td_*` constructors over `Ten[I]` — arch sketching without verbose `tensor([...])` loops. Full tensor ops remain [TENSORS.md](TENSORS.md).

| Fn | Meaning |
|----|---------|
| `td_zeros(n)` | length-`n` zeros |
| `td_ones(n)` | ones |
| `td_arange(n)` | `0..n-1` |
| `td_full(n,v)` | fill |
| `td_len(t)` | numel |

```bash
cargo test -p lyn --lib tensor_dsl::
lyn test corpus/tensor_dsl.lyn
```

Evidence: `crates/lyn/src/tensor_dsl.rs`.
