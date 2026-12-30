# Art

The banner is a pond. Six turtles swim, and the reeds and the lily pads stay still.

The palette, and nothing else in these drawings: shell dark `#2F6B4F`, shell mid `#4A8C62`, shell light `#7FA86A`, skin `#B0C68A`, cream `#E8DCBA`, eye `#161816`, paper `#F6F1E7`. The sources are `docs/art/turtle.svg`, `docs/art/shell.svg`, `docs/art/banner.svg` and `docs/art/palette.svg`. The project picture is `docs/art/profile.png`, the turtle on paper.

`docs/art/check.gif` types three commands. The lines under them are what `target/debug/lyn` printed, from the repository root. The first runs a contract, a list, and a map. `map_set` leaves the old map as it was: the run printed `Some(0)`, then `Some(1)`. The second refuses a path that came from outside. The third lets a clean name through.

```bash
target/debug/lyn examples/show.lyn
# 100
# 50
# 3
# Some(0)
# Some(1)
# 9
target/debug/lyn --check examples/tainted_path.lyn
# lyn: E340: `read_file` takes a path, ...
target/debug/lyn examples/first_minute.lyn
# /tmp/notes
# ok
```

The GIF is drawn from that output, in the palette of this page. It is not a screen capture. The frames were written as PNG and joined with:

```bash
ffmpeg -framerate 12 -i f%03d.png -vf "split[s0][s1];[s0]palettegen=max_colors=16[p];[s1][p]paletteuse" docs/art/check.gif
```

A value from outside, the check that refuses it, the verifier, and a binary. `examples/tainted_path.lyn` passes `infer` to `read_file`. From the repository root, with the binary of `main` 5ea408a:

```text
lyn: E340: `read_file` takes a path, and here it gets what `infer` guesses in tainted_path.main at examples/tainted_path.lyn:3: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn tainted_path.main) at examples/tainted_path.lyn:4
```

The line is 4. The mark is the text `infer` guessed. It failed because `read_file` takes a path. The fix is a function that looks at the text and whose head says `>V[S,path]`, as `as_path` does in `examples/first_minute.lyn`. That program printed `/tmp/notes` and `ok`. `lyn --aot examples/first_minute.lyn -o /tmp/first_minute` wrote a binary of 628112 bytes, and the binary printed the same two lines.
