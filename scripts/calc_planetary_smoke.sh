#!/usr/bin/env bash
# F-PL-24 — H11 compute/UI domain: calc app dogfood (TUI dump, no interactive tty).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi

export LYN_TUI="${LYN_TUI:-dump}"
out=$("$LYN" "$ROOT/examples/calc/smoke.lyn")
echo "$out" | grep -q 'calc_result=46'
echo "OK calc_planetary_smoke"
