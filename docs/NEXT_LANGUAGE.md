# Next steps — Lyn language (post-inventory)

Inventory/domain filing is **closed** (board empty; F-DOM-01 live). North-star product deepen (real QPU path, complete PQC) moves here as **language/runtime planning**, not more sticky inventory rows.

**Release:** `v0.2.0` — *language era* packaging ([README](../README.md) backend matrix · this file).

## Still true (Brain / ADR)

- North star: real QPU path + complete PQC under customs (`lyn.quantum.north-star`).
- App logic stays `.lyn`; Rust = `lync`/kits only.
- WIP=1 vertical slices; `live`/`planned` only.

## Prioritized themes (v0.2.x)

| Priority | Theme | Feature ids | Notes |
|----------|-------|-------------|-------|
| **1** | Backend honesty (AOT ↔ native) | **F-LANG-01** (next WIP) | Fail closed, no silent crash/bridge lies |
| **2** | Surface & ergonomics / diagnostics | **F-LANG-02** | Inference, sugar, line:col deepen |
| 3 | Wire deepen | F-WIRE follow-ons | INTENT fleets, versioning, presence |
| 4 | Trust spine | #460 path | PQC stubs → verify_gate-native |
| 5 | QPU door → evidence | #459 path | One live vendor path; no fake CI |
| 6 | Perf / agent throughput | #49 KPIs | Compact IR, fuel, measured benches |

## First vertical — F-LANG-01 (named AC)

**Appetite:** one honest AOT/native gap closed end-to-end.

**AC (all required to flip `live`):**

1. **Recursion AOT:** `corpus/native_rec.lyn` either (a) `--build` + run matches `--native` stdout, or (b) `--build` **fails closed** with a clear `E###` / compile error — never “built” then SIGSEGV.
2. **Control-flow honesty:** `for` / explicit `return` stay fail-closed on AOT (already) *and* the same cases on `--native` either lower or print the existing bridge notice (#40) — no silent wrong answer.
3. **Docs:** [CODEGEN.md](CODEGEN.md) AOT matrix + [README](../README.md) backend table match measured probes on the same commit.
4. **Evidence:** `features_audit.toml` row + `lyn test corpus/native_rec.lyn --parity` green; one smoke or corpus path named in the audit note.

Leftover (wider AOT surface, LLVM backend, full builtin matrix) → **new planned id**, not sticky partial on F-LANG-01.

## Second vertical — F-LANG-02 (named AC, after 01)

**Appetite:** agent-author pain on one diagnose/ergonomics slice.

**AC (draft — finalize when WIP opens):**

1. One named diagnose improvement (line:col or hint) with corpus expect-fail + `--diagnose` JSON stable.
2. Or one inference/sugar win with `lyn check` + compact fmt round-trip evidence.
3. Docs in [DENSE_SYNTAX.md](DENSE_SYNTAX.md) / [ERRORS.md](ERRORS.md) + audit row.

## Non-goals this week

- Re-opening carved `later` FTQC/on-chip OS.
- Filing another 200-domain inventory without a named appetite.
- Marketing “AOT ≡ native everywhere” before F-LANG-01 is `live`.
