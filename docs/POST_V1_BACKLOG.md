# Post-v1 backlog (Lyn-first)

**Norte: el lenguaje** (referente Stroustrup — [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md)). Zap y otros apps son drivers — ver [KERNEL.md](KERNEL.md).

## P0 — Agent / kernel contract — **DONE** ([AI_FIRST_100.md](AI_FIRST_100.md))

1. ~~**IR envelope**~~ — `lyn_ir` + `agent_contract`  
2. ~~**Diagnose actionable**~~ — E301/E302/E303 + hints  
3. ~~**Parity language**~~ — eval ≡ vm ≡ native on core corpus  
4. ~~**Corpus growth**~~ — Language v1 clusters in `corpus/`

## P1 — Host kits as Lyn stdlib surfaces — **mostly done**

5. ~~**TUI kit**~~ — Lyn `Buffer` + [TUI.md](TUI.md)  
6. ~~**Host ABI docs**~~ — [HOST_KITS.md](HOST_KITS.md)  
7. ~~**Fireproof apps**~~ — fetch / offline / game / web UI examples exist; deepen anytime  

## P2 — Dense surface then dogfood

8. ~~**Dense syntax**~~ — [DENSE_SYNTAX.md](DENSE_SYNTAX.md); cutover gate [DENSE_CUTOVER.md](DENSE_CUTOVER.md)  
9. **Zap Studio** — dogfood on `zap` + `zap-host` ([adr/0004](adr/0004-kit-layering.md) / [0005](adr/0005-host-kit-contract.md)); Rust Zap deprecated  
10. **Parity hosts** — web/AOT documented; clear errors ([WEB_SUBSET.md](WEB_SUBSET.md))  
11. ~~**Stdlib packs**~~ — time/RNG offline `corpus/packs_time_rng.lyn`; http still live-only ([STDLIB_PACKS.md](STDLIB_PACKS.md))  


## P2.5 — Multi-backend north (locked)

See **[MULTI_BACKEND_NORTH.md](MULTI_BACKEND_NORTH.md)** — 7 points (no Lyn→C transpile, parity backends, JIT/AOT, hot-patch, owned ABI, Cranelift→LLVM option, architecture honesty). Track progress here; do not dilute into Zap FILEMAP.

## P2.6 — Prefer Lyn before Rust (authoring)

See **[PREFER_LYN.md](PREFER_LYN.md)** · **[POLYGLOT.md](POLYGLOT.md)**.  
F-PL-00…04 + F-WR-01 **live** (`py`/`js`/`sh`/`html`/`css`, `lyn kits`, Zap wire boot, `statistics` ML path). Deepen frameworks continuously.

## P3 — Unique loop + standards pressure

12. Effects + IR edit + multi-backend + hot-patch in one agent turn  
13. **Memory / ABI / UB + agent loop** — [MEMORY_MODEL.md](MEMORY_MODEL.md), [ABI.md](ABI.md), [UB.md](UB.md), [AGENT_STANDARDS_LOOP.md](AGENT_STANDARDS_LOOP.md); `apply_fn_ir`, kit aliases `t_`/`dt_`/`s_`, nested spawn VM parity locked; next agent pass picks a new gap  
14. **Inter-agent Lyn wire** — exchange `lyn_ir` + diagnose JSON as thinking/comms (VISION); gate = `lyn harness` · REAL A→B→A: `./scripts/wire_turn.sh` (see [HARNESS.md](HARNESS.md))

## P4 — AGI / AI-compute feature program

15. **Feature catalog** — [FEATURES.md](FEATURES.md) + ADR [0007](adr/0007-agi-feature-program.md). Close ids one-by-one (first wave: `F-TL-03`, `F-TL-04`, `F-AG-04`, `F-ML-01`/`02`, …).  
    Do **not** treat AI_FIRST_100 CLOSED as “tensors/autodiff/agents-physics Done”.

Deferred (plan forever unless pulled into FEATURES): traits, GC generacional, macros, QPU, package signing, full IDE (git/lsp/dap) in `.lyn`.
