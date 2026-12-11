# Next steps — Lyn language (post-inventory)

Inventory/domain filing is **closed** (board empty; F-DOM-01 live). North-star product deepen (real QPU path, complete PQC) moves here as **language/runtime planning**, not more sticky inventory rows.

| Release | Meaning |
|---------|---------|
| **`v0.2.0`** | Language-era packaging + honest README matrix |
| **`v0.3.0`** | First language verticals closed: **F-LANG-01** + **F-LANG-02** |
| **`v1.0.0`** | Substrate release — language + law + run + wire + kits; vision H9–H12 still open |

## Still true (Brain / ADR)

- North star: real QPU path + complete PQC under customs (`lyn.quantum.north-star`).
- App logic stays `.lyn`; Rust = `lync`/kits only.
- WIP=1 vertical slices; `live`/`planned` only.

## Prioritized themes

| Priority | Theme | Feature ids | Status |
|----------|-------|-------------|--------|
| **1** | Backend honesty (AOT ↔ native) | **F-LANG-01** | `live` in v0.3.0 |
| **2** | Surface & ergonomics / diagnostics | **F-LANG-02** | `live` in v0.3.0 |
| 3 | Dense author-surface KPI | **F-LANG-03** | `live` — compact vs verbose bytes/token proxy |
| 4 | Wire deepen | **F-LANG-05** | planned (scaffold live as F-PL-32…41) |
| 5 | Trust spine | **F-LANG-06** · #460 | planned |
| 6 | QPU door → evidence | **F-LANG-07** · #459 | planned |
| 7 | Perf / throughput deepen | **F-LANG-08** | `live` — `f_lang_08_bench.sh` measured JSON |

`F-LANG-04` umbrella was **reshaped** (WIP=1) into F-LANG-05…08 — no sticky mega-`planned`.

## Asm toolchain migration (stages G0–G9)

Full goals/DoD: [ASM_MIGRATION.md](ASM_MIGRATION.md) · [`pack/asm-stages.json`](../pack/asm-stages.json) · **F-ASM-00** `live`.  
Path: G1 kernel → G2 host ABI → G3 AOT → G4–G5 VM/eval → G6 frontend → G7 kits → G8 CLI → **G9 Rust zero**.  
**Next WIP=1:** **F-ASM-99** (Rust zero — `0` `.rs` under `crates/`). F-ASM-13 `live` (CLI = C+asm; `crates/lync` gone).

## F-LANG-01 — AOT ↔ native honesty (AC closed)

1. **Recursion AOT:** `corpus/native_rec.lyn` `--build` + run matches `--native` (tail-value dense-if ported from JIT).
2. **Control-flow honesty:** `for` / `return` fail-closed on AOT; `--native` bridges with #40 notice.
3. **Docs:** [CODEGEN.md](CODEGEN.md) + [README](../README.md) match probes.
4. **Evidence:** `crates/lyn/tests/aot_hot.rs` · `scripts/aot_native_rec_smoke.sh` · audit row.

Leftover (wider AOT surface / LLVM) → new planned id, not sticky partial.

## F-LANG-02 — E400 AOT diagnose hints (AC closed)

1. AOT compile gaps emit stable **E400** JSON with an actionable **`hint`** (point to `--run`/`--vm`/`--native` + CODEGEN).
2. Golden: `aot_hot::f_lang_02_aot_for_is_e400_with_hint`.
3. Docs: [ERRORS.md](ERRORS.md) E400 row.

## F-LANG-03 — dense author-surface KPI (AC closed)

1. Twins `corpus/dense_kpi_compact.lyn` + `dense_kpi_verbose.lyn` — same `--run` stdout.
2. `scripts/dense_token_kpi.sh` JSON: `ratio_compact_over_verbose` **&lt; 0.75**; `token_proxy = ceil(bytes/4)` (not model tok/s).
3. Docs: [DENSE_SYNTAX.md](DENSE_SYNTAX.md) · this file.

Leftover wire/trust/QPU/perf deepen → **F-LANG-05…08** (one WIP slice at a time).

## Public show (F-PUB-01)

Anti-flank pack for Reddit/Show HN: [SHOW.md](SHOW.md) · `scripts/show_30s.sh` · KPI `ratio < 0.5` + E540. Do **not** lead with quantum/PQC/Mojo/AOT-everywhere.

## Non-goals for v0.3.x public posts

- Themes 3–6 as marketing (wire deepen, real PQC, live QPU, tok/s).
- Re-opening carved `later` FTQC/on-chip OS.
- Claiming “production-ready for everyone” — eval/kits-first + named limits (goalpost honesty).
