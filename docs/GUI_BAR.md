# lyn-gui v1 — 100% bar

**Issue:** [#531](https://github.com/tobbikz/Lyn/issues/531) (P0)  
**Law:** [#530](https://github.com/tobbikz/Lyn/issues/530) — product authoring = `.lyn`; host = C/GTK primitives.

## What “100%” means here

**v1 complete** = Zap-class Studio can drive a **real desktop window** on Linux from the Lyn GUI API, apply **styles** (GTK CSS), run **animations** (CSS classes/transitions), and pass headless smoke.

Not claimed: DataGrip feature parity, or production macOS/Windows pixels (stub backend ships for API parity).

## Checklist

| ID | Item | Status |
|----|------|--------|
| G1 | `window_open` / `close` / title | **DONE** |
| G2 | Event `run` / `poll` (+ quit) | **DONE** |
| G3 | Widgets: label · button · entry · text · table | **DONE** |
| G4 | Layout: vbox / hbox | **DONE** |
| G5 | **Style:** GTK CssProvider (`style`) | **DONE** |
| G6 | **Animate:** CSS class + transitions (`animate` / `add_class`) | **DONE** |
| G7 | `LYN_GUI=dump` headless path | **DONE** |
| G8 | `std/gui.lyn` SSOT API | **DONE** |
| G9 | Corpus / `scripts/gui_smoke.sh` | **DONE** |
| G10 | macOS / Windows stub backend (`lyn_gui_stub.c`) | **DONE** (API stub) |

## Style / animation model

Not a browser DOM. **GTK CSS** is the style language (selectors, colors, fonts, radii, **transitions**). Lyn exposes:

- `gui.style(css)` — load stylesheet  
- `gui.animate(id, class)` — add class (pair with CSS `transition`)

## Build / smoke

```bash
./scripts/build_gui.sh
./scripts/gui_smoke.sh
```

Interactive (display): unset `LYN_GUI` and feed JSONL to `target/lyn_gui_cli`, or call from `.lyn` via `std/gui.lyn`.
