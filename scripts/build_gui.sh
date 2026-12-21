#!/usr/bin/env bash
# The interface host is Lyn (tools/gui_host.lyn): there is nothing to compile. This leaves
# the commands that launchers look for.
#   default      target/lyn_gui_cli            a real window
#   --headless   target/lyn_gui_cli_headless   no screen, only pictures (tests)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/target"
OUT="$ROOT/target/lyn_gui_cli" MODE=""
[[ "${1:-}" == "--headless" ]] && OUT="$ROOT/target/lyn_gui_cli_headless" MODE="LYN_GUI=dump "
OUT="${LYN_GUI_OUT:-$OUT}"
rm -f "$OUT"
cat >"$OUT" <<EOS
#!/bin/sh
LYN_ROOT="\${LYN_ROOT:-$ROOT}" ${MODE}exec "\${LYN_BIN:-$ROOT/target/debug/lyn}" --eval "$ROOT/tools/gui_host.lyn" "\$@"
EOS
chmod +x "$OUT"
echo "built $OUT"
