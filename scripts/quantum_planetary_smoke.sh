#!/usr/bin/env bash
# F-PL-30 — H11 quantum domain evidence (+ Q1 gates / golden / E545).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -x "$ROOT/target/debug/lyn" ]]; then
  LYN="${LYN:-$ROOT/target/debug/lyn}"
elif command -v lyn >/dev/null 2>&1; then
  LYN="${LYN:-$(command -v lyn)}"
else
  echo "E: lyn binary missing" >&2
  exit 1
fi
out=$("$LYN" "$ROOT/corpus/quantum.lyn")
echo "$out" | grep -qi 'quantum ok'
out2=$("$LYN" "$ROOT/corpus/quantum_gates.lyn")
echo "$out2" | grep -qi 'quantum_gates ok'
out3=$("$LYN" "$ROOT/corpus/quantum_golden.lyn")
echo "$out3" | grep -qi 'quantum_golden ok'
"$LYN" test "$ROOT/corpus/quantum.lyn" >/dev/null
"$LYN" test "$ROOT/corpus/quantum_gates.lyn" >/dev/null
"$LYN" test "$ROOT/corpus/quantum_golden.lyn" >/dev/null
"$LYN" test "$ROOT/corpus/quantum_cap_bad.lyn" >/dev/null
"$LYN" --vm "$ROOT/corpus/quantum_gates.lyn" | grep -qi 'quantum_gates ok'
"$LYN" --native "$ROOT/corpus/quantum.lyn" | grep -qi 'quantum ok'
echo "OK quantum_planetary_smoke"
