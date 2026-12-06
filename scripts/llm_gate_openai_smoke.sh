#!/usr/bin/env bash
# F-PL-16 — OpenAI-shaped HTTP adapter smoke (no vendor SDK / no API key).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
PORT="${LYN_OA_PORT:-18780}"
trap 'kill ${PID:-} 2>/dev/null || true' EXIT

export LYN
python3 "$ROOT/scripts/llm_gate_openai_adapter.py" >/tmp/lyn_oa_adapter.log 2>&1 &
PID=$!
for _ in $(seq 1 50); do
  if curl -sf "http://127.0.0.1:${PORT}/healthz" >/dev/null; then
    break
  fi
  sleep 0.05
done

echo "== health + pack =="
curl -sf "http://127.0.0.1:${PORT}/healthz" | grep -q '"vendor": "none"\|"vendor":"none"'
curl -sf "http://127.0.0.1:${PORT}/v1/lyn/pack" | grep -q F-PL-13

echo "== openai-check via HTTP (accept) =="
BODY='{"choices":[{"message":{"role":"assistant","content":"{\"li\":1,\"k\":\"chat.ping\",\"c\":1,\"r\":\"I\",\"b\":\"{}\",\"f\":8}"}}]}'
curl -sf -X POST "http://127.0.0.1:${PORT}/v1/wire/check" -H 'Content-Type: application/json' -d "$BODY" | tee /tmp/lyn_oa_ok.json | grep -q '"ok": 1\|"ok":1'

echo "== openai-check via HTTP (reject prose) =="
BAD='{"choices":[{"message":{"role":"assistant","content":"Sure, here is 15"}}]}'
code=$(curl -s -o /tmp/lyn_oa_bad.json -w '%{http_code}' -X POST "http://127.0.0.1:${PORT}/v1/wire/check" -H 'Content-Type: application/json' -d "$BAD")
test "$code" = "400"
grep -q E540 /tmp/lyn_oa_bad.json

echo "== CLI openai-check =="
echo "$BODY" | "$LYN" llm-gate openai-check - | grep -q chat.ping

echo "OK llm_gate_openai_smoke"
