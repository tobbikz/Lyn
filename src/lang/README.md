# lang — core Lyn prelude (inside the language tree)

Lives under `src/` with the asm engine. **Not** product apps (Zap = `~/Projects/zap`).

| Module | Role |
|--------|------|
| `speak` `wire` `intent` | Agent think + peer wire |
| `math` `str` `list` `rand` | Core helpers |
| `stats` `ml` `tensor` | ML/stats kits (lite) |
| `mem` `worlds` `state` | Mem + fork_world + state slots |
| `quantum` | QPU door → TAINTED |
| `bio` | Biotech doors + dual-use refuse |
| `skill` `clock` | Hot skills + Lamport |
| `rea` | REA bridge |

Optional UI → [`../../std/tui.lyn`](../../std/tui.lyn).

Note: avoid nested `i` inside prelude modules (FE import nest gap); compose from the app file instead.
