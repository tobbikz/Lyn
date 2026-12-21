#!/usr/bin/env bash
# Build lyn-gui.
#   default      GTK4 window shell + cairo/pango canvas  -> target/lyn_gui_cli
#   --headless   cairo/pango only (no window; PNG snapshot) -> target/lyn_gui_cli_headless
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/target"
SRC=("$ROOT/src/host/gui/lyn_gui.c" "$ROOT/src/host/gui/lyn_gui_cli.c")
if [[ "${1:-}" == "--headless" ]]; then
  OUT="${LYN_GUI_OUT:-$ROOT/target/lyn_gui_cli_headless}"
  PK="cairo pango pangocairo glib-2.0"
  gcc -O2 -Wall -Wextra -DLYN_GUI_NO_GTK -o "$OUT" "${SRC[@]}" \
    $(pkg-config --cflags $PK) $(pkg-config --libs $PK) -lm
else
  OUT="${LYN_GUI_OUT:-$ROOT/target/lyn_gui_cli}"
  gcc -O2 -Wall -Wextra -o "$OUT" "${SRC[@]}" \
    $(pkg-config --cflags gtk4) $(pkg-config --libs gtk4) -lm
fi
echo "built $OUT"
