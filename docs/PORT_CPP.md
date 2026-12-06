# C++ port ingest (F-TL-20)

Extends `lyn port` beyond `.py`/`.rs` to tiny C++:

```bash
lyn port corpus/port/fixtures/add.cpp
cargo test -p lyn --lib port::tests::ports_add_cpp
```

Supported subset: `int|long|int64_t name(int a, int b) { return a + b; }` (`.cpp` / `.cc` / `.cxx` / headers). Deep AST / templates → later deepen same id or a new split if needed.

Evidence: `crates/lyn/src/port.rs` · `corpus/port/fixtures/add.cpp`.
