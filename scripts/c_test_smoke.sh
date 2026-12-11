#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
OUT="${TMPDIR:-/tmp}/lyn_ctest_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "runtime/asm/lyn_cli_min_${suf}.S" -o "$OUT/lyn-c"
LYN_ROOT="$ROOT" "$OUT/lyn-c" test | tee "$OUT/out.txt"
grep -q 'failed=0' "$OUT/out.txt"
echo "OK c_test_smoke"
