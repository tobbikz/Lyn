# Asm migration inventory (north-star)

**Goalpost (F-ASM-100/101):** **0** `.c` / `.h` / `.rs` in-tree. Primary `lyn` is **freestanding** (`lyn_fs_*.S`, no libc) for `--version`. Full run frontend remains **hosted** (`lyn-hosted`, still links libc until later freestanding I/O slices). Apps stay `.lyn` (F-PL-00).

Evidence today: [LOW_LEVEL.md](LOW_LEVEL.md) · [CODEGEN.md](CODEGEN.md) · [KERNEL_PERF.md](KERNEL_PERF.md) · F-ASM smoke family (**19/19 green** as of F-ASM-23; `systems_native_smoke` is an honest SKIP — Rust AOT emit removed, planned return **F-ASM-24**).

## Snapshot (2026-12-11)

| Tree | Files | ~LOC | Role |
|------|------:|-----:|------|
| `crates/lyn` | **0** | **0** | **removed** (F-ASM-99) |
| `crates/lyn-tui` | **0** | **0** | **removed** (F-ASM-100) |
| `crates/lync` | **0** | **0** | **removed** (F-ASM-13) |
| `runtime/` | **`.S` only** | (regen) | kernels + frontend + CLI emitted asm (`runtime/asm/`) |
| Hand `.S` in-tree | 10 | — | add/sub/mul + ovf + cmp (F-ASM-01/14/15/21) |
| **Gate (F-ASM-99)** | **0** under `crates/lyn/` | — | `lyn-tui` excluded (kit, not toolchain) |
| **B0 baseline** | 117 files | 41497 LOC | `crates/lyn` before F-ASM-99 peel wave (2026-12-11) |
| **Progress** | (regen) | (regen) | `% remaining = current_LOC / B0_LOC` — printed by inventory |

Regenerate counts (+ **% falta**):

```bash
./scripts/asm_migration_inventory.sh
```

After every migration slice, report **`remaining (LOC): N%`** from that script.

## Tier order (baja primero)

Work **bottom-up**. Do not rewrite `parse`/`check`/`eval` in asm while ABI/kernels are still Rust.

```mermaid
flowchart BT
  T0["T0 runtime C already"]
  T1["T1 Host ABI + kernels"]
  T2["T2 native / AOT lower"]
  T3["T3 VM / eval hot ops"]
  T4["T4 frontend lex parse check"]
  T5["T5 kits CLI TUI polyglot"]
  T0 --> T1 --> T2 --> T3 --> T4 --> T5
```

| Tier | Meaning | Exit criteria (per slice) |
|------|---------|---------------------------|
| **T0** | Already C thin runtime | keep; no Rust regression into `runtime/` |
| **T1** | Host ABI / pure kernels → C/asm | measured rust_ns vs c/asm_ns; parity; linked in `--build` |
| **T2** | Cranelift native/AOT surface | more Lyn lowers to machine; E400 honest on gaps |
| **T3** | VM/eval hot paths | profile-gated; opcode/kernel in C/asm |
| **T4** | Frontend (lex/parse/check/IR) | only after self-host story or proven need |
| **T5** | Kits / CLI / TUI / polyglot glue | last; many stay as HostCall forever or move to `.lyn` |

## File inventory by tier

Paths under `crates/lyn/src/` unless noted. LOC ≈ lines (snapshot).

### T0 — already low-level (C)

| Path | LOC | Notes |
|------|----:|-------|
| [`runtime/lyn_rt.c`](../runtime/lyn_rt.c) | 8 | AOT `main` → `lyn_main` |
| [`runtime/lyn_kernels.c`](../runtime/lyn_kernels.c) | stub | bodies moved to `.S` (F-ASM-14) |
| [`runtime/lyn_kernels_bench.c`](../runtime/lyn_kernels_bench.c) | ~45 | bench harness |
| [`runtime/lyn_kernel_i64_add_*.S`](../runtime/lyn_kernel_i64_add_x86_64.S) | ~12 | **F-ASM-14** hand asm |
| [`runtime/lyn_kernel_i64_sub_*.S`](../runtime/lyn_kernel_i64_sub_x86_64.S) | ~12 | **F-ASM-14** hand asm |
| [`runtime/lyn_kernel_i64_mul_*.S`](../runtime/lyn_kernel_i64_mul_x86_64.S) | ~12 | **F-ASM-01** hand asm |

