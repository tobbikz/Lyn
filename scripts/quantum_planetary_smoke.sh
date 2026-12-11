#!/usr/bin/env bash
# F-PL-30 / F-QU-* — quantum domain evidence.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
if [[ -x "$ROOT/target/debug/lyn" ]]; then
  LYN="${LYN:-$ROOT/target/debug/lyn}"
elif command -v lyn >/dev/null 2>&1; then
  LYN="${LYN:-$(command -v lyn)}"
else
  echo "E: lyn binary missing" >&2
  exit 1
fi
for f in quantum quantum_gates quantum_golden quantum_q1b quantum_bell quantum_dj quantum_grover quantum_qft quantum_agent quantum_bitflip quantum_kits quantum_noise quantum_qasm quantum_cloud quantum_ops2 quantum_compile quantum_ir quantum_batch3 quantum_shor9 quantum_batch3b quantum_close50 quantum_close50b pqc_roundtrip; do
  out=$("$LYN" "$VAULT/corpus/${f}.lyn")
  echo "$out" | grep -qi "${f} ok\|quantum ok"
  "$LYN" test "$VAULT/corpus/${f}.lyn" >/dev/null
done
"$LYN" test "$VAULT/corpus/quantum_cap_bad.lyn" >/dev/null
"$LYN" test "$VAULT/corpus/quantum_quota_bad.lyn" >/dev/null
"$LYN" --vm "$VAULT/corpus/quantum_q1b.lyn" | grep -qi 'quantum_q1b ok'
"$LYN" --native "$VAULT/corpus/quantum_gates.lyn" | grep -qi 'quantum_gates ok'
"$LYN" quantum status | grep -qi '"backend":"sim"'
"$LYN" quantum dump "$VAULT/corpus/quantum.lyn" | grep -qi '"amps"'
"$LYN" --grammar gbnf-quantum | grep -qi 'qalloc'
"$LYN" quantum kits | grep -qi 'TAINTED'
"$LYN" quantum doctor | grep -qi '"ok":true'
"$LYN" quantum helpers | grep -qi 'qalloc'
"$LYN" test "$VAULT/corpus/quantum_coupling_bad.lyn" >/dev/null
"$LYN" test "$VAULT/corpus/quantum_fuzz_bad.lyn" >/dev/null
"$LYN" test "$VAULT/corpus/quantum_break_bad.lyn" >/dev/null
"$LYN" layered-ir "$VAULT/corpus/quantum_ir.lyn" | grep -qi 'lyn.quantum'
python3 - <<PY
import json
from pathlib import Path
g=json.loads(Path("$PACK/quantum-golden.json").read_text())
assert g["lyn_quantum_golden"]==1 and len(g["vectors"])>=3
print("golden_pack_ok")
PY
test -f "$VAULT/docs/SECURITY_QUANTUM.md"
test -f "$VAULT/docs/QUANTUM_OPERATORS.md"
test -f "$PACK/quantum-qasm-fixtures.json"
"$ROOT/scripts/quantum_ci_matrix.sh"
echo "OK quantum_planetary_smoke"
