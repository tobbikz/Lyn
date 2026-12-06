# llm-gate harness example (F-PL-36) — non-Cursor drop-in

Minimal **vendor-neutral** harness: any process that can spawn a subprocess or HTTP-call a gate can Lyn-first without Cursor.

## Layout

| File | Role |
|------|------|
| `run.sh` | Prompt → model stub → `lyn llm-gate check` |
| `model_stub.py` | Stand-in for Ollama/OpenAI/local — emits compact intent |
| `SYSTEM.md` | Symlink/copy of `pack/llm-gate/SYSTEM.md` (or regenerate) |

## Run

```bash
# from repo root
./pack/llm-gate-harness/run.sh
```

## Plug a real model

Replace `model_stub.py` with:

1. Ollama `/api/chat` (see `scripts/llm_gate_ollama_smoke.sh`)
2. Any OpenAI-shaped HTTP → `lyn llm-gate openai-check -`
3. Constrained decode with `pack/llm-gate/intent.gbnf`

Law stays the same: prose outbox → E540.
