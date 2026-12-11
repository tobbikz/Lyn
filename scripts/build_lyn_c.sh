#!/usr/bin/env bash
# F-ASM-101 — primary `lyn` is freestanding; hosted frontend → lyn-hosted.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/target/debug/lyn}"
HOST="$ROOT/target/debug/lyn-hosted"
exec "$ROOT/scripts/build_lyn_fs.sh" "$OUT" "$HOST"