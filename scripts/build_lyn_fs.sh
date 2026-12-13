#!/usr/bin/env bash
# F-ASM-101 — freestanding lyn (no libc): --version via syscalls.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
suf="$("$ROOT/scripts/lyn_arch.sh")"
src="$ROOT/runtime/asm/lyn_fs_${suf}.S"
test -f "$src" || { echo "E: missing $src (F-ASM-101 x86_64 first)" >&2; exit 1; }
OUT="${1:-$ROOT/target/debug/lyn}"
HOST="${2:-$ROOT/target/debug/lyn-hosted}"
mkdir -p "$(dirname "$OUT")"
# Freestanding primary dogfood binary
cc -nostdlib -static -o "$OUT" "$src"
# Keep libc-hosted frontend for hello/run smokes (F-ASM-100 surface)
hosted="$ROOT/runtime/asm/lyn_cli_min_${suf}.S"
if [[ -f "$hosted" ]]; then
  cc -O2 "$hosted" -o "$HOST"
fi
echo "→ $OUT (freestanding)"
"$OUT" --version
if [[ -x "$HOST" ]]; then
  echo "→ $HOST (hosted)"
  "$HOST" --version
fi
