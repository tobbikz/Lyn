#!/usr/bin/env bash
# F-PL-30 — quantum domain evidence (Q0–Q1b).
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
for f in quantum quantum_gates quantum_golden quantum_q1b quantum_bell quantum_dj quantum_grover quantum_qft; do
  out=$("$LYN" "$ROOT/corpus/${f}.lyn")
  echo "$out" | grep -qi "${f} ok\|quantum ok"
  "$LYN" test "$ROOT/corpus/${f}.lyn" >/dev/null
done
"$LYN" test "$ROOT/corpus/quantum_cap_bad.lyn" >/dev/null
"$LYN" test "$ROOT/corpus/quantum_quota_bad.lyn" >/dev/null
"$LYN" --vm "$ROOT/corpus/quantum_q1b.lyn" | grep -qi 'quantum_q1b ok'
"$LYN" --native "$ROOT/corpus/quantum.lyn" | grep -qi 'quantum ok'
echo "OK quantum_planetary_smoke"
