#!/usr/bin/env bash
# Thin launcher for show_demo smoke (dump mode).
#   LYN_TUI=dump lyn examples/show_demo/smoke.lyn
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  elif [[ -x "$ROOT/target/release/lyn" ]]; then
    LYN="$ROOT/target/release/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }
export LYN_TUI=dump
export LYN_ROOT="$ROOT"
exec "$LYN" "$ROOT/examples/show_demo/smoke.lyn" "$@"
