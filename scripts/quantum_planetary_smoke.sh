#!/usr/bin/env bash
# F-PL-30 / F-QU-* — quantum domain evidence.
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
for f in quantum quantum_gates quantum_golden quantum_q1b quantum_bell quantum_dj quantum_grover quantum_qft quantum_agent quantum_bitflip quantum_kits quantum_noise quantum_qasm quantum_cloud quantum_ops2; do
  out=$("$LYN" "$ROOT/corpus/${f}.lyn")
  echo "$out" | grep -qi "${f} ok\|quantum ok"
  "$LYN" test "$ROOT/corpus/${f}.lyn" >/dev/null
done
"$LYN" test "$ROOT/corpus/quantum_cap_bad.lyn" >/dev/null
"$LYN" test "$ROOT/corpus/quantum_quota_bad.lyn" >/dev/null
"$LYN" --vm "$ROOT/corpus/quantum_q1b.lyn" | grep -qi 'quantum_q1b ok'
"$LYN" --native "$ROOT/corpus/quantum_gates.lyn" | grep -qi 'quantum_gates ok'
"$LYN" quantum status | grep -qi '"backend":"sim"'
"$LYN" quantum dump "$ROOT/corpus/quantum.lyn" | grep -qi '"amps"'
"$LYN" --grammar gbnf-quantum | grep -qi 'qalloc'
"$LYN" quantum kits | grep -qi 'TAINTED'
"$LYN" quantum doctor | grep -qi '"ok":true'
"$LYN" test "$ROOT/corpus/quantum_coupling_bad.lyn" >/dev/null
echo "OK quantum_planetary_smoke"
