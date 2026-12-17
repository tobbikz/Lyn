#!/usr/bin/env bash
# lyn-gui Studio smoke — full IDE chrome in one persistent session (LYN_GUI=dump)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash "$ROOT/scripts/build_gui.sh" >/dev/null
CLI="$ROOT/target/lyn_gui_cli"
SOCK="${TMPDIR:-/tmp}/lyn_gui_studio_$$.sock"
export LYN_GUI=dump

# --- stdin session: Studio shell layout ---
out="$(
  LYN_GUI=dump "$CLI" <<'EOF'
{"op":"version"}
{"op":"window_open","title":"Lyn Studio","w":1280,"h":800}
{"op":"menubar","parent":0}
{"op":"menu","parent":2,"text":"File"}
{"op":"menu_item","parent":3,"text":"Open"}
{"op":"menu_item","parent":3,"text":"Quit"}
{"op":"menu","parent":2,"text":"Query"}
{"op":"menu_item","parent":6,"text":"Run"}
{"op":"toolbar","parent":0}
{"op":"tool_button","parent":8,"text":"Connect"}
{"op":"tool_button","parent":8,"text":"Run SQL"}
{"op":"paned","parent":0,"horizontal":1}
{"op":"paned_box","parent":11,"which":0}
{"op":"tree","parent":12,"columns":"object"}
{"op":"tree_add","id":13,"parent_row":-1,"row":"lattice"}
{"op":"tree_add","id":13,"parent_row":14,"row":"public"}
{"op":"tree_add","id":13,"parent_row":15,"row":"users"}
{"op":"paned_box","parent":11,"which":1}
{"op":"notebook","parent":17}
{"op":"tab","parent":18,"text":"SQL"}
{"op":"text","parent":19}
{"op":"tab","parent":18,"text":"Result"}
{"op":"table","parent":21,"columns":"id,name,email"}
{"op":"table_add_row","id":22,"row":"1,ada,ada@lyn"}
{"op":"check","parent":17,"text":"Autocommit","checked":1}
{"op":"combo","parent":17,"items":"postgres,lattice,sqlite"}
{"op":"progress","parent":0}
{"op":"progress_set","id":25,"frac":0.4}
{"op":"status","parent":0,"text":"Connected · lattice"}
{"op":"style","css":"window{background:#111}"}
{"op":"alert","title":"Lyn","text":"Studio ok"}
{"op":"file_open","title":"Open SQL"}
{"op":"file_save","title":"Save SQL"}
{"op":"poll"}
{"op":"quit"}
EOF
)"

echo "$out" | grep -q 'gui-2.0.0-studio' || { echo "FAIL version"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:window_open' || { echo "FAIL window"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:menubar' || { echo "FAIL menubar"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:toolbar' || { echo "FAIL toolbar"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:notebook' || { echo "FAIL notebook"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:paned ' || { echo "FAIL paned"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:tree ' || { echo "FAIL tree"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:check ' || { echo "FAIL check"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:combo ' || { echo "FAIL combo"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:progress ' || { echo "FAIL progress"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:status ' || { echo "FAIL status"; echo "$out"; exit 1; }
echo "$out" | grep -q 'gui:alert ' || { echo "FAIL alert"; echo "$out"; exit 1; }
echo "$out" | grep -q 'lyn_gui_dump_open' || { echo "FAIL file_open"; echo "$out"; exit 1; }
echo "$out" | grep -q '"events":' || { echo "FAIL poll events"; echo "$out"; exit 1; }

# --- socket session ---
rm -f "$SOCK"
LYN_GUI=dump "$CLI" --serve "$SOCK" >/tmp/lyn_gui_serve_$$.log 2>&1 &
spid=$!
trap 'kill $spid 2>/dev/null || true; rm -f "$SOCK"' EXIT
for i in $(seq 1 50); do
  [[ -S "$SOCK" ]] && break
  sleep 0.05
done
[[ -S "$SOCK" ]] || { echo "FAIL sock missing"; cat /tmp/lyn_gui_serve_$$.log; exit 1; }
reply="$(printf '%s\n' '{"op":"version"}' '{"op":"quit"}' | "$CLI" --send "$SOCK" || true)"
echo "$reply" | grep -q 'gui-2.0.0-studio' || { echo "FAIL sock version: $reply"; exit 1; }

echo "OK lyn-gui Studio smoke"
