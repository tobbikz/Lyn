#!/usr/bin/env bash
# F-ASM-04 G6 — C lexer subset gold for examples/hello.lyn.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VAULT="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
test -f runtime/lyn_lex_hello.c
test -f "$VAULT/docs/ASM_BOOTSTRAP.md"
test -f "$VAULT/pack/hello_lex_gold.txt"

OUT="${TMPDIR:-/tmp}/lyn_lex_hello_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_lex_hello.c -o "$OUT/lyn_lex_hello"
"$OUT/lyn_lex_hello" examples/hello.lyn >"$OUT/got.txt"
diff -u "$VAULT/pack/hello_lex_gold.txt" "$OUT/got.txt"

echo "asm_lex_hello_smoke_ok"
echo "OK asm_lex_hello_smoke"
