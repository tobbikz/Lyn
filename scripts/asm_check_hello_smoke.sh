#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
OUT="${TMPDIR:-/tmp}/lyn_check_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "runtime/asm/lyn_parse_hello_${suf}.S" -o "$OUT/parse"
cc -O2 "runtime/asm/lyn_check_hello_${suf}.S" -o "$OUT/check"
"$OUT/parse" examples/hello.lyn >"$OUT/ast.txt"
"$OUT/check" "$OUT/ast.txt"
echo "OK asm_check_hello_smoke"
