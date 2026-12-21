#!/usr/bin/env bash
# Benchmarks of the Lyn language: programs are .lyn (tests/bench), compiled with --aot.
# Prints the median wall time. Usage: scripts/bench.sh [runs]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export LYN_ROOT="${LYN_ROOT:-$ROOT}"
LYN="${LYN:-$ROOT/target/debug/lyn}"; N="${1:-5}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
for f in "$ROOT"/tests/bench/*.lyn; do
  b="$(basename "$f" .lyn)"
  "$LYN" --aot "$f" -o "$T/$b" >/dev/null 2>&1 || { echo "E: $b does not compile with --aot" >&2; exit 1; }
  ms="$(for _ in $(seq "$N"); do s=$(date +%s%N); "$T/$b" >/dev/null; e=$(date +%s%N); echo $(((e-s)/1000000)); done | sort -n | sed -n "$(((N+1)/2))p")"
  printf '%-10s %6s ms\n' "$b" "$ms"
done
