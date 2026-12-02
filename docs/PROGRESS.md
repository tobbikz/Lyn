# ¿En qué % vamos?

## Barras

| Escala | Estimación | Qué mide |
|--------|------------|----------|
| **AI-first language** | **100% CLOSED** | [AI_FIRST_100.md](AI_FIRST_100.md) · `agent_contract` |
| **Industrial (técnico)** | **100% CLOSED** | [INDUSTRIAL_100.md](INDUSTRIAL_100.md) · `./scripts/lyn-eval.sh` |
| **MVP v0 / Language v1** | **~100%** | STAGES |
| **Zap migration** | **UNLOCKED** | P2 — dogfood Studio on Lyn |
| **AGI / AI-compute features** | **OPEN** | [FEATURES.md](FEATURES.md) — most `planned`; tooling/agent core mostly `live`/`partial` |
| **Spectrum E2E** | **planned** | bar `spectrum-e2e` + stretch `spectrum-port-tooling` — [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) (INTENT + port/pkg/trace/GBNF planned) |

## Norte

1. ~~AI-first 100%~~ CLOSED  
2. ~~Industrial 100%~~ CLOSED (`lyn-eval`)  
3. **Dense surface** — [DENSE_SYNTAX.md](DENSE_SYNTAX.md) + [DENSE_CUTOVER.md](DENSE_CUTOVER.md); Zap dense-ported  
4. **Kit contract** — ADR [0004](adr/0004-kit-layering.md) + [0005](adr/0005-host-kit-contract.md); `HostCall` / packages  
5. **Zap migration** — continue product dogfood; friction → UB/ADR + test  

6. **Standards pressure** — MEMORY/ABI/UB; **E502** live; packs [STDLIB_PACKS.md](STDLIB_PACKS.md); agent loop  

7. **FEATURES one-by-one** — [FEATURES.md](FEATURES.md) · ADR [0007](adr/0007-agi-feature-program.md)  
   - ~~…~~ · ~~F-PH-06~~ · ~~F-NS-05 TaskContract~~ live · next: spectrum AC goldens / partials  
   - Later: **`spectrum-e2e`** core (INTENT + AC1–11) · stretch F-TL-08…14 / F-HF-25 ([WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md))  


```bash
# toolchain once:
cargo install --path crates/lync --root ~/.local --force
# language (thin):
lyn examples/hello.lyn
# Zap product (registers Studio kit):
cargo run -p zap -- apps/zap/main.lyn
./scripts/lyn-eval.sh
cargo test -p lyn --test memory_abi_ub
```

