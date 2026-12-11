# lang — core Lyn prelude (inside the language tree)

Lives under `src/` with the asm engine. Always-on modules. **Not** product apps (Zap lives in `~/Projects/zap`).

| Module | Role |
|--------|------|
| `speak` `wire` `intent` | Agent think + peer wire |
| `math` `str` `list` `rand` | Core helpers |
| `stats` `ml` | Domain kits (F-ML-12 lite) |
| `mem` `worlds` | Shared mem + fork_world (F-NS/F-WD lite) |
| `quantum` | QPU door → TAINTED (F-QU-04 lite) |
| `rea` | REA bridge |

Optional UI → [`../../std/tui.lyn`](../../std/tui.lyn).
