# lyn-gui — bars

**Issue:** [#531](https://github.com/tobbikz/Lyn/issues/531) (P0)  
**Law:** [#530](https://github.com/tobbikz/Lyn/issues/530) — product authoring = `.lyn`; host = window/input shell + paint list + interaction state.

## Own UI bar (v5, `gui-5.0.0-own`)

**Own UI** = the product paints every pixel (cairo/pango from a paint list). GTK4 only provides the Linux window, input and clipboard/dialog plumbing; no stock widgets.

The host keeps what must not cost a round-trip: hover/pressed/focus colours (`on`/`hv`/`pr`/`fc` variants), Tab order, scroll offsets + scrollbars, the text-edit model (caret, selection, undo/redo, word moves, multiline, clipboard, mouse, IME), window move/resize/min/max/close. `.lyn` owns layout, theme, state and logic.

### Wire
Flat JSON op per line. Free text is **never** JSON-escaped: `@<nbytes> {json}\n<nbytes bytes>\n` supplies `text` byte-exact (quotes, `\`, newlines, unicode). Query ops (`get`, `next_event`, `edit_get`, `window_open`, `canvas`, `text_measure`, `file_*`, …) return a cell; non-query ops are silent.
Limits are reported, not silent: `overflow:N` / `truncated:N` event tokens at `canvas_present` (cap: 131072 commands, 65536 bytes per text).
Door from `.lyn`: `write_file(DIR/req)` → `sh_eval("lyn_gui_cli --call DIR")` → `read_file_soft(DIR/res.N)`; daemon `--daemon DIR`.

### Status (what is evidenced)

| ID | Item | Status | Evidence |
|----|------|--------|----------|
| G1 | Undecorated window: painted title bar, `drag` region (move, double-click maximize), edge resize, `act` close/min/max/fs buttons, `window_*` ops | **DONE (headless/sim) · live PARTIAL** | `gui_smoke` (close→`quit`); live window rendered + tiled by the compositor; real drag/edge-resize/min/max not exercised (no input injection available) |
| G2 | JSON/escaping: raw framing + full parser (`\uXXXX`, surrogates) | **DONE** | `gui_smoke` round-trips quotes, `\`, `\n`, tab, ñ, 日本語, emoji, JSON-looking text |
| G3 | Performance: whole frame in one request; hover/scroll/edit/focus resolved host-side | **DONE** | one `send` per frame in `examples/studio.lyn` |
| G4 | Painted widgets: text field (caret, selection, undo, clipboard, IME model, mouse), scroll areas + bars, dropdown/popup + scrim, tabs, Tab/Shift+Tab focus, Enter/Space on focused button | **DONE (sim) · live PARTIAL** | `gui_smoke` (Tab order, select-all/type/undo, scroll clamp, pixel colours); IME (`GtkIMMulticontext`) and system clipboard paths compile but were not exercised with a real input method |
| G5 | Fonts: families with fallback + `theme` op, px sizes, weight | **DONE** | CJK/accents render in screenshots |
| G6 | Limits reported (`overflow`, `truncated`) | **DONE** | `gui_smoke` |
| G7 | `snapshot` PNG (headless) | **DONE** | `gui_draw_smoke` pixel probes |
| G8 | Native dialogs (`alert`, `file_open`, `file_save`) | **PARTIAL** | GtkAlertDialog/GtkFileDialog wired; dump mode returns canned paths; interactive path never clicked |
| G9 | `std/gui.lyn` + `std/ui.lyn` + `examples/studio.lyn` | **DONE** | `gui_studio_smoke` (Lyn drives clicks, tabs, list, Run, screenshots) |
| G10 | Direct HostCalls in `gui.S` (no cli hop) | **OPEN** | stubs only |
| G11 | GPU compositor · macOS/Windows backends | **OPEN** | — |

### Lyn toolchain findings (found while building this; not GUI bugs)
Fixed in source (rebuild: `LYN_ROOT=$PWD bash ../Lyn-vault/scripts/build_lyn_fs.sh` → `target/debug/lyn`; the installed `~/.local/bin/lyn` is **not** replaced):
- **Arena** (`fe.S` `aalloc`): was 1 MiB + `realloc` (moves → dangling pointers → segfault after ~1 MiB cumulative). Now 1 GiB virtual.
- **AOT segfault with user functions**: generated code and hand-written runtime broke the SysV 16-byte stack alignment at `call`, and glibc `snprintf`/`fprintf` fault on that. Fixed: aligned prologue in generated code, parity wrappers / padding in the asm runtime paths that the corpus exercises (`fe.S`, `fe_surface.S`, `native.S`, `spine.S`, `quantum.S`, `aot_rt.S`), `%rbx` restore on early return. Honest limits: only paths hit by the 242-file corpus were checked (shim scan = 0 misaligned libc calls); other hand-written `h_*`/`surf_*`/`aot_rt` functions are untested. Also, AOT output still differs from `--eval` on ~14 of 242 corpus programs (mostly different error text or AOT codegen gaps such as `loan`, `Option` match, overflow checks) — AOT is no longer crashing there, but not yet semantically equal. Use `--eval` when exactness matters.
- **`lyn file.lyn` exit status**: now propagates the AOT binary's exit code (128+signal on crash) instead of always 0; AOT `str_slice` clamps like eval.
- **`--eval` `str_slice(s,a,b)` / `str_contains(s,sub)`**: added (byte offsets, clamped; type errors die with a message).
- **Imports**: nested modules now resolve beside the importing file (not only beside the main file); extra fallbacks `$LYN_ROOT/std/<mod>.lyn` and `./<mod>.lyn`. Module names are single identifiers (`i/gui`, not `i/sub/gui`).

Still open (eval quirks, unchanged):
- **`:=` inside a loop grows the eval environment every pass** (quadratic time, memory). Declare outside the loop, assign inside.
- `--eval` lacks `list_len`, `map_get`, `str_format`; `json_parse` of a non-number is not an Int; no negative integer literals (`0-3`).
- Calling an effectful user fn inside the arguments of another call can segfault; bind to a local first.
- `sh_eval` returns `Tn|<output>`.

### Host ops added for app-grade UIs (Zap Studio)
- **Scrolling**: `scroll_begin_xy` (content width → horizontal bar, shift+wheel / `dx`), `scroll_reset`; gets `scroll.<n>`, `scrollx.<n>`; sim `sim_hscroll`.
- **Editor**: gets `selstart.<n>`, `caretx.<n>`, `carety.<n>`; ops `edit_select`, `edit_insert`, `edit_grab` (a grabbed edit reports Up/Down/Return/Tab/Escape as `key:*` tokens, e.g. for an autocomplete popup); Ctrl+Return is passed through from multiline edits.
- **Theme**: `palette` remaps colours at parse time (`from=to` pairs), so one frame builder serves dark and light.
- **Password field**: `draw_edit` takes `pw` (1 = the host paints one `*` per byte; the text itself is unchanged, copy is not blocked). Zap Studio's connection dialog uses it.
- **Motion**: region hover / pressed / focus colours ease (~75 ms) instead of snapping. **Animation registers**: `reg(name, to, ms)` / `reg_from(name, from, to, ms)` / `reg_lin(..)` send a target once and the host eases the value at display rate (so animation does not depend on how fast Lyn can build frames — ~32 ms per 24 KB frame under `--eval`, see Lyn #541); draw ops take `rx` / `ry` (add the register to x / y) and `group_r(dx, dy, alpha, rx, ry, ra)` (offset + opacity from registers, composited with alpha); `get reg.<name>` reads the current value. A register seen for the first time starts at `to` (no animation), so use a fresh name per appearance for enter animations. Headless snaps to the target unless `LYN_GUI_ANIM=1` (`scripts/gui_anim_smoke.sh` checks real-time easing). Hit regions are not offset by groups.
- **Input sim**: `sim_down`, `sim_up`, `sim_dclick`, `sim_rclick` (button 3 → `rclick:<region>` event).

## Build / smoke / example

```bash
./scripts/build_gui.sh              # GTK build  -> target/lyn_gui_cli
./scripts/build_gui.sh --headless   # no display -> target/lyn_gui_cli_headless
./scripts/gui_smoke.sh              # protocol: framing, events, Tab, edit/undo, scroll, pixels
./scripts/gui_draw_smoke.sh         # every paint primitive (pixel probes)
./scripts/gui_studio_smoke.sh       # examples/studio.lyn end-to-end (headless)
./scripts/run_example_studio.sh     # the example in a real window
```
