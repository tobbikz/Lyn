# IR check cache (F-TL-18 S12)

Incremental agent loop: hash(source) → skip full `check` on hit; log hit/miss.

```bash
lyn ir-cache corpus/hello.lyn
cargo test -p lyn --lib ir_cache::
```

First pass = `miss`, second identical source = `hit`. Edit → new hash → `miss`.

Evidence: `crates/lyn/src/ir_cache.rs`.
