# LLM wire gate (F-PL-13) — H9 product, vendor-neutral

**H9 is not “integrate Cursor.”** It is a **portable gate any LLM harness** can use: local models, cloud APIs, agents, robots — as long as they emit JSON (or constrained-decode GBNF).

Cursor rules/skills are *one consumer*. The product surface is Lyn:

```bash
lyn llm-gate prompt     # system fragment (wire-only outbox)
lyn llm-gate gbnf       # constrained-decode grammar (llama.cpp, …)
lyn llm-gate schema     # JSON Schema for response_format / tools adapters
lyn llm-gate check -    # same gate as `lyn harness` (E540 on markdown)
lyn llm-gate pack       # machine-readable: vendor=none
./scripts/llm_gate_smoke.sh
```

| Piece | Role |
|-------|------|
| Prompt | Tells the model: outbox = compact `lyn_intent` only |
| GBNF | Constrained decode so illegal prose is hard |
| Schema | Drop into OpenAI-style `response_format` / tool args without Lyn knowing the vendor |
| Check | Runtime reject markdown (F-TL-15) |

**Not required:** Cursor, Claude Code, OpenAI, Anthropic SDKs.  
**Required:** something that can produce a JSON object and optionally call `lyn llm-gate check`.

See [HARNESS.md](HARNESS.md) · [PLANETARY.md](PLANETARY.md).