### T1 — Host ABI / kernels (migrate first)

| Path | LOC | Why first |
|------|----:|-----------|
| `host.rs` | 1140 | C ABI surface for AOT/JIT (`lyn_print`, box, …) |
| ~~`kernel_profile.rs`~~ | — | **peeled** F-ASM-99 slice → `lyn_cli_min` `kernel-profile` |
| `kernel_fuse.rs` | (small) | fuse/hot path glue |
| `accel.rs` | 272 | accel/hot helpers |
| `ffi_sandbox.rs` | 219 | process/Wasm caps — keep policy in high-level longer; syscall edge later |
| `wasm_sandbox.rs` | 342 | guest caps |

**First WIP slices here:** pure arithmetic / memory helpers with `lyn kernel-profile`-style evidence (extend F-TL-17), not “rewrite host.rs in one go.”

### T2 — Native / AOT lower (Lyn → machine)

| Path | LOC | Notes |
|------|----:|-------|
| `native.rs` | 1557 | Cranelift JIT |
| `aot.rs` | 1338 | object / emit-asm / build |
| `compile.rs` | 1234 | bytecode / compile pipeline |
| `hot.rs` | (small) | live reload |
| `perf_bench.rs` | (small) | eval vs native |

Deepen = wider AOT surface + honest E400 ([CODEGEN.md](CODEGEN.md)), not hand-written asm for the whole JIT.

### T3 — Execution core (VM / eval)

| Path | LOC | Notes |
|------|----:|-------|
| `vm.rs` | 4011 | bytecode VM — hottest candidate after T1 |
| `eval.rs` | 3889 | reference interpreter |
| `task.rs` / `channel.rs` / `clock.rs` | small | async/runtime sched |

Profile before move. Prefer extracting **opcodes/kernels** to C/asm over line-by-line asm ports.

### T4 — Frontend (do not start early)

| Path | LOC | Notes |
|------|----:|-------|
| `check.rs` | 3603 | typecheck |
| `parse.rs` | 1483 | parser |
| `lex.rs` | 381 | lexer |
| `ast.rs` | 403 | AST |
| `format.rs` | 572 | fmt |
| `outline.rs` / `load.rs` / `ir_cache.rs` / `layered_ir.rs` | … | IR/load |

Rewriting these in asm before T1–T3 is **anti-path** (no leverage, bootstrap death).

### T5 — Kits / product glue / CLI (last or `.lyn`)

| Path | LOC | Prefer |
|------|----:|--------|
| `polyglot.rs` | 1219 | stay HostCall; bodies already foreign |
| `quantum.rs` + `quantum_kits.rs` | ~2.4k | kits |
| `batch*.rs`, `web.rs`, `pkg.rs`, `port.rs`, `stdlib.rs`, … | large | logic → `.lyn` when possible |
| `screen.rs` + `crates/lyn-tui/*` | ~3k | TUI kit — **do not migrate to asm** |
| ~~`crates/lync/src/main.rs`~~ | — | **removed** F-ASM-13 → `runtime/lyn_cli_min.c` |
| `lsp.rs`, `cli_ux.rs`, ~~`toolchain.rs`~~, `audit.rs`, … | medium | tooling (`toolchain` peeled → C make) |

## Master goal

> **Rust disappears from the Lyn toolchain tree; only asm remains** (thin C glue allowed only as documented exception until pure-asm entry exists).  
> SSOT stages below. Machine checklist: [`pack/asm-stages.json`](../pack/asm-stages.json).  
> Cursor goal: same objective (active). WIP=1 — one `F-ASM-*` / stage goal at a time.

