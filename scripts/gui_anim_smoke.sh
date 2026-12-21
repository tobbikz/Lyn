#!/usr/bin/env bash
# lyn-gui animation smoke: animation registers ease in real time (headless build, LYN_GUI_ANIM=1).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/build_gui.sh" --headless >/dev/null
exec python3 "$ROOT/scripts/gui_anim_smoke.py" "$ROOT/target/lyn_gui_cli_headless"
