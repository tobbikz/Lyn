#!/usr/bin/env bash
# End-to-end: examples/studio.lyn (pure .lyn) drives the headless host through the file door,
# clicks via sim input, and screenshots. Needs the repo-built toolchain (target/debug/lyn, see docs/GUI_BAR.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
P="${TMPDIR:-/tmp}/lyn_studio_smoke"
rm -f "${P}"_*.png
OUT="$(LYN_STUDIO_SMOKE="$P" LYN_GUI_DIR="${TMPDIR:-/tmp}/lyn_gui_studio_smoke" bash "$ROOT/scripts/run_example_studio.sh" --headless)"
echo "$OUT"
grep -q 'SMOKE tab=2'   <<<"$OUT"   # Output tab then Activity tab clicked
grep -q 'SMOKE sel=5'   <<<"$OUT"   # list row 5 clicked through the scroll area
grep -q 'SMOKE status=selected table_5' <<<"$OUT"
grep -Eq 'SMOKE last_bytes=[1-9]' <<<"$OUT"   # Run read the editor text back byte-exact
for f in menu out log; do test -s "${P}_$f.png"; done
echo "OK lyn-gui studio smoke (screens: ${P}_{menu,out,log}.png)"
