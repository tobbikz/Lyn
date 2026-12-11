#!/usr/bin/env bash
# Thin launcher — prefer `lyn demo` (cwd-independent).
#   lyn demo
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
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing — cargo build -p lync --bin lyn && lyn make install" >&2; exit 1; }
exec "$LYN" demo "$@"