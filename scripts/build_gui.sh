#!/usr/bin/env bash
# Build lyn-gui (GTK4) → target/lyn_gui_cli
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${LYN_GUI_OUT:-$ROOT/target/lyn_gui_cli}"
mkdir -p "$(dirname "$OUT")"
CFLAGS="$(pkg-config --cflags gtk4)"
LIBS="$(pkg-config --libs gtk4)"
gcc -O2 -Wall -Wextra -o "$OUT" \
  "$ROOT/src/host/gui/lyn_gui.c" \
  "$ROOT/src/host/gui/lyn_gui_cli.c" \
  $CFLAGS $LIBS
echo "built $OUT"
