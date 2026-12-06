# Parallel compile (F-TL-19 S13)

Design + spike: wall-clock on **≥2** independent check units. Frontend language irrelevant — threads over parse+check.

```bash
lyn parallel-compile corpus/hello.lyn corpus/trace_smoke.lyn
cargo test -p lyn --lib parallel_compile::
```

JSON reports `serial_ns`, `parallel_ns`, `speedup_x`. Full multi-module kit graphs / work-stealing remain follow-ons; this closes the S13 spike.

Evidence: `crates/lyn/src/parallel_compile.rs`.
