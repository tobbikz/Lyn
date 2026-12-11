#!/usr/bin/env bash
# Resolve dogfood `lyn` binary (F-ASM-13: C+asm; no crates/lync).
# Usage: source this, then "$LYN" …
# Or: LYN="$(./scripts/resolve_lyn.sh)" 
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ -n "${LYN:-}" && -x "$LYN" ]]; then
  printf '%s\n' "$LYN"
  exit 0
fi
for cand in "$ROOT/target/debug/lyn" "$ROOT/target/release/lyn"; do
  if [[ -x "$cand" ]]; then
    # Prefer C CLI (lyn_cli_min); rebuild if missing/stale vs source.
    printf '%s\n' "$cand"
    exit 0
  fi
done
if command -v lyn >/dev/null 2>&1; then
  command -v lyn
  exit 0
fi
# Bootstrap C CLI without cargo
mkdir -p "$ROOT/target/debug"
cc -O2 -std=c11 "$ROOT/runtime/lyn_cli_min.c" -o "$ROOT/target/debug/lyn"
printf '%s\n' "$ROOT/target/debug/lyn"
