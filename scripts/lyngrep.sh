#!/usr/bin/env bash
# Try-it-yourself lyngrep — thin CLI over examples/lyngrep.lyn (pure Lyn scan).
# Usage: ./scripts/lyngrep.sh [pattern] [path]
# Defaults: pattern=read_file path=examples/lyngrep.lyn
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
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing — cargo build -p lync --bin lyn" >&2; exit 1; }

export LYN_GREP_PAT="${1:-${LYN_GREP_PAT:-read_file}}"
export LYN_GREP_PATH="${2:-${LYN_GREP_PATH:-examples/lyngrep.lyn}}"
exec "$LYN" --run examples/lyngrep.lyn
