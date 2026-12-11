#!/usr/bin/env bash
# F-ASM-22 — lyn-c test (+ LYN_TEST_C=1 lyn test) without Rust eval.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="${TMPDIR:-/tmp}/lyn_c_test_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_cli_min.c -o "$OUT/lyn-c"
LYN_ROOT="$ROOT" "$OUT/lyn-c" test | tee "$OUT/t.txt"
grep -q 'passed=8' "$OUT/t.txt"
grep -q 'failed=0' "$OUT/t.txt"
test -f pack/c_capable_corpus.txt

LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ -x "$LYN" ]]; then
  LYN_TEST_C=1 LYN_ROOT="$ROOT" "$LYN" test | tee "$OUT/t2.txt"
  grep -q 'passed=8' "$OUT/t2.txt"
fi

echo "c_test_smoke_ok"
echo "OK c_test_smoke"
