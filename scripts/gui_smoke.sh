#!/usr/bin/env bash
# lyn-gui v1 smoke — headless (LYN_GUI=dump)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/build_gui.sh" >/dev/null
CLI="$ROOT/target/lyn_gui_cli"
export LYN_GUI=dump
"$CLI" <<'EOF' > /tmp/lyn_gui_smoke.out
{"op":"version"}
{"op":"window_open","title":"Zap Studio","w":1100,"h":720}
{"op":"style","css":"window{background:#0e1012;} button{transition:200ms;} button.pulse{opacity:0.5;}"}
{"op":"label","parent":0,"text":"Zap"}
{"op":"box","parent":0,"vertical":1}
{"op":"button","parent":3,"text":"Run"}
{"op":"add_class","id":4,"class":"pulse"}
{"op":"text","parent":3}
{"op":"set_text","id":5,"text":"SELECT 1"}
{"op":"table","parent":3,"columns":"key,value"}
{"op":"table_add_row","id":6,"row":"ok,metrics"}
{"op":"poll"}
EOF
grep -q '"version":"gui-2.0.0-studio"' /tmp/lyn_gui_smoke.out
grep -q 'gui:window_open' /tmp/lyn_gui_smoke.out
grep -q 'gui:style' /tmp/lyn_gui_smoke.out
grep -q 'gui:add_class' /tmp/lyn_gui_smoke.out
grep -q 'gui:table_add_row' /tmp/lyn_gui_smoke.out
echo "OK lyn-gui v1 smoke"
