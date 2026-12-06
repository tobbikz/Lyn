#!/usr/bin/env bash
# F-PL-41 — H9 cloud-shaped path: OpenAI-envelope → openai-check (no API key; local envelope).
# Does NOT claim a major cloud product default — only that the adapter shape is ready.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"

echo "== openai envelope with Lyn content =="
printf '%s\n' '{"choices":[{"message":{"content":"{\"li\":1,\"k\":\"chat.ping\",\"c\":1,\"r\":\"I\",\"b\":\"{}\",\"f\":8}"}}]}' \
  | "$LYN" llm-gate openai-check - | grep -q chat.ping

echo "== openai envelope with prose content → E540 =="
set +e
err=$(printf '%s\n' '{"choices":[{"message":{"content":"Sure, cloud prose."}}]}' \
  | "$LYN" llm-gate openai-check - 2>&1)
rc=$?
set -e
test "$rc" -ne 0
echo "$err" | grep -q E540

echo "OK llm_gate_openai_env_smoke (shape-ready; cloud default still world)"
