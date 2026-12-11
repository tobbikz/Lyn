#!/usr/bin/env bash
# F-PUB-01 — show_demo Lyn TUI dump (no interactive tty).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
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
export LYN_TUI="${LYN_TUI:-dump}"
out=$("$LYN" "$ROOT/examples/show_demo/smoke.lyn")
echo "$out" | grep -q 'show_demo_ok'
echo "OK show_demo_smoke"
