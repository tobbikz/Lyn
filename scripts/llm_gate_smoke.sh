#!/usr/bin/env bash
# F-PL-13 — H9 LLM-agnostic gate smoke (no Cursor / no vendor SDK).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi

echo "== llm-gate pack =="
"$LYN" llm-gate pack | grep -q '"vendor":"none"'

echo "== prompt + gbnf + schema =="
"$LYN" llm-gate prompt | grep -qi 'lyn wire'
"$LYN" llm-gate gbnf | grep -q 'li-key'
"$LYN" llm-gate schema | grep -q 'lyn_intent_compact'

echo "== check accept / reject =="
echo '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}' | "$LYN" llm-gate check - | grep -q 'chat.ping'
if echo 'Sure, here is 15' | "$LYN" llm-gate check - 2>/dev/null; then
  echo "E: prose accepted" >&2
  exit 1
fi

"$LYN" llm-gate smoke

echo "== openai-check CLI =="
OA='{"choices":[{"message":{"role":"assistant","content":"{\"li\":1,\"k\":\"chat.ping\",\"c\":1,\"r\":\"I\",\"b\":\"{}\",\"f\":8}"}}]}'
echo "$OA" | "$LYN" llm-gate openai-check - | grep -q chat.ping

echo "OK llm_gate_smoke"
