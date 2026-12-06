#!/usr/bin/env bash
# F-PL-28 — H9 wild runtime: real local LLM (Ollama) → Lyn wire → llm-gate check.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
OLLAMA_HOST="${OLLAMA_HOST:-http://127.0.0.1:11434}"

command -v curl >/dev/null
curl -sf "$OLLAMA_HOST/api/tags" >/dev/null

MODEL="${LYN_OLLAMA_MODEL:-}"
if [[ -z "$MODEL" ]]; then
  MODEL=$(curl -sf "$OLLAMA_HOST/api/tags" | python3 -c "import sys,json; ms=json.load(sys.stdin).get('models') or []; print(ms[0]['name'] if ms else '')")
fi
[[ -n "$MODEL" ]] || { echo "E: no ollama model (set LYN_OLLAMA_MODEL)" >&2; exit 1; }

SYS=$("$LYN" llm-gate prompt)
echo "== ollama chat model=$MODEL =="

PAYLOAD=$(MODEL="$MODEL" SYS="$SYS" python3 - <<'PY'
import json, os
print(json.dumps({
  "model": os.environ["MODEL"],
  "messages": [
    {"role": "system", "content": os.environ["SYS"]},
    {"role": "user", "content": "Emit a chat.ping lyn_intent compact JSON now. Output ONLY the JSON object."},
  ],
  "stream": False,
  "think": False,
  "options": {"num_predict": 96, "temperature": 0},
}))
PY
)

RESP=$(curl -sf "$OLLAMA_HOST/api/chat" -d "$PAYLOAD")
CONTENT=$(echo "$RESP" | python3 -c "import sys,json; print(json.load(sys.stdin)['message']['content'])")
echo "model_out=$CONTENT"
echo "$CONTENT" | "$LYN" llm-gate check - | tee /tmp/lyn_ollama_gated.json | grep -qE 'chat.ping|"k"'
echo "OK llm_gate_ollama_smoke"
