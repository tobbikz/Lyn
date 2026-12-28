# Reach: what one value touched (#934)

When a value turns out to be wrong, `lyn reach` says what else it reached: each value made from it, each call that it was given to and what that
function did with it, each value given back, and each place where it went out (`print`, `write_file`, `http_get`, `proc.run`..). It says where it was
verified, by a function whose head says `>V[..]` (`docs/MARKS.md`).

```bash
lyn reach app.lyn                # from each value from outside or guess: infer, assume, read_file, http_get.. and each parameter Tn[..] or Inf[..]
lyn reach app.lyn tidy.t         # from the name t of the function tidy
lyn reach app.lyn 14             # from the names that line 14 gives a value to
```

```
from main.name at /datos/Proyectos/wt/scratch/probe1118/app.lyn:14 (infer)
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:15: value main.clean
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:15: call of tidy.s
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:16: place print
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:17: value main.k
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:17: place write_file, verified by path_of
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:17: verified by path_of as V[S,path]
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:6: value tidy.t
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:7: call of shout.u
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:7: returned by tidy
  /datos/Proyectos/wt/scratch/probe1118/app.lyn:3: returned by shout
  reached: 3 values, 2 calls, 2 places; verified at /datos/Proyectos/wt/scratch/probe1118/app.lyn:17
```

This one went through three functions: `main` gave it to `tidy`, `tidy` to `shout`, and both gave it back. `#695` looks back to where a value came from;
this looks forward.

## It costs nothing when it is off

`lyn reach` reads the text and runs nothing. The program is not changed: the file of `lyn --aot` is the same bytes as before
(`tests/cmd/reach_one.lyn` builds it before and after and compares them).

## What it does not see

A function kept in a name is followed when that name was given a function of this file or of a module. A file is followed when the write and the read use the same path text. A value that reaches a condition (`?x>0{..}`) and only changes which way the program goes is not counted as reached.

The reading is `source.follow` (`docs/SOURCE.md`).
