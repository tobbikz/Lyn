# ADR 0006 — Stats and ML as generic Lyn kits

## Status

Accepted

## Context

Lyn’s north includes AI/AGI authorship and domains where **statistical models and deep learning dominate**. Baking tensors, layers, or trainers into the grammar would fight Stroustrup (*libraries ≠ core*), Hopper (portable verify-before-run), and Thompson (small composable tools). Zap must not own ML — it is a Studio dogfood app.

## Decision

1. **`stats` and `ml` are Lyn generic kit effects** (like `quantum` / `rea`), declared on functions that touch those domains.
2. **v0 surface** is discovery only: `stats_available` / `ml_available` (offline stub returns `false`). Real compute arrives as HostCall kits / backends later.
3. **No grammar growth** for NN *layer/trainer/loss sugar*. First-class tensor types, precision, shape check, and compiler autodiff are tracked under [FEATURES.md](../FEATURES.md) / ADR [0007](0007-agi-feature-program.md) — not this discovery stub. Runtime APIs stay `stats_*` / `ml_*` (+ packages).
4. **Zap is not the owner** of stats/ML. Studio may *consume* kits; it does not define the language contract.
5. Training, GPU, and model serving are **host/backends**, not `lync` core — same split as QPU vs quantum sim.

## Consequences

- Spec: [STATS_ML.md](../STATS_ML.md) · [HOST_KITS.md](../HOST_KITS.md) · [DESIGN_HOPPER_THOMPSON.md](../DESIGN_HOPPER_THOMPSON.md).
- Checker accepts `! stats` / `! ml`; thin `lyn` programs that never use them pay nothing.
- Claiming “ML Done” requires a **named** bar beyond this ADR (e.g. inference kit + corpus), not the stub alone.
