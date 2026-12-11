# Hot runtime kernels — measured (F-TL-17 · F-ASM-01 · F-ASM-14)

**Rule:** move/annotate kernels only with profile evidence — never Rust→C/asm rewrite of the frontend.

## Kernels

| Kernel | Lang | Path | Feature |
|--------|------|------|---------|
| `lyn_kernel_i64_add` | **asm** | [`runtime/lyn_kernel_i64_add_x86_64.S`](../runtime/lyn_kernel_i64_add_x86_64.S) · [`…_aarch64.S`](../runtime/lyn_kernel_i64_add_aarch64.S) | **F-ASM-14** G1b |
| `lyn_kernel_i64_sub` | **asm** | [`runtime/lyn_kernel_i64_sub_x86_64.S`](../runtime/lyn_kernel_i64_sub_x86_64.S) · [`…_aarch64.S`](../runtime/lyn_kernel_i64_sub_aarch64.S) | **F-ASM-14** G1b |
| `lyn_kernel_i64_mul` | **asm** | [`runtime/lyn_kernel_i64_mul_x86_64.S`](../runtime/lyn_kernel_i64_mul_x86_64.S) · [`…_aarch64.S`](../runtime/lyn_kernel_i64_mul_aarch64.S) | **F-ASM-01** G1 |

| Item | Path |
|------|------|
| Header | [`runtime/lyn_kernels.h`](../runtime/lyn_kernels.h) |
| Bench harness | [`runtime/lyn_kernels_bench.c`](../runtime/lyn_kernels_bench.c) |
| Driver | C CLI `lyn kernel-profile` ([`runtime/lyn_cli_min.c`](../runtime/lyn_cli_min.c)) — Rust `kernel_profile.rs` peeled (F-ASM-99) |
| Smoke | `scripts/asm_kernel_smoke.sh` |
| Host note | soft-fail `lyn_int_div` stays Rust; checked `lyn_int_*` → hand-asm `lyn_asm_*_ovf` (F-ASM-15) |

```bash
./scripts/build_lyn_c.sh
LYN_ROOT=$PWD ./target/debug/lyn kernel-profile   # JSON: add+mul asm
./scripts/asm_kernel_smoke.sh
```

JSON fields: `kernel`, `impl_lang` (`asm`), `source`, `note`.

## VM hot path (F-ASM-03)

VM `Op::Add` / `Sub` / `Mul` call `host::c_int_*` → `runtime/lyn_host_abi.c` (`lyn_int_*`).
Overflow still E513 (parity with eval). Evidence: `./scripts/vm_c_arith_smoke.sh`.

## Eval path (F-ASM-06)

Eval Int Add/Sub/Mul use the same `c_int_*` as the VM. `wrapping_*` uses `kernel_i64_*` (all hand asm). Smoke: `./scripts/eval_c_arith_smoke.sh`.

Migration map: [ASM_MIGRATION.md](ASM_MIGRATION.md) (**next:** F-ASM-99 Rust zero).
