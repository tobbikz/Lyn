#!/usr/bin/env bash
# F-PL-30 — H11 quantum domain evidence.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
out=$("$LYN" "$ROOT/corpus/quantum.lyn")
echo "$out" | grep -qi 'quantum ok'
echo "OK quantum_planetary_smoke"
