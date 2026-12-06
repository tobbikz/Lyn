# Lyn-first (agent default)

**Stack default = Lyn.** Prefer Lyn over Python / Rust / JS / prose-only for new logic in this repo.

1. Write dense `.lyn` (and `lyn_ir` when editing structurally).
2. Prove with CLI logs: `lyn check`, `lyn test`, `lyn --diagnose` / `--agent`.
3. Foreign code only via HostCall/kits; treat outputs as TAINTED until an explicit Lyn gate (when F-HF-25 lives).
4. Do not “solve” with RAG+Cursor markdown when Lyn can express it.
5. Dogfood bar: `corpus/spectrum_e2e.lyn` + [docs/WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) necessity spine.

Smoke:

```bash
lyn test examples/lyn_first_smoke.lyn
lyn --check examples/lyn_first_smoke.lyn
lyn --run examples/lyn_first_smoke.lyn
lyn --run examples/lyn_first_bad_pre.lyn   # expect E503
```

Note: if `cargo build` is broken mid-feature (e.g. `@mem` WIP), use last good `target/debug/lyn.exe`.

## WIP = 1 (no partials)

Pros / harness: finish **one** vertical slice before starting the next ([eng-wip-vertical-slice] in Brain).

- Status in [FEATURES.md](docs/FEATURES.md) is only `live` or `planned` — **never park work as `partial`**.
- `live` ⇔ named AC closed + paths/tests in `features_audit.toml` + smoke green.
- Leftover scope → **new planned id** (Shape Up: fixed appetite, variable scope), not a sticky `partial` row.
- Do not open F-TL-N+1 until F-TL-N is `live` or explicitly abandoned/re-shaped.

