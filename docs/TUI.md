# Lyn TUI

`std/tui.lyn` is the terminal library. Ratatui 0.30 is the comparison bar.

## Terminal

- `raw` / `restore` set and restore terminal mode.
- `enter` / `leave` use the alternate screen, hide the cursor, mouse, and bracketed paste.
- `viewport_full` is the alternate screen. `viewport_inline` reserves rows on the current screen.
- `hide_cursor`, `show_cursor`, and `goto` move the cursor.
- `poll` and `poll_watch` return keys, mouse, paste (`kind` 4), and resize (`kind` 3).
- `parse` reads one input sequence. `resize` builds a resize event.

## Drawing

A buffer owns raw cells. `put` changes that buffer. Keep the previous frame with `copy`, and `drop` a buffer you no longer diff.

`diff` writes only changed cells. An unchanged frame writes nothing.

Text uses grapheme width. `wrap_words` breaks on spaces. `Span` and `Line` paint more than one style. Named colors are `black` through `white`. Modifiers are `bold`, `dimmed`, `italic`, `under`, and `reverse`.

Layout constraints are `min`, `max`, `length`, `percentage`, `ratio`, and `fill`. Default split matches Ratatui 0.30 `Flex::Start`: `Min` and `Fill` share leftover space. `flex` takes spacing and a flex mode: start, end, center, space-between, space-around. Mode 0 keeps the legacy split that stretches the last segment.

`block`, `block_round`, `block_double`, `block_thick`, and `block_quad` draw borders. `block_quad` uses the Ratatui quadrant-outside set. `block_pad` adds padding. `margin` is the Ratatui horizontal and vertical inset. Dashed, proportional, full, and empty border sets have their own block functions. `sym_bar`, `sym_block`, and `sym_line` print the bar, block, and line sets.

Widgets: `paragraph`, `paragraph_scroll`, `list`, `list_mark`, `list_up`, `table`, `table_stateful`, `table_mark`, `table_col`, `tabs`, `tabs_div`, `gauge`, `gauge_label`, `line_gauge`, `line_gauge_label`, `spark`, `spark_absent`, `bars`, `bars_wide`, `bars_across`, `bars_label`, `bars_group`, `chart`, `chart_xy`, `chart_line`, `chart_bar`, `chart_area`, `chart_legend`, `canvas`, `canvas_world`, `canvas_rect`, `canvas_circle`, `canvas_points`, `canvas_map`, `canvas_mark`, `spectrum`, `calendar`, `calendar_full`, `scrollbar`, `scrollbar_ends`, `scrollbar_across`, `logo`, `mascot`, `mascot_red`, `text`. `ListState`, `TableState`, and `ScrollState` keep selection and scroll. `list_mark` paints the Ratatui highlight symbol. `bars_across` is the horizontal bar chart. `bars_label` prints a label under each bar. `bars_group` splits bars by a group gap. `put_line` uses `Line.align`. `text` paints a `Text` block. Span, Line, and Text draw as widgets. Table `fill` takes the leftover width. `chart_xy` draws axis labels and scatter points. `chart_line` joins those points. `canvas_world` draws a Braille line. `canvas_rect` draws a Braille rectangle. `canvas_circle`, `canvas_points`, `canvas_map`, and `canvas_map_high` use the Ratatui Braille grid. `canvas_filled` fills a Braille line to a baseline. `canvas_print` places a label on the canvas cell grid. `canvas_mark` draws a line with the dot, block, bar, half-block, quadrant, sextant, octant, or a custom marker. `logo` size 0 is tiny and size 1 is small. Ratatui logo cells keep the default color. `table_mark` paints a header, a footer, and the highlight symbol. `chart_bar` drops each point to the baseline. `chart_area` fills between points. `scrollbar_across` is the horizontal scrollbar. `block_sideset` draws selected borders and a bottom title. `block_merge` merges a thick border with the Ratatui exact strategy. A later canvas draw replaces the cells it paints, the same result as `Canvas` layer. `mascot` is the 32 by 16 half-block rat with the Ratatui indexed colors. `mascot_red` uses the red eye. `gauge_label` centers a label. `spark_absent` paints a negative value with the absent symbol. `tabs_div` sets the divider and padding. `paragraph_scroll` skips wrapped lines. `list_up` draws the first item on the bottom row. `table_col` highlights a column. `line_gauge_label` puts a label on the left. `scrollbar_ends` draws the double begin and end symbols. `bars_wide` draws bars wider than one cell. `calendar_full` adds the month header, surrounding days, and event days. `chart_legend` draws the dataset name in a bordered legend. Position 0 is top right. `shadow_sym` paints a shade shadow. `sym_braille`, `sym_half`, `sym_shade`, `sym_scroll`, `sym_pixel`, and `sym_octant` print those symbol sets. `merge` joins border symbols with the Ratatui replace, exact, or fuzzy strategy. `spectrum` is a Lyn widget.

## Check

```bash
lyn build
export LYN_ROOT="$PWD"
"$LYN_ROOT/target/debug/lyn" examples/tui_check.lyn
"$LYN_ROOT/target/debug/lyn" examples/tui_match.lyn
python3 bench/term_run.py lyn
bash bench/compare.sh
```

`examples/tui_match.lyn` prints the same catalog screens as `bench/ratatui catalog`, plus styled cells, grapheme width, layout constraints, symbol sets, `block_quad`, the logo, the mascot, canvas circle, points, filled line, label, and both map resolutions, horizontal, labeled, and grouped bars, the list highlight symbol, Span, Line, and Text widgets, every canvas marker, octant symbols, border merge, the logo and mascot colors, table header and footer, bar and area charts, horizontal scrollbar, bottom title, merged borders, canvas layer, red mascot eye, gauge label, absent sparkline, tab divider, chart legend, paragraph scroll, calendar month header, surrounding days, and event, list bottom to top, table column highlight, line gauge label, scrollbar begin and end, and bars wider than one cell. `examples/tui_term.lyn` and `bench/ratatui term` report size, raw mode, restore, and poll delivery of a key, mouse, paste, and resize. `compare.sh` fails if a matrix row is missing or the Lyn and Ratatui dumps differ. It then checks that `examples/tui_demo.lyn` is denser and clearer than `bench/ratatui demo`, and takes the median of 11 redraw timings. Lyn has to be equal or faster on a full redraw, an unchanged frame, and a one-cell change, and write no more cells.
