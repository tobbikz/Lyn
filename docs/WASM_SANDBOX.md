# Wasm + memory caps (F-TL-22)

Split from F-TL-14: foreign work stays isolated; now with **address-space** and **Wasm page** caps so OOM/oversize guests cannot take down Lyn.

| API | Cap |
|-----|-----|
| `run_capped_limited(..., FfiLimits { memory_bytes, timeout_ms })` | Unix `RLIMIT_AS` + time (E520–E524) |
| `run_wasm_i32_add` / `wasm_memory_pages` | Wasm memory pages + fuel (E524–E526) |

```bash
lyn wasm-sandbox corpus/wasm/add.wasm
cargo test -p lyn --lib wasm_sandbox::
cargo test -p lyn --lib ffi_sandbox::
```

Tiny guest: `corpus/wasm/add.wasm` exports `add(i32,i32)->i32` under default 16-page (1 MiB) cap.

Evidence: `crates/lyn/src/wasm_sandbox.rs` · `crates/lyn/src/ffi_sandbox.rs` · [FFI_SANDBOX.md](FFI_SANDBOX.md).
