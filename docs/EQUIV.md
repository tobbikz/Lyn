# Cross-impl equivalence (F-TL-11 S6)

Harness: Lyn native `add` vs Python `a+b` via process sandbox (`run_capped`).

```bash
lyn equiv
cargo test -p lyn --lib equiv::
```

Evidence: `crates/lyn/src/equiv.rs`.