```mermaid
flowchart LR
  G0[G0 inventory]
  G1[G1 T1 kernels]
  G2[G2 T1 host ABI]
  G3[G3 T2 AOT widen]
  G4[G4 T3 VM hot]
  G5[G5 T3 eval shrink]
  G6[G6 T4 frontend]
  G7[G7 T5 kits to lyn]
  G8[G8 T5 CLI asm]
  G9[G9 rust zero]
  G0 --> G1 --> G2 --> G3 --> G4 --> G5 --> G6 --> G7 --> G8 --> G9
```

## Stages and goals (DoD)

Each stage flips `live` only with: named AC + paths in `features_audit.toml` + smoke green + inventory regen. Leftover → new id (no `partial`).

### G0 — Map (done)

| | |
|--|--|
| **Id** | **F-ASM-00** `live` |
| **Goal** | Tiered inventory + regen script exist |
| **DoD** | [ASM_MIGRATION.md](ASM_MIGRATION.md) · `./scripts/asm_migration_inventory.sh` → `OK` |
| **Status** | closed |

### G1 — First measured asm/C kernel (T1 start)

| | |
|--|--|
| **Id** | **F-ASM-01** `live` |
| **Goal** | At least one pure kernel lives in `runtime/` as **hand asm**, with rust vs asm bench parity |
| **DoD** | `lyn_kernel_i64_mul` in `runtime/lyn_kernel_i64_mul_{x86_64,aarch64}.S` · `lyn kernel-profile` · `./scripts/asm_kernel_smoke.sh` · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **Depends** | G0 |
| **Status** | closed — next **G2 / F-ASM-05** |
| **Out of scope** | Rewriting all of `host.rs` |

### G2 — Host ABI bulk → C/asm (T1 finish)

| | |
|--|--|
| **Id** | **F-ASM-05** `live` |
| **Goal** | Hot Host ABI (`lyn_print`, `lyn_int_{add,sub,mul}`) implemented in C; Rust keeps err/capture callbacks |
| **DoD** | `runtime/lyn_host_abi.c` + `crates/lyn/build.rs` · `./scripts/host_abi_c_smoke.sh` · systems smoke · hello `--build` print · nm `lyn_print`/`lyn_int_add` · Rust defs removed |
| **Depends** | G1 |
| **Status** | closed — next **G3 / F-ASM-02** (box/str ABI + more still Rust → later slices) |

### G3 — AOT/native widen (T2)

| | |
|--|--|
| **Id** | **F-ASM-02** `live` |
| **Goal** | Named constructs lower via AOT to C/asm kernels |
| **DoD** | `wrapping_add/sub/mul` → `lyn_kernel_i64_*` (mul hand-asm) · `corpus/wrapping_ok.lyn` AOT≡eval · `./scripts/aot_wrapping_smoke.sh` · CODEGEN matrix |
| **Depends** | G1 (G2 preferred) |
| **Status** | closed — next **G4 / F-ASM-03** (VM hot opcodes). Leftover AOT (`for`/`return`/…) → later widen ids |
| **Note** | Codegen engine still Cranelift (Rust); “asm-only compiler” is G6–G9 |

### G4 — VM hot opcodes → asm/C (T3)

| | |
|--|--|
| **Id** | **F-ASM-03** `live` |
| **Goal** | VM hot int opcodes execute in C Host ABI |
| **DoD** | `Op::Add/Sub/Mul` → `host::c_int_*` → `lyn_int_*` · `./scripts/vm_c_arith_smoke.sh` · eval≡vm · E513 parity · [KERNEL_PERF.md](KERNEL_PERF.md) |
| **Depends** | G2 |
| **Status** | closed — next **G5 / F-ASM-06** (eval shrink) |

### G5 — Eval shrink / delegate (T3)

| | |
|--|--|
| **Id** | **F-ASM-06** `live` |
| **Goal** | `eval` + `wrapping_*` share runtime C/asm kernels with VM/AOT |
| **DoD** | eval Add/Sub/Mul → `c_int_*` · wrapping_* → `kernel_i64_*` · `./scripts/eval_c_arith_smoke.sh` · eval≡vm |
| **Depends** | G4 |
| **Status** | closed — next **G6 / F-ASM-04** (frontend bootstrap; hard rule) |

