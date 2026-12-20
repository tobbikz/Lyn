#!/usr/bin/env bash
# Run the Lyn Studio own-UI example.
#   bash scripts/run_example_studio.sh                 real window (GTK build)
#   LYN_STUDIO_SMOKE=/tmp/studio bash scripts/run_example_studio.sh --headless
# Needs the repo-built toolchain (target/debug/lyn): arena fix, aligned AOT, eval str_slice/str_contains,
# and `i/mod` resolving via $LYN_ROOT/std (no staging). Build: LYN_ROOT=$PWD bash ../Lyn-vault/scripts/build_lyn_fs.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HEADLESS=0
[ "${1:-}" = "--headless" ] && HEADLESS=1
if [ "$HEADLESS" = 1 ]; then
  [ -x "$ROOT/target/lyn_gui_cli_headless" ] || bash "$ROOT/scripts/build_gui.sh" --headless
  export LYN_GUI_CLI="$ROOT/target/lyn_gui_cli_headless"
else
  [ -x "$ROOT/target/lyn_gui_cli" ] || bash "$ROOT/scripts/build_gui.sh"
  export LYN_GUI_CLI="$ROOT/target/lyn_gui_cli"
fi
export LYN_ROOT="$ROOT"
export LYN_GUI_DIR="${LYN_GUI_DIR:-${XDG_RUNTIME_DIR:-/tmp}/lyn_gui_example}"
"$LYN_GUI_CLI" --stop "$LYN_GUI_DIR" >/dev/null 2>&1 || true
sleep 0.2
LYN_BIN="${LYN_BIN:-$ROOT/target/debug/lyn}"
[ -x "$LYN_BIN" ] || { echo "missing $LYN_BIN — build the toolchain first (see header)" >&2; exit 1; }
exec "$LYN_BIN" --eval "$ROOT/examples/studio.lyn"
