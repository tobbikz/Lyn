# Stats + ML kits (v0)

**Deep learning and statistical models are first-class Lyn domains** — via **kits**, not grammar. See ADR [0006](adr/0006-stats-ml-kits.md) · [HOST_KITS.md](HOST_KITS.md) · [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md).

## Status (honest)

| Piece | Status |
|-------|--------|
| Effects `stats` / `ml` | **live** in the checker |
| Builtins `stats_available` / `ml_available` | **offline stub** — always `false` until a host kit registers real backends |
| Training / inference / GPU / serving | **not** in this pass — future host/backends |
| First-class tensor **types** / shapes / autodiff | **live** (CPU) — F-ML-01…03; [TENSORS.md](TENSORS.md) · [AUTODIFF.md](AUTODIFF.md); ADR [0007](adr/0007-agi-feature-program.md) |
| Layer/trainer **syntax sugar** | **forbidden** — grow the kit / packages |

## Effects

```
fn demo() -> Unit ! io, stats, ml { … }
```

| Effect | Pay for | Typical builtins (v0) |
|--------|---------|------------------------|
| `stats` | Statistical summaries / classical models host | `stats_available` |
| `ml` | Deep learning / neural host | `ml_available` |

## Builtins (v0 stub)

```
stats_available() -> Bool ! stats
ml_available() -> Bool ! ml
```

Offline smoke: [corpus/stats_ml_stub.lyn](../corpus/stats_ml_stub.lyn). When a real kit registers, availability flips true and additional `stats_*` / `ml_*` HostCalls appear (same contract as Zap Studio).

## Roadmap (not Done)

1. Pure Lyn helpers (mean/var on lists) in `std/` when list APIs are enough  
2. Host kit: load classical models / run inference  
3. Host kit: DL runtime bridge (ONNX/etc.) — never bake a second PyTorch into `lync`  
4. Agent diagnose hints for missing kit registration  

Bar id: `stats-ml-kit-contract` (docs + stub). **Not** `ml-runtime-1:1`.
