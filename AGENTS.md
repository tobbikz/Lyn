# Lyn-first (agent default)

**Stack default = Lyn.** Prefer Lyn over Python / Rust / JS / prose-only for new logic in this repo.

**F-PL-00 (Rust sealed for apps):** new Zap/agent/product logic lands in `.lyn`. Rust is only for `lync`/runtime/HostCall kits — not a parallel app surface. Polyglot power = `py_call` / kits ([docs/PREFER_LYN.md](docs/PREFER_LYN.md) · [docs/POLYGLOT.md](docs/POLYGLOT.md)).

1. Write **compact** `.lyn` by default (`m/name`, soft-kw `/`, packed bodies, one item/line — [DENSE_SYNTAX.md](docs/DENSE_SYNTAX.md); `lyn --fmt --compact`). To understand without dumping a module: `lyn outline` / `lyn locate <fn>`. Spaced dense still parses. Use `lyn_ir` when editing structurally.
2. Prove with CLI logs: `lyn check`, `lyn test`, `lyn --diagnose` / `--agent`.
3. Foreign code only via HostCall/kits (`py_call`, …); treat outputs as TAINTED until `verify_gate`.
4. Do not “solve” with RAG+Cursor markdown when Lyn can express it; agent↔agent = `lyn harness` / `lyn_intent` (`.cursor/rules/lyn-wire-default.mdc`).
5. Dogfood bar: `corpus/spectrum_e2e.lyn` + [docs/WAVE_SPECTRUM_E2E.md](docs/WAVE_SPECTRUM_E2E.md) necessity spine.
6. Airflow/React/Django: prefer `af_dag_write` / framework helpers over hand-rolled foreign files ([docs/POLYGLOT_GAPS.md](docs/POLYGLOT_GAPS.md)).

Smoke:

```bash
lyn test examples/lyn_first_smoke.lyn
lyn --check examples/lyn_first_smoke.lyn
lyn --run examples/lyn_first_smoke.lyn
lyn --run examples/lyn_first_bad_pre.lyn   # expect E503
```

Prefer `lyn make` / `lyn make install` (C+asm CLI; F-ASM-13). Bootstrap: `./scripts/build_lyn_c.sh` → `target/debug/lyn`, or `./scripts/install_lyn_c.sh` → `~/.local/bin/lyn`. Language crate Rust remains until F-ASM-99.

## WIP = 1 (no partials)

Pros / harness: finish **one** vertical slice before starting the next ([eng-wip-vertical-slice] in Brain).

- Status in [FEATURES.md](docs/FEATURES.md) is only `live` or `planned` — **never park work as `partial`**.
- `live` ⇔ named AC closed + paths/tests in `features_audit.toml` + smoke green.
- Leftover scope → **new planned id** (Shape Up: fixed appetite, variable scope), not a sticky `partial` row.
- Do not open F-TL-N+1 until F-TL-N is `live` or explicitly abandoned/re-shaped.

