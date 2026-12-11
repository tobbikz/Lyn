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

Migration map: [ASM_MIGRATION.md](ASM_MIGRATION.md).

## F-SPEED-01 — max-speed bank (measured)

```bash
./scripts/f_speed_01_bench.sh   # JSON + gate ratios ≤ 1.0
```

Tight freestanding loops (`runtime/asm/lyn_bench_ops_*.S`): inline add/sub + `lea` mul, 4× unroll, median of 5 runs vs C `-O3` and rustc `-C opt-level=3` (anti-DCE barriers on baselines). E2E loop wall time included. **No marketing claims beyond the JSON.**

## F-SPEED-02 — ILP + L1 fill (measured, strict &lt; 1.0)

```bash
./scripts/f_speed_02_bench.sh   # JSON + gate median-of-ratios < 1.0
```

Same `lyn_bench_ops_*.S` bank, tightened: 8-accumulator `lea` add/sub (2× unroll, full-flag `sub` counter), 4-chain `lea`×3+1 mul (2× unroll), L1-resident `rep stosq` fill vs C/Rust scalar stores (anti-DCE). Interleaved trials → median of per-trial ratios; `taskset -c 0` when available. E2E included. **No marketing claims beyond the JSON.**

## F-SPEED-03 — hash + copy + select (measured, strict &lt; 1.0)

```bash
./scripts/f_speed_03_bench.sh   # JSON + gate median-of-ratios < 1.0
```

New freestanding bank (`runtime/asm/lyn_bench_bank2_*.S`): 4-stream xor-rot-add hash (2× unroll), L1 `rep movsq` copy vs scalar C/Rust stores, data-dependent ±v `cmov` select over buffer (avoids strength-reduction). Same interleaved median-of-ratios gate + e2e hash. **No marketing claims beyond the JSON.**

## F-SPEED-04 — scan + popcnt + cmp (measured, strict &lt; 1.0)

```bash
./scripts/f_speed_04_bench.sh   # JSON + gate median-of-ratios < 1.0
```

Bank3 (`runtime/asm/lyn_bench_bank3_*.S`): 4-wide qword scan/find, 8-wide `popcntq` sum, AVX2 `vpcmpeqq` memcmp-until-mismatch vs C/Rust scalar baselines (`-mpopcnt`). E2E = popcnt subset. **No marketing claims beyond the JSON.**
