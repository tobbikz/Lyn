#!/usr/bin/env bash
# F-PL-36 — drop-in harness: stub model to lyn llm-gate check.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
LYN=${LYN:-$ROOT/target/debug/lyn}
HERE=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "== harness accept =="
python3 "$HERE/model_stub.py" <<<"system: wire only" >"$TMP/out.json"
"$LYN" llm-gate check "$TMP/out.json" | grep -q chat.ping

echo "== harness reject =="
LYN_STUB_PROSE=1 python3 "$HERE/model_stub.py" <<<"system: wire only" >"$TMP/prose.txt"
set +e
err=$("$LYN" llm-gate check "$TMP/prose.txt" 2>&1)
rc=$?
set -e
test "$rc" -ne 0
echo "$err" | grep -q E540

echo "OK llm_gate_harness vendor=none"
