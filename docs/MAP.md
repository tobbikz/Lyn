# Map: a program as a city (#982)

`lyn map FILE` runs `lyn prof FILE` and draws that run. Each function is a building in a skyline: the buildings stand side by side, and the height follows time, or memory with `--memory`. An ordinary street `-` joins a caller to a callee. A red street `!` carries unverified data, found with `source.follow` (`docs/SOURCE.md`).

Color is not the only sign: a building uses `#`, an unverified street uses `!`. `--text` prints the same data as text. `--color` paints even on a pipe. `NO_COLOR` drops color unless `--color` is given. Arguments after the file are passed to the program.

```bash
lyn map app.lyn
lyn map --memory --text app.lyn
```

On this tree, with `NO_COLOR=1`, a program whose `work` counted to 8000000 printed:

```text
map from lyn prof
text:
building slow.work time 100.0% calls 1
building slow.use time 0.0% calls 1
building slow.main time 0.0% calls 1
street main -> use
street main -> work
street unverified main.t -> use.s
picture:
#                           
#                           
#                           
#                           
#                           
#                           
#                           
#         #        #        
slow.work slow.use slow.main
street - main -> use
street - main -> work
street ! main.t -> use.s
```

The times are of that one `lyn prof` run. `--memory` sizes the same buildings by the allocated column of the function table (`allocated` is two words, a number and `KB`).

Test: `tests/cmd/map_one.lyn`.
