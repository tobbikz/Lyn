#!/usr/bin/env bash
# H9 local: gate an agent outbox through `lyn harness` before it counts as wire.
# Usage:
#   ./scripts/cursor_wire_outbox.sh path/to/intent.json
#   echo '{"li":1,"k":"chat.ping",...}' | ./scripts/cursor_wire_outbox.sh -
# Exit non-zero on E540 / bad intent (markdown is not wire).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi

IN="${1:-}"
if [[ -z "$IN" ]]; then
  echo "usage: $0 <intent.json|->  (stdin if -)" >&2
  exit 2
fi

if [[ "$IN" == "-" ]]; then
  TMP=$(mktemp)
  cat >"$TMP"
  IN="$TMP"
  trap 'rm -f "$TMP"' EXIT
fi

exec "$LYN" harness "$IN"
