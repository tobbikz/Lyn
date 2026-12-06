# Prefer Lyn before Rust — honest bar

**Goalpost (recalibrated):** agents and app authors prefer **Lyn 100%** as the *authoring / control plane*. New `.lyn` should be **compact** by default (`m/name`, packed bodies — [DENSE_SYNTAX.md](DENSE_SYNTAX.md)); spaced dense remains valid. Rust remains the **sealed implementation** of `lync`/runtime/FFI — agents do **not** open Rust to ship Zap features or agent logic.

“Lyn before Rust, punto” ≠ rewrite Cranelift in Lyn.  
“Lyn before Rust, punto” = **no new app/agent surface in Rust**; foreign power enters as **kits** under Lyn types/effects/TAINTED gates.

## Five pillars (program)

| # | Pillar | Done when (named AC) | Id |
|---|--------|----------------------|-----|
| 1 | **Rust sealed** | Policy + audit: new Zap/agent logic is `.lyn`; Rust only kits/runtime | **F-PL-00** `live` |
| 2 | **ML real via polyglot** | Real libs via `py_call` (e.g. `statistics`); sims ≠ prod claim | **F-PL-04** `live` |
| 3 | **Wire = product** | Zap peer: `zap.sql` / `zap.bind` + inbox drain in loop | **F-WR-01** `live` |
| 4 | **Ecosystem** | `lyn kits` + [ECOSYSTEM_KITS.md](ECOSYSTEM_KITS.md) | **F-PL-02** `live` |
| 5 | **Polyglot native** | py/js/deno/sh/lua/perl + `html_eval`/`css_eval` | **F-PL-01+03** `live` |

Polyglot leftovers closed — [POLYGLOT_GAPS.md](POLYGLOT_GAPS.md). Cursor: global rule *Lyn wire if present*; repo `.cursor/rules/lyn-wire-default.mdc`.

**Near north closed at 100%:** [NEAR_NORTH.md](NEAR_NORTH.md).  
**Planetary ~96–97%:** [PLANETARY.md](PLANETARY.md) (F-PL-09…41 — UDS + OpenAI-envelope shape; cloud/H12 still world).

```bash
./scripts/prefer_lyn_selfcheck.sh
```

## Polyglot model (pillar 5 — the “loco” ask)

Lyn does **not** reimplement NumPy/Django/React.  
Lyn **is** the native surface: `py_call(module, attr, args_json)` (and later `js_call`, …) runs the real language runtime in a capped child, returns **TAINTED**, Lyn owns verify/effects/IR/wire.

```
.lyn authoring ──► HostCall kit ──► python3/node/… (RLIMIT) ──► TAINTED ──► verify_gate
```

## Verdict gate

Only after pillars 1–5 have **live** evidence may an agent say: *for app/agent work I prefer Lyn before Rust 100%*.  
Even then: toolchain Rust stays. That is not a failure of the bar.

See: [FEATURES.md](FEATURES.md) · [HARNESS.md](HARNESS.md) · [PY_LIB.md](PY_LIB.md) · [POLYGLOT.md](POLYGLOT.md) · [AGENTS.md](../AGENTS.md).
