# Neuro-symbolic bridge (F-ML-09)

Continuous tensor read ∧ discrete logic:

| Fn | Role |
|----|------|
| `ns_ok(ten, idx, expected)` | `tensor_get` equality as Bool |
| `ns_and(a, b)` | bridge continuous ∧ symbolic |

```bash
cargo test -p lyn --lib neuro_sym::
```

Evidence: `crates/lyn/src/neuro_sym.rs`.
