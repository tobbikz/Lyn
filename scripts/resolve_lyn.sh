#!/usr/bin/env bash
# Resolve dogfood `lyn` binary (F-ASM-100: asm-only CLI).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -n "${LYN:-}" && -x "$LYN" ]]; then
  echo "$LYN"
  exit 0
fi
if [[ -x "$ROOT/target/debug/lyn" ]]; then
  echo "$ROOT/target/debug/lyn"
  exit 0
fi
"$ROOT/scripts/build_lyn_c.sh" >/dev/null
echo "$ROOT/target/debug/lyn"
