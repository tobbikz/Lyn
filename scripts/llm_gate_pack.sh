#!/usr/bin/env bash
# F-PL-26 — materialize a vendor-neutral llm-gate pack (wild adoption scaffold).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
OUT="${1:-$PACK/llm-gate}"
mkdir -p "$OUT"
"$LYN" llm-gate prompt >"$OUT/SYSTEM.md"
"$LYN" llm-gate gbnf >"$OUT/intent.gbnf"
"$LYN" llm-gate schema >"$OUT/intent.schema.json"
"$LYN" llm-gate pack >"$OUT/pack.json"
cat >"$OUT/README.md" <<'EOF'
# Lyn LLM gate pack (vendor = none)

Drop into **any** LLM harness (local GGUF, cloud API, agent runtime):

1. Put `SYSTEM.md` in the system prompt (or prepend).
2. Optionally constrain decode with `intent.gbnf` or `intent.schema.json`.
3. Gate model output: `lyn llm-gate check -` or `lyn llm-gate openai-check -`.

Not tied to Cursor / OpenAI / Anthropic SDKs. Regenerate with:

```bash
./scripts/llm_gate_pack.sh [out-dir]
```
EOF
# smoke: pack files exist + check still works
test -s "$OUT/SYSTEM.md"
test -s "$OUT/intent.gbnf"
test -s "$OUT/intent.schema.json"
grep -q '"vendor":"none"' "$OUT/pack.json"
echo '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}' | "$LYN" llm-gate check - | grep -q chat.ping
echo "OK llm_gate_pack → $OUT"
