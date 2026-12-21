#!/usr/bin/env bash
# lyn-gui host protocol smoke: headless build, scripted ops, event + pixel assertions.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/build_gui.sh" --headless >/dev/null
exec python3 "$ROOT/scripts/gui_smoke.py" "$ROOT/target/lyn_gui_cli_headless" "${TMPDIR:-/tmp}"
