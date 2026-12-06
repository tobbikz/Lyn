# LLM wire gate (F-PL-13) — H9 product, vendor-neutral

**H9 is not “integrate Cursor.”** It is a **portable gate any LLM harness** can use: local models, cloud APIs, agents, robots — as long as they emit JSON (or constrained-decode GBNF).

Cursor rules/skills are *one consumer*. The product surface is Lyn:

```bash
lyn llm-gate prompt     # system fragment (wire-only outbox)
lyn llm-gate gbnf       # constrained-decode grammar (llama.cpp, …)
lyn llm-gate schema     # JSON Schema for response_format / tools adapters
lyn llm-gate check -    # same gate as `lyn harness` (E540 on markdown)
lyn llm-gate openai-check -  # extract choices[0].message.content then gate (F-PL-16)
lyn llm-gate pack       # machine-readable: vendor=none
./scripts/llm_gate_smoke.sh
./scripts/llm_gate_openai_smoke.sh   # HTTP adapter — OpenAI *shape*, no OpenAI account
./scripts/llm_gate_pack.sh           # F-PL-26 → pack/llm-gate/ (drop into any harness)
./scripts/llm_gate_ollama_smoke.sh   # F-PL-28 — real local LLM (Ollama) → gate
./scripts/planetary_lite_smoke.sh    # CI band (no Docker/Firefox/Ollama/Postgres)
./scripts/wire_metrics_smoke.sh      # F-PL-32 — accept/reject/E540 bytes JSON
./scripts/wire_fuzz_smoke.sh         # F-PL-34 — near-miss / prose fuzz → E540
./pack/llm-gate-harness/run.sh       # F-PL-36 — non-Cursor drop-in harness
./scripts/llm_gate_openai_env_smoke.sh  # F-PL-41 — OpenAI envelope shape (no API key)
```

| Piece | Role |
|-------|------|
| Prompt | Tells the model: outbox = compact `lyn_intent` only |
| GBNF | Constrained decode so illegal prose is hard |
| Schema | Drop into OpenAI-style `response_format` / tool args without Lyn knowing the vendor |
| Check | Runtime reject markdown (F-TL-15) |
| openai-check / HTTP adapter | Same law for stacks that wrap replies as chat.completion JSON |

**Not required:** Cursor, Claude Code, OpenAI, Anthropic SDKs or API keys.  
**Required:** something that can produce a JSON object (or OpenAI-shaped envelope) and hit the gate.

See [HARNESS.md](HARNESS.md) · [PLANETARY.md](PLANETARY.md).
