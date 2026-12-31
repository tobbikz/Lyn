# The interface — how it works

**Issues:** [#531](https://github.com/tobbikz/Lyn/issues/531) · [#567](https://github.com/tobbikz/Lyn/issues/567)

Everything on screen is Lyn: pixels, letters, controls, events. No GTK, cairo, pango, libX11
or any other library. From the system we take a surface for the pixels, keys and clicks.

| Layer | File | What it does |
|---|---|---|
| Pixels | `src/host/x86_64/raster.S`, `png.S` | boxes, outlines, lines, glyph masks, fades, pictures |
| Letters | `std/font.lyn` | reads TrueType and CFF outlines, draws and caches glyphs |
| Linux | `std/x11.lyn` | speaks the display protocol over its socket: window, keys, clipboard |
| Window | `std/win.lyn` | one API for programs that draw themselves (`tests/gui/window_app.lyn`) |
| Editor | `std/edit.lyn` | caret, selection, undo, words, code colours, line numbers |
| Host | `std/host.lyn` | operations, hover, focus, scrolling, animation, dialogs |
| `lyn gui` | `tools/cmd/gui.lyn` | the host as a process: `--daemon`, `--serve`, `--call`, `--stop`, `--file` |
| Builders | `std/gui.lyn`, `std/ui.lyn` | what products use |

The host keeps what must not cost a round trip: hover, press and focus colours (`on` / `hv` /
`pr` / `fc`), Tab order, scroll offsets and bars, the text being edited, window move, resize,
minimise, maximise and close. The program owns layout, theme, state and logic.

`gui.start()` starts the host, or takes the one that is there, and says for which program: the host ends less than
two seconds after the last of its programs, also when they crashed. `lyn gui --daemon DIR`, by hand and without a
process, goes on until `--stop`.

## Not there yet

- **macOS.** `std/x11.lyn` knows Linux and `std/w32.lyn` Windows, with the same functions; macOS needs its own,
  and the runtime too.
- Native Wayland (XWayland works), several windows, input methods for Chinese, Japanese or
  Korean, ligatures, colour emoji. Chinese, Japanese and Korean letters need a font the system has. Noto Sans CJK, a `.ttc` of CFF outlines, draws them.
- Fonts: DejaVu, Noto or Liberation from the system. The `theme` operation is accepted but does
  not change the family.

### Wire
Flat JSON op per line. Free text is **never** JSON-escaped: `@<nbytes> {json}\n<nbytes bytes>\n` supplies `text` byte-exact (quotes, `\`, newlines, unicode). Query ops (`get`, `next_event`, `edit_get`, `window_open`, `canvas`, `text_measure`, `file_*`, …) return a cell; non-query ops are silent.
Limits are reported, not silent: `overflow:N` / `truncated:N` event tokens at `canvas_present` (cap: 131072 commands, 65536 bytes per text).
From `.lyn`, `gui.send` writes the frame to the socket `DIR/sock` and answers land in `DIR/res.N`.

### Host ops added for app-grade UIs (Zap Studio)
- **Scrolling**: `scroll_begin_xy` (content width → horizontal bar, shift+wheel / `dx`), `scroll_reset`; gets `scroll.<n>`, `scrollx.<n>`; sim `sim_hscroll`.
- **Editor**: gets `selstart.<n>`, `caretx.<n>`, `carety.<n>`; ops `edit_select`, `edit_insert`, `edit_grab` (a grabbed edit reports Up/Down/Return/Tab/Escape as `key:*` tokens, e.g. for an autocomplete popup); Ctrl+Return is passed through from multiline edits.
- **Theme**: `palette` remaps colours at parse time (`from=to` pairs), so one frame builder serves dark and light.
- **Password field**: `draw_edit` takes `pw` (1 = the host paints one `*` per byte; the text itself is unchanged, copy is not blocked). Zap Studio's connection dialog uses it.
- **Waiting**: `wait(ms)`, alone in its frame, is answered when there is an event, something moves or the time is over. A loop with nothing to do waits there instead of asking 30 times each second.
- **Motion**: region hover / pressed / focus colours ease (~75 ms) instead of snapping. **Animation registers**: `reg(name, to, ms)` / `reg_from(name, from, to, ms)` / `reg_lin(..)` send a target once and the host eases the value at display rate (so animation does not depend on how fast Lyn can build frames); draw ops take `rx` / `ry` (add the register to x / y) and `group_r(dx, dy, alpha, rx, ry, ra)` (offset + opacity from registers, composited with alpha); `get reg.<name>` reads the current value. A register seen for the first time starts at `to` (no animation), so use a fresh name per appearance for enter animations. Headless snaps to the target unless `LYN_GUI_ANIM=1` (`tests/gui/ease.lyn`). Hit regions are not offset by groups.
- **Input sim**: `sim_down`, `sim_up`, `sim_dclick`, `sim_rclick` (button 3 → `rclick:<region>` event).

## Dense screens and pictures

Positions and sizes are units. `Xft.dpi`, or `LYN_SCALE=150`, says how many pixels a unit takes;
programs do not change. `draw_image` draws PNG files (8 bits per channel, not interlaced).

## Try it, test it

```bash
lyn tests/gui/window_app.lyn             # the window library alone
lyn tests/gui/studio_app.lyn             # a whole program in a real window
lyn qa -k gui                       # operations, editing, focus, pixels, motion; no screen
```

The host is `lyn gui` (`tools/cmd/gui.lyn`): nothing to compile. `LYN_GUI=dump` runs it without a
screen. `LYN_GUI_CLI` names another host.

Chinese, Japanese and Korean come from every font of a list in `std/win.lyn` that the system has, one
after another. Checked with Microsoft YaHei, MS Gothic, Yu Gothic, Malgun Gothic and SimSun. Fonts with
PostScript outlines (`.otf`, CFF and the default instance of CFF2) are read by `std/font.lyn`.
