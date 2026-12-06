# FFI process sandbox (F-TL-14 S4)

Untrusted foreign work runs in a **child process** with a wall-clock timeout so hangs/crashes do not take down the Lyn runtime (extends F-AG-11).

| API | Role |
|-----|------|
| `lyn::run_capped(program, args, timeout_ms)` | spawn + poll; kill on deadline |
| **E520** | `timeout_ms == 0` |
| **E521** | spawn/wait failure |
| **E522** | nonzero exit |
| **E523** | timeout (foreign hang; Lyn still alive) |

Evidence: `crates/lyn/src/ffi_sandbox.rs` · `ffi_sandbox::tests::capped_hang_times_out_runtime_survives`.

```bash
cargo test -p lyn --lib ffi_sandbox::
```

**F-TL-22:** memory caps via `run_capped_limited` + Wasm page/fuel guest — [WASM_SANDBOX.md](WASM_SANDBOX.md).
