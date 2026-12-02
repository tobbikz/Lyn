# Industrial 100% — technical maturity (AI systems language)

**Not** “become ISO C++ / STL”. **Yes** Stroustrup discipline × universal systems language for AI/AGI.

```mermaid
flowchart TB
  AI[AI_first_100 CLOSED] --> Ind[INDUSTRIAL_100]
  Crafts[Brain crafts as gates] --> Ind
  Ind -->|"industrial_pct 100"| Zap[Zap migration unlocked]
```

## Status

**CLOSED** — `./scripts/lyn-eval.sh` → `industrial_pct: 100`.  
Zap migration is **unlocked** (P2 dogfood).

| Pillar | Meaning | Gate |
|--------|---------|------|
| **I1** Harness | Single eval command | `scripts/lyn-eval.sh` exit 0 |
| **I2** Parity | corpus run≡vm≡native (documented subsets) | `agent_contract` + eval matrix |
| **I3** Errors | E### catalog + diagnose goldens | [ERRORS.md](ERRORS.md) + tests |
| **I4** IR compat | `lyn_ir` policy + format regressions | [adr/0001-ir-schema.md](adr/0001-ir-schema.md) |
| **I5** Host kits | effect → builtins → smoke | [HOST_KITS.md](HOST_KITS.md) |
| **I6** Craft absorption | Brain crafts → Lyn gates | table below |
| **I7** Spec ↔ gates | shipped features in corpus | [spec-v0.md](spec-v0.md) ∩ `corpus/` |

## Crafts → code (Brain)

| Craft | Lyn artifact |
|-------|----------------|
| harness-eval | `scripts/lyn-eval.sh` |
| agent-correction-tree | IR/format bugs → regression tests first |
| continuous-improvement-law | new feature = corpus + gate same change |
| always-update-docs | PROGRESS / this file updated with gates |
| evidence-inventory | no feature without test; eval fails on drift |
| token-hygiene | diagnose: code + hint, dense |
| adr-standards | `docs/adr/*` |
| craft-standards | Mermaid in this doc |

**N/A (not absorbed):** Airflow/ETL/BI/dashboard crafts — data-platform only.

## Anti-goals

- Full C++ feature parity / STL
- Migrating Zap before `industrial_pct: 100`
- QPU, generational GC, macros as blockers

## Command

```bash
./scripts/lyn-eval.sh
```
