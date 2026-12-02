# Agent standards loop (Lyn’s “decades of committee”)

Lyn is for AI/AGI. **Agents are the primary pressure** on the standard — not waiting for millions of humans.

```mermaid
flowchart LR
  Read[Read MEMORY/ABI/UB] --> Critique[Agent critique]
  Critique --> Test[Add failing test]
  Test --> Fix[Cheapest permanent fix]
  Fix --> Eval[lyn-eval + agent_contract]
  Eval --> Doc[Update MEMORY/ABI/UB]
  Doc --> Read
```

## How you (human) + agent work

1. Agent reads [MEMORY_MODEL.md](MEMORY_MODEL.md), [ABI.md](ABI.md), [UB.md](UB.md).  
2. Agent proposes **one** contradiction (eval vs vm vs native, or missing rule).  
3. Ship: test that fails or locks the rule → fix (correction-tree) → docs.  
4. Repeat. Thousands of iterations = Lyn’s design/standards “decades”, compressed.

## Not a substitute for

- Real dogfood (Zap, other apps)  
- Multiple independent implementations later  
- Formal opsem (future)

## Session template (paste to agent)

```text
Lyn standards pass:
1) Diff MEMORY_MODEL / ABI / UB vs host.rs + eval/vm/native
2) Pick the worst eval≠native or undocumented UB
3) Add test + fix or document as explicit gap in UB.md
4) Run ./scripts/lyn-eval.sh
```

Inter-agent wire (future): exchange `lyn_ir` envelopes + diagnose JSON, not free prose — see VISION.
