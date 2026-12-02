# Epistemic types (F-HF-01)

Type wrappers that track trust. Unifies **F-NS-02** (tags) and **F-PH-09** (TAINTED barrier).

| Dense | Verbose | Meaning |
|-------|---------|---------|
| `V[T]` | `Verified[T]` | Trusted / gate-cleared |
| `Inf[T]` | `Inferred[T]` / `Assumed[T]` | Model/heuristic (no `p` yet) |
| `Tn[T]` | `Tainted[T]` | Untrusted / foreign / quarantine |

## Lattice (assignability)

`Verified ⊑ Inferred ⊑ Tainted` — a **cleaner** value may flow into a dirtier slot; never the reverse without an explicit gate.

## Builtins

| Builtin | Type sketch |
|---------|-------------|
| `verified(x)` | `T → Verified[T]` |
| `infer(x)` / `assume(x)` | `T → Inferred[T]` |
| `taint(x)` | `T → Tainted[T]` |
| `epi_unwrap(x)` | `Epi[T] → T` |
| `verify_gate(x)` | `Inferred\|Tainted[T] → Verified[T]` (explicit Lyn gate; F-HF-25 lite) |

Corpus: `corpus/epistemic.lyn`. Lineage stamps: [PROVENANCE.md](PROVENANCE.md) (F-AG-09). Gaps: `INFERRED(p)` probability, auto-taint of FFI (F-HF-25 full).
