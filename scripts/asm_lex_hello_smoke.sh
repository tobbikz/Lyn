#!/usr/bin/env bash
# F-ASM-04 G6 — C lexer subset gold for examples/hello.lyn.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"

test -f runtime/lyn_lex_hello.c
test -f "$VAULT/docs/ASM_BOOTSTRAP.md"
test -f "$PACK/hello_lex_gold.txt"

OUT="${TMPDIR:-/tmp}/lyn_lex_hello_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

cc -O2 -std=c11 runtime/lyn_lex_hello.c -o "$OUT/lyn_lex_hello"
"$OUT/lyn_lex_hello" "$VAULT/examples/hello.lyn" >"$OUT/got.txt"
diff -u "$PACK/hello_lex_gold.txt" "$OUT/got.txt"

echo "asm_lex_hello_smoke_ok"
echo "OK asm_lex_hello_smoke"
