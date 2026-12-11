#!/usr/bin/env bash
# F-ASM-09 — C parse hello.lyn → AST gold.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

test -f runtime/lyn_parse_hello.c
test -f pack/hello_ast_gold.txt
test -f docs/ASM_BOOTSTRAP.md

OUT="${TMPDIR:-/tmp}/lyn_parse_hello_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_parse_hello.c -o "$OUT/lyn_parse_hello"
"$OUT/lyn_parse_hello" examples/hello.lyn >"$OUT/got.txt"
diff -u pack/hello_ast_gold.txt "$OUT/got.txt"
"$OUT/lyn_parse_hello" corpus/hello.lyn >"$OUT/dense.txt"
diff -u pack/hello_dense_ast_gold.txt "$OUT/dense.txt"
"$OUT/lyn_parse_hello" examples/arith_mul.lyn >"$OUT/arith.txt"
diff -u pack/hello_arith_mul_ast_gold.txt "$OUT/arith.txt"
"$OUT/lyn_parse_hello" corpus/wrapping_ok.lyn >"$OUT/wrap.txt"
diff -u pack/wrapping_ok_ast_gold.txt "$OUT/wrap.txt"

echo "asm_parse_hello_smoke_ok"
echo "OK asm_parse_hello_smoke"
