#!/usr/bin/env bash
# F-ASM-13 — build C CLI to target/debug/lyn (no cargo / no crates/lync).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/target/debug/lyn}"
mkdir -p "$(dirname "$OUT")"
cc -O2 -std=c11 "$ROOT/runtime/lyn_cli_min.c" -o "$OUT"
echo "→ $OUT"
"$OUT" --version