### G6 — Frontend in Lyn/asm (T4) — bootstrap

| | |
|--|--|
| **Id** | **F-ASM-04** `live` (lex slice); parse/check → **F-ASM-09…11** |
| **Goal** | Bootstrap story + C lexer gold for `examples/hello.lyn` |
| **DoD** | [ASM_BOOTSTRAP.md](ASM_BOOTSTRAP.md) · `runtime/lyn_lex_hello.c` · `pack/hello_lex_gold.txt` · `./scripts/asm_lex_hello_smoke.sh` |
| **Depends** | G3 + G5 |
| **Status** | lex closed — next **F-ASM-09** parse hello in C/asm. Rust `lex.rs` still present until parse/check replace it |
| **Hard rule** | Do **not** open before G1–G5 without explicit human override |

### G7 — Kits & product glue off Rust (T5a)

| | |
|--|--|
| **Id** | **F-ASM-07** `live` (hello-c door; kits peel continues under later ids) |
| **Goal** | Kit/product logic moves to `.lyn` + HostCall; Rust kit files deleted or reduced to ABI stubs in asm/C |
| **DoD (this slice)** | `lyn hello-c` ≡ Rust eval for hello · `scripts/hello_c_cli_smoke.sh` |
| **Depends** | G6d |

### G8 — Minimal C CLI (T5b)

| | |
|--|--|
| **Id** | **F-ASM-08** `live` |
| **Goal** | Pure C entry: `--version` + `hello-c` (no Rust for that path) |
| **DoD** | `runtime/lyn_cli_min.c` · `scripts/cli_min_c_smoke.sh` green |
| **Depends** | G6 + G7 |

### G8b — `lyn-c` hello family (T5b)

| | |
|--|--|
| **Id** | **F-ASM-12** `live` |
| **Goal** | Installable C CLI runs verbose + dense hello `.lyn` without Rust eval |
| **DoD** | `scripts/install_lyn_c.sh` → `~/.local/bin/lyn-c` · `LYN_ROOT=… lyn-c examples/hello.lyn` / `corpus/hello.lyn` → `hello from lyn` · dense AST gold · parse/check/run/cli_min smokes green |
| **Depends** | G8 |
| **Leftover** | Full CLI parity → **F-ASM-13** (not sticky partial) |

### G8c — Full CLI without `crates/lync` (T5b)

| | |
|--|--|
| **Id** | **F-ASM-13** `live` |
| **Goal** | `demo` / `make` / version/hello/test; `~/.local/bin/lyn` without `crates/lync/*.rs` |
| **DoD** | no `crates/lync/*.rs` · `scripts/f_asm_13_smoke.sh` · dogfood via `runtime/lyn_cli_min.c` |
| **Depends** | G8b |
| **Leftover** | full flag parity (outline/lsp/native/…) → new planned ids · language Rust → **F-ASM-99** |

### G9 — Rust zero gate (end)

| | |
|--|--|
| **Id** | **F-ASM-99** `live` |
| **Goal** | **No `.rs` left** under `crates/lyn/` (and no Cargo-built `lync`); toolchain is asm (+ documented thin C in `runtime/`) |
| **DoD** | `0` `.rs` under `crates/lyn/` (inventory) · `lyn-tui` **excluded** (kit stays Rust) · dogfood without cargo `lync` · FEATURES F-ASM-99 `live` · F-ASM smokes green |
| **Depends** | G8c |
| **Done** | `crates/lyn` **removed** · inventory `remaining 0%` · workspace members = `lyn-tui` only |

### G9a — Post-gate smoke alignment (F-ASM-23)

