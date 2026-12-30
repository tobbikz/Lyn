# Map: a program as a city (#982)

`lyn map FILE` runs `lyn prof FILE` and draws that run. Each function is a building in a skyline: the buildings stand side by side, the width is filled with `#`, and the row wraps near 80 columns. The height is relative to the largest building of that run: time, or memory with `--memory`. An ordinary street `-` joins a caller to a callee, and only when both ran. A red street `!` carries unverified data, found with `source.follow` (`docs/SOURCE.md`).

Color is not the only sign: a building uses `#`, an unverified street uses `!`. `--text` prints the same data as text. `--color` paints even on a pipe. `NO_COLOR` drops color unless `--color` is given. Options are parsed only before `FILE`. Arguments after the file are passed to the program.

```bash
lyn map app.lyn
lyn map --memory --text app.lyn
```

On this tree, with `NO_COLOR=1`, a quiet run of a program whose `work` counted to 20000000 printed the sample below. One run just after other work printed `hot.work` at `75.0%` and `hot.main` at `25.0%`: the shares are of that `lyn prof` run.

```text
map from lyn prof
text:
building hot.work time 100.0% calls 1
building hot.main time 0.0% calls 1
building hot.use time 0.0% calls 1
street main -> work
street main -> use
street unverified: none
picture:
########                 
########                 
########                 
########                 
########                 
########                 
########                 
######## ######## #######
hot.work hot.main hot.use
street - main -> work
street - main -> use
```

`--memory` of a program whose `work` grew a list of 40000 integers printed buildings sized by the allocated column:

```text
building city.work memory 403.8 KB calls 1
building city.main memory 0.0 KB calls 1
building city.use memory 0.0 KB calls 1
```

and a skyline whose `city.work` column is taller than the others:

```text
#########                   
#########                   
#########                   
#########                   
#########                   
#########                   
#########                   
######### ######### ########
city.work city.main city.use
street - main -> work
street - main -> use
``` The times and the allocated sizes are of that one `lyn prof` run. `allocated` is two words, a number and `KB`. A function that did not run is not a building and has no street.

Test: `tests/cmd/map_one.lyn`.
