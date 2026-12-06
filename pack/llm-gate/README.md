# Lyn LLM gate pack (vendor = none)

Drop into **any** LLM harness (local GGUF, cloud API, agent runtime):

1. Put `SYSTEM.md` in the system prompt (or prepend).
2. Optionally constrain decode with `intent.gbnf` or `intent.schema.json`.
3. Gate model output: `lyn llm-gate check -` or `lyn llm-gate openai-check -`.

Not tied to Cursor / OpenAI / Anthropic SDKs. Regenerate with:

```bash
./scripts/llm_gate_pack.sh [out-dir]
```
