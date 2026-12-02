# ADR 0007 — AGI / AI-compute feature program

## Status

Accepted

## Context

Lyn’s closed bars ([AI_FIRST_100.md](../AI_FIRST_100.md), [INDUSTRIAL_100.md](../INDUSTRIAL_100.md)) cover the **agent author loop** (IR, diagnose, dense, kits). They do **not** mean tensors, autodiff, accelerators, probabilistic programming, inter-agent memory, or multi-agent “physics” exist.

ADR [0006](0006-stats-ml-kits.md) forbade grammar growth for NN layers. That still holds for **trainer/layer sugar**. It does **not** block first-class **tensor types**, **precision**, **shape checking**, or **compiler autodiff** as kernel features once they have corpus + parity — ops that need GPU/Python still ship as kits/backends.

The human asked to encode the full Mojo/Julia-shaped + AI-as-author + nervous-system + multi-agent-physics wishlist as **trackable features** and close them one-by-one.

## Decision

1. **SSOT catalog:** [FEATURES.md](../FEATURES.md) — every wishlist item gets a stable id (`F-ML-*`, `F-TL-*`, `F-AG-*`, `F-NS-*`, `F-PH-*`) and status `live` | `partial` | `planned`.
2. **Dual representation locked:** dense/verbose source ↔ canonical `lyn_ir` JSON AST. Inter-agent default wire = IR + diagnose JSON (not free prose).
3. **Kernel vs kit:**
   - **Kernel:** types (incl. future tensors/precisions), effects/capabilities, check, IR, autodiff transforms, contracts, epistemic/capability types when they need static proof.
   - **Kits/backends:** GPU/TPU/NPU runtimes, Python/C++ FFI, heavy ML frameworks, stream device drivers.
4. **Honesty:** never mark `live` without corpus/test evidence named on the feature row. Dogfood Zap ≠ F-ML Done.
5. **Close order:** follow FEATURES “first wave” unless the human names a different id.  
6. **Two layers:** hard frame (F-HF / F-TR / F-ML types) before experimental F-XC (latent graft, dreams, MERGE_MINDS, …).

## Consequences

- [STATS_ML.md](../STATS_ML.md) and ADR 0006 remain for kit discovery stubs; tensor/autodiff work tracks under F-ML-01… in FEATURES.
- [POST_V1_BACKLOG.md](../POST_V1_BACKLOG.md) / [PROGRESS.md](../PROGRESS.md) point at FEATURES as the open program.
- Claiming “Lyn is Mojo/Julia-complete” without named feature ids + evidence is a goalpost violation.
