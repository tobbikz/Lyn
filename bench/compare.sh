#!/usr/bin/env bash
# Rerun the Ratatui 0.30 screen, surface matrix, demo, and redraw comparison.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
export LYN_ROOT="$root"
export PATH="$HOME/.cargo/bin:$PATH"
lyn_bin="${LYN:-$root/target/debug/lyn}"
(cd "$here/ratatui" && cargo build --quiet --release)
rat_bin="$here/ratatui/target/release/ratatui_bench"
"$lyn_bin" --check "$root/std/tui.lyn"
"$lyn_bin" --check "$root/examples/tui_match.lyn"
"$lyn_bin" --check "$root/examples/tui_term.lyn"
"$lyn_bin" --check "$root/examples/tui_demo.lyn"
"$lyn_bin" "$root/examples/tui_vs.lyn" > /tmp/lyn_tui_screen.txt
"$rat_bin" screen > /tmp/rat_tui_screen.txt
if ! diff -u <(sed -e '$a\' /tmp/rat_tui_screen.txt) /tmp/lyn_tui_screen.txt; then
  echo "screen differs"
  exit 1
fi
echo "screen match"
"$lyn_bin" "$root/examples/tui_match.lyn" > /tmp/lyn_tui_catalog.txt
"$rat_bin" catalog > /tmp/rat_tui_catalog.txt
if ! diff -u <(sed -e '$a\' /tmp/rat_tui_catalog.txt) /tmp/lyn_tui_catalog.txt; then
  echo "catalog differs"
  exit 1
fi
echo "catalog match"
python3 "$here/term_run.py" lyn > /tmp/lyn_tui_term.txt
python3 "$here/term_run.py" ratatui > /tmp/rat_tui_term.txt
if ! diff -u <(sed -e '$a\' /tmp/rat_tui_term.txt) /tmp/lyn_tui_term.txt; then
  echo "terminal differs"
  exit 1
fi
echo "terminal match"
python3 - << 'PY'
from pathlib import Path

required = [
    "block", "block_round", "block_double", "block_thick", "block_pad", "paragraph",
    "spans", "list", "table", "tabs", "gauge", "line_gauge", "spark", "bars",
    "scrollbar", "calendar", "layout", "chart", "chart_line", "canvas", "canvas_rect",
    "shadow", "shadow_shade", "clear", "fill", "cursor", "viewport_full",
    "viewport_inline", "input", "mouse", "margin", "layout_nested", "align", "theme",
    "border_quad_in", "border_quad_out", "border_eighth_wide", "border_eighth_tall",
    "border_dash", "border_dash_heavy", "border_dash_triple", "border_dash_triple_heavy",
    "border_dash_quad", "border_dash_quad_heavy", "border_prop_wide", "border_prop_tall",
    "border_full", "border_empty",
    "block_quad", "style", "grapheme", "grapheme_cells",
    "layout_min", "layout_max", "layout_percentage", "layout_ratio", "layout_spacing",
    "symbols_bar", "symbols_block", "symbols_line",
    "logo_tiny", "logo_small", "mascot", "canvas_circle", "canvas_points", "canvas_map",
    "bars_horizontal", "bars_label", "bars_group", "list_mark",
    "widget_span", "widget_line", "widget_text",
    "marker_block", "marker_bar", "marker_half",
    "symbols_braille", "symbols_half", "symbols_shade", "symbols_scroll", "symbols_pixel",
    "canvas_filled", "canvas_print", "canvas_map_high",
    "marker_dot", "marker_quadrant", "marker_sextant", "marker_octant", "marker_custom",
    "symbols_octant", "symbols_merge", "logo_color", "mascot_color",
    "table_mark", "chart_bar", "chart_area", "scrollbar_across",
    "block_title_bottom", "block_merge", "canvas_layer", "mascot_red",
    "gauge_label", "spark_absent", "tabs_div",
    "chart_legend", "paragraph_scroll", "calendar_month", "calendar_around",
    "calendar_event", "list_up", "table_col", "line_gauge_label",
    "scrollbar_ends", "bars_wide",
]
catalog = Path("/tmp/lyn_tui_catalog.txt").read_text()
found = [line[3:] for line in catalog.splitlines() if line.startswith("== ")]
missing = [name for name in required if name not in found]
if missing:
    raise SystemExit("matrix row missing: " + ", ".join(missing))
term = Path("/tmp/lyn_tui_term.txt").read_text().splitlines()
need = ["size ", "raw ", "restore ", "key ", "mouse ", "paste ", "resize "]
absent = [prefix for prefix in need if not any(line.startswith(prefix) for line in term)]
if absent:
    raise SystemExit("terminal row missing: " + ", ".join(absent))
print(f"matrix rows {len(required) + len(need)}")
print("matrix match")
PY
"$lyn_bin" "$root/examples/tui_demo.lyn" > /tmp/lyn_tui_demo.txt
"$rat_bin" demo > /tmp/rat_tui_demo.txt
python3 - << 'PY'
from pathlib import Path
demo = Path("/tmp/lyn_tui_demo.txt").read_text()
rat = Path("/tmp/rat_tui_demo.txt").read_text()
demo_n = sum(1 for ch in demo if ch not in " \n")
rat_n = sum(1 for ch in rat if ch not in " \n")
labels = ["devices", "levels", "spark", "history", "q quit"]
missing = [label for label in labels if label not in demo]
print(f"demo_glyphs {demo_n}")
print(f"ratatui_demo_glyphs {rat_n}")
if demo.count("\n") + (0 if demo.endswith("\n") else 1) != 22:
    raise SystemExit("demo size is not the matching Ratatui screen")
if demo_n <= rat_n:
    raise SystemExit("demo is not denser than the matching Ratatui screen")
if missing:
    raise SystemExit("demo is not clearer: missing " + ", ".join(missing))
if any(label in rat for label in labels):
    raise SystemExit("Ratatui demo already has the Lyn labels")
print("demo denser")
print("demo clearer")
PY
LYN_TUI_BENCH=1 "$lyn_bin" "$root/examples/tui_vs.lyn"
python3 - << PY
import statistics, subprocess, os
root = "$root"
here = "$here"
lyn = "$lyn_bin"
env = os.environ.copy()
env["LYN_ROOT"] = root

def run(cmd, cwd=None):
    return subprocess.check_output(cmd, env=env, text=True, stderr=subprocess.DEVNULL, cwd=cwd)

def lyn_redraw():
    out = run([lyn, root + "/examples/tui_redraw.lyn"])
    return {line.split()[0]: line.split()[1] for line in out.splitlines()}

rat_bin = here + "/ratatui/target/release/ratatui_bench"

def rat(mode):
    out = run([rat_bin, mode])
    return {line.split()[0]: line.split()[1] for line in out.splitlines()}

lyn_redraw()
rat("bench")
rat("drawbench")
redraw_l, redraw_r = [], []
one_l, one_r = [], []
same_l, same_r = [], []
same_bytes = one_bytes = None
one_cells = same_cells = None
for _ in range(11):
    l = lyn_redraw()
    b = rat("bench")
    d = rat("drawbench")
    redraw_l.append(int(l["lyn_redraw_200_ns"]))
    redraw_r.append(int(d["ratatui_redraw_200_ns"]))
    one_l.append(int(l["lyn_one_cell_ns"]))
    one_r.append(float(b["ratatui_one_cell_ms"]) * 1_000_000)
    same_l.append(int(l["lyn_unchanged_ns"]))
    same_r.append(float(b["ratatui_unchanged_ms"]) * 1_000_000)
    same_bytes = int(l["lyn_unchanged_bytes"])
    one_bytes = int(l["lyn_one_cell_bytes"])
    same_cells = int(float(b["ratatui_unchanged_cells"]))
    one_cells = int(float(b["ratatui_one_cell_cells"]))

def med(xs):
    return int(statistics.median(xs))

print(f"lyn_redraw_200_ns {med(redraw_l)}")
print(f"ratatui_redraw_200_ns {med(redraw_r)}")
print(f"lyn_unchanged_ns {med(same_l)}")
print(f"ratatui_unchanged_ns {med(same_r)}")
print(f"lyn_unchanged_bytes {same_bytes}")
print(f"ratatui_unchanged_cells {same_cells}")
print(f"lyn_one_cell_ns {med(one_l)}")
print(f"ratatui_one_cell_ns {med(one_r)}")
print(f"lyn_one_cell_bytes {one_bytes}")
print(f"ratatui_one_cell_cells {one_cells}")
redraw_win = med(redraw_l) <= med(redraw_r)
same_win = med(same_l) <= med(same_r) and same_bytes == 0 and same_cells == 0
one_win = med(one_l) <= med(one_r) and one_cells == 1 and one_bytes > 0
print("redraw win" if redraw_win else "redraw lose")
print("unchanged win" if same_win else "unchanged lose")
print("one_cell win" if one_win else "one_cell lose")
if not (redraw_win and same_win and one_win):
    raise SystemExit("redraw comparison lost")
PY
