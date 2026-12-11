#!/usr/bin/env bash
# F-ASM-10 — C check hello AST (parse | check).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="${TMPDIR:-/tmp}/lyn_check_hello_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_parse_hello.c -o "$OUT/parse"
cc -O2 -std=c11 runtime/lyn_check_hello.c -o "$OUT/check"

"$OUT/parse" examples/hello.lyn >"$OUT/ast.txt"
diff -u pack/hello_ast_gold.txt "$OUT/ast.txt"
out=$("$OUT/check" "$OUT/ast.txt")
echo "$out" | grep -q '^check_ok '
"$OUT/parse" corpus/hello.lyn >"$OUT/dense.txt"
diff -u pack/hello_dense_ast_gold.txt "$OUT/dense.txt"
"$OUT/check" "$OUT/dense.txt" | grep -q '^check_ok '
# negative
sed 's/effect io/effect pure/' "$OUT/ast.txt" >"$OUT/bad.txt"
set +e
"$OUT/check" "$OUT/bad.txt" >"$OUT/neg.txt" 2>&1
rc=$?
set -e
test "$rc" -ne 0
grep -q check_fail "$OUT/neg.txt"

echo "asm_check_hello_smoke_ok"
echo "OK asm_check_hello_smoke"
