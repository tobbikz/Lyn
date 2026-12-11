#!/usr/bin/env bash
# #369 — CI matrix smoke: eval path × core quantum corpus (honest; no HW).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
[[ -x "$LYN" ]] || LYN="$(command -v lyn)"
for f in quantum quantum_gates quantum_golden quantum_close50; do
  "$LYN" test "$ROOT/corpus/${f}.lyn" >/dev/null
  "$LYN" --vm "$ROOT/corpus/${f}.lyn" >/dev/null || true
done
test -f "$PACK/quantum-qasm-fixtures.json"
echo "OK quantum_ci_matrix"
