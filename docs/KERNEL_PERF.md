# Hot runtime kernels — measured (F-TL-17 S11)

**Rule:** move/annotate kernels only with profile evidence — never Rust→C rewrite of the frontend.

## Kernel: `lyn_kernel_i64_add`

| Item | Path |
|------|------|
| C source | [`runtime/lyn_kernels.c`](../runtime/lyn_kernels.c) |
| Bench harness | [`runtime/lyn_kernels_bench.c`](../runtime/lyn_kernels_bench.c) |
| Rust driver | `crates/lyn/src/kernel_profile.rs` |
| Host annotation | `lyn_int_div` in `host.rs` (soft-fail stays Rust; pure add twin in C) |

```bash
lyn kernel-profile
cargo test -p lyn --lib kernel_profile::
```

JSON reports `rust_ns` vs `c_ns` for 2e6 iters and checks accumulator parity.

Soft-fail integer division remains in Rust on purpose (defined errors). Pure arithmetic is the C candidate.
