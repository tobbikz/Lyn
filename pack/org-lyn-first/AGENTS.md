# Lyn-first (org template)

1. Inter-agent / machine control = compact `lyn_intent` / `lyn_ir` via `lyn harness` / `lyn llm-gate check`.
2. Markdown and prose are **not** wire (E540).
3. Prefer `.lyn` for app/agent logic; foreign power via kits (`py_call`, `c_eval`, `sql_eval`, …) as TAINTED until `verify_gate`.
4. Drop-in gate pack: `pack/llm-gate/` (or regenerate with `./scripts/llm_gate_pack.sh`).
5. Humans may speak NL in chat; machine↔machine stays Lyn.
