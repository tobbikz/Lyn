# Next steps — Lyn language (post-inventory)

Inventory/domain filing is **closed** (board empty; F-DOM-01 live). North-star product deepen (real QPU path, complete PQC) moves here as **language/runtime planning**, not more sticky inventory rows.

| Release | Meaning |
|---------|---------|
| **`v0.2.0`** | Language-era packaging + honest README matrix |
| **`v0.3.0`** | First language verticals closed: **F-LANG-01** + **F-LANG-02** |

## Still true (Brain / ADR)

- North star: real QPU path + complete PQC under customs (`lyn.quantum.north-star`).
- App logic stays `.lyn`; Rust = `lync`/kits only.
- WIP=1 vertical slices; `live`/`planned` only.

## Prioritized themes

| Priority | Theme | Feature ids | Status |
|----------|-------|-------------|--------|
| **1** | Backend honesty (AOT ↔ native) | **F-LANG-01** | `live` in v0.3.0 |
| **2** | Surface & ergonomics / diagnostics | **F-LANG-02** | `live` in v0.3.0 |
| 3 | Wire deepen | F-WIRE follow-ons | planned (post-0.3) |
| 4 | Trust spine | #460 path | planned |
| 5 | QPU door → evidence | #459 path | planned |
| 6 | Perf / agent throughput | #49 KPIs | planned |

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

## Non-goals for v0.3.0

- Themes 3–6 (wire deepen, real PQC, live QPU, perf KPI program).
- Re-opening carved `later` FTQC/on-chip OS.
- Claiming “production-ready for everyone” — public posts must state eval/kits-first limits (goalpost honesty).
