# Map: a program as a city (#982)

`lyn map FILE` runs `lyn prof FILE` and draws that run. Each function is a building whose size follows its time. A street is a call that carries unverified data, found with `source.follow` (`docs/SOURCE.md`).

Color is not the only sign: a building uses `#`, an unverified street uses `!`. The same data is printed as text first. `NO_COLOR` or a pipe drops color.

```bash
lyn map app.lyn
```

On this tree, with `NO_COLOR=1`, a program whose `main` reads a file and gives the text to `use` printed:

```text
map from lyn prof
text:
building city.use time 0.0% calls 1
building city.main time 0.0% calls 1
street unverified main.t -> use.s
picture:
building # # city.use 0.0%
building # # city.main 0.0%
street ! main.t -> use.s
```

The times are of that one `lyn prof` run. A tiny program can show `0.0%`; the building still has a glyph and a name.

Test: `tests/cmd/map_one.lyn`.
