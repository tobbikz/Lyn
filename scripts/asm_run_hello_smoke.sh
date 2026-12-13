#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
OUT="${TMPDIR:-/tmp}/lyn_run_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "runtime/asm/lyn_parse_hello_${suf}.S" -o "$OUT/parse"
cc -O2 "runtime/asm/lyn_check_hello_${suf}.S" -o "$OUT/check"
cc -O2 "runtime/asm/lyn_run_hello_${suf}.S" \
  "runtime/lyn_kernel_i64_add_${suf}.S" \
  "runtime/lyn_kernel_i64_sub_${suf}.S" \
  "runtime/lyn_kernel_i64_mul_${suf}.S" \
  "runtime/lyn_asm_cmp_${suf}.S" \
  -o "$OUT/run"
"$OUT/parse" examples/hello.lyn >"$OUT/ast.txt"
"$OUT/check" "$OUT/ast.txt"
"$OUT/run" "$OUT/ast.txt" | grep -qi hello
echo "OK asm_run_hello_smoke"