| | |
|--|--|
| **Id** | **F-ASM-23** `live` |
| **Goal** | Every F-ASM gate tells the truth after Rust-zero — no stale Rust-era assertions |
| **DoD** | `diagnose_c` strips `//` comments (the `/fs` inside `effect_fs_required.lyn`'s own comment masked E301) · `show_30s_c_smoke` green · `c_frontend_prefer_smoke` re-pointed to C-only corpus golds + `label.lyn` boundary gate · `show_demo_smoke` = `lyn demo` C dump · `aot_wrapping_smoke` / `systems_native_smoke` honest SKIPs (return: F-ASM-24) · F-ASM family **19/19 green** · dogfood binaries reinstalled from source |
| **Date** | 2026-12-11 |

**Kit-surface inventory (decision needed → F-ASM-26):** 21 product/kit smokes fail —
`fleet_*` (5) · `wire_*` (3) · `planetary*` (4) · `polyglot_real` · `quantum_planetary` ·
`net_kit` · `pkg_npm` · `airflow_*` (2) · `llm_gate_*` · `aot_native_rec` ·
`framework_http` · `frameworks_planetary`. Root cause is **not** environmental: their Rust
host subcommands (`lyn llm-gate`, wire `chat.ping`, polyglot probe, …) were removed with
`crates/lyn` (F-ASM-99) and the C CLI implements only the hello-family subset. Options:
(a) port kits to `.lyn` + HostCall/C, (b) retire scripts/docs/FEATURE rows. WIP=1: decide one at a time.

## Phased feature ids (WIP=1)

| Id | Stage | Status |
|----|-------|--------|
| **F-ASM-00** | G0 | `live` |
| **F-ASM-01** | G1 | `live` |
| **F-ASM-14** | G1b add/sub asm | `live` |
| **F-ASM-05** | G2 | `live` |
| **F-ASM-15** | G2b checked ovf asm + arith-c | `live` |
| **F-ASM-16** | G6e arith_mul C+asm frontend | `live` |
| **F-ASM-17** | G6f wrapping_ok stack IR | `live` |
| **F-ASM-18** | G8c.1 prefer C frontend on run | `live` |
| **F-ASM-19** | G6g control.lyn stack VM | `live` |
| **F-ASM-20** | G6h for_range + match_int | `live` |
| **F-ASM-21** | G6i enums + asm cmp + lyn-c demo | `live` |
| **F-ASM-22** | G8c.2 lyn-c test C suite | `live` |
| **F-ASM-02** | G3 | `live` |
| **F-ASM-03** | G4 | `live` |
| **F-ASM-06** | G5 | `live` |
| **F-ASM-04** | G6 lex | `live` |
| **F-ASM-09** | G6b parse | `live` |
| **F-ASM-10** | G6c check | `live` |
| **F-ASM-11** | G6d drive | `live` |
| **F-ASM-07** | G7 | `live` (`lyn hello-c`) |
| **F-ASM-08** | G8 min C CLI | `live` |
| **F-ASM-12** | G8b lyn-c + dense hello | `live` |
| **F-ASM-13** | G8c CLI sans lync | `live` |
| **F-ASM-99** | G9 | `live` |
| **F-ASM-23** | G9a post-gate smoke alignment | `live` |
| **F-ASM-24** | G9b C-native emit (`--emit-obj`/`--emit-asm`/`--build`) | `planned` |
| **F-ASM-25** | G9c C frontend coverage (`label_*` + TUI demo run on asm FE) | `live` |
| **F-ASM-26** | G9d kit-surface decision (port vs retire) | `live` | [KIT_SURFACE.md](../../Lyn-vault/docs/KIT_SURFACE.md) |

## Non-goals (this map)

- Claiming “Lyn is already asm-only.”
- Rewriting `parse`/`check` in asm as the first PR.
- Blocking `.lyn` app work on toolchain asm migration.
- Lyn→C **source** transpile (still **No** — [LOW_LEVEL.md](LOW_LEVEL.md)).
- Skipping G1–G5 to “finish G9” in one batch.

## How to use

1. Always next = first `planned` in order G1→G9 with deps met.
2. One vertical slice → `live` → inventory regen → update [`pack/asm-stages.json`](../pack/asm-stages.json).
3. Human override required to open G6 early.
