#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
test -f "runtime/asm/lyn_parse_hello_${suf}.S"
OUT="${TMPDIR:-/tmp}/lyn_parse_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "runtime/asm/lyn_parse_hello_${suf}.S" -o "$OUT/lyn_parse_hello"
"$OUT/lyn_parse_hello" "$VAULT/examples/hello.lyn" >"$OUT/ast.txt"
diff -u "$PACK/hello_ast_gold.txt" "$OUT/ast.txt"
echo "OK asm_parse_hello_smoke"
