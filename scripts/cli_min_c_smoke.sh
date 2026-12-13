#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
export LYN_ROOT="$ROOT"
suf="$("$ROOT/scripts/lyn_arch.sh")"
OUT="${TMPDIR:-/tmp}/lyn_cli_min_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT
cc -O2 "runtime/asm/lyn_cli_min_${suf}.S" -o "$OUT/lyn_cli_min"
"$OUT/lyn_cli_min" --version | grep -q lyn
LYN_ROOT="$ROOT" "$OUT/lyn_cli_min" hello-c | grep -qi hello
echo "OK cli_min_c_smoke"
