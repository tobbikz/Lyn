# ¿En qué % vamos?

## Barras

| Escala | Estimación | Qué mide |
|--------|------------|----------|
| **AI-first language** | **100% CLOSED** | [AI_FIRST_100.md](AI_FIRST_100.md) · `agent_contract` |
| **Industrial (técnico)** | **100% CLOSED** | [INDUSTRIAL_100.md](INDUSTRIAL_100.md) · `./scripts/lyn-eval.sh` |
| **MVP v0 / Language v1** | **~100%** | STAGES |
| **Language era `v0.2.0`** | **packaged** | Inventory closed · honest README matrix |
| **Language verticals `v0.3.0`** | **packaged** | **F-LANG-01/02** live · next **F-LANG-03** themes ([NEXT_LANGUAGE.md](NEXT_LANGUAGE.md)) |
| **Substrate `v1.0.0`** | **tagged** | Language + law + run + wire + kits packaged; H9–H12 universal default still open ([VISION.md](VISION.md)) |
| **Zap migration** | **DOGFOOD GREEN** | `cargo test -p lyn --test zap_app` (9 ok); Studio kit on Lyn |
| **AGI / AI-compute features** | **CLOSED** | catalog `planned` = 0; F-ML-24 Vulkan compute live (wgpu/RADV) |
| **Spectrum E2E** | **CLOSED** | `spectrum-e2e` + stretch port-tooling + F-TL-08…22 — [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) |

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
lyn ~/Projects/zap/app/main.lyn
./scripts/lyn-eval.sh
cargo test -p lyn --test memory_abi_ub
```

