# Retire: functions that nothing calls, and functions not seen in runs (#972)

`lyn retire PATH..` lists the functions of these files (and of the folders, with what is inside) that may go, each with its reason.
It never erases: erasing is for a person.

```bash
lyn retire --record runs app.lyn          # runs app.lyn with lyn prof and keeps in runs/ each function that ran
lyn retire --runs runs --days 30 code/    # what nothing calls, and what did not run in the runs of the last 30 days
```

The run of the sample in `tests/cmd/retire_one.lyn` printed:

```
files: 2, functions: 11; runs: 2 recorded in runs, 1 in the last 30 days
not seen in 30 days: app.rare (code/app.lyn:4): called from app.main; it did not run in the 1 recorded runs of the last 30 days (it ran 41 days ago)
nothing calls it here, uncertain: lib.extra (code/lib.lyn:3): it is public, so a program outside these files may call it
nothing calls it: lib.hidden_unused (code/lib.lyn:4)
only functions that nothing calls call it: lib.chain (code/lib.lyn:5): called from lib.hidden_unused
nothing calls it here, uncertain: lib.on_save (code/lib.lyn:6): its name is written as a text at code/lib.lyn:7, so it may be called by name
nothing calls it: lib.table (code/lib.lyn:7)
nothing was erased: lyn retire only lists; erasing a function is for a person
```

A recording made today, with `--days 30`, also printed `the recordings cover 0 days, fewer than 30`.

## Two different things

- **Nothing calls it**: no line of these files calls it, other than itself. `only functions that nothing calls call it` is one that
  is called, but only from functions that nothing that may run calls.
- **Not seen in N days**: it is called in the code, and it did not run in any run recorded in the last N days (30 by default). It
  says how many runs those were, and when it last ran in an older one. Without recorded runs it says nothing of runs. A recording
  of one program covers that program and the local modules it takes, not every file given.

## Uncertain

A function is marked uncertain, with the reason, when it can be called in a way that Lyn does not see in these files:

- it is public (`.f/`) in a module without `main`: a program outside these files may call it;
- its name is written as a text (`"on_save"`): it may be called by name.

A function passed as a value (`apply(as_value,n)`, also `apply(tools.as_value,n)` from another module) is treated as called.
The module is the `m/` line, not the file name. `main` is what runs, and it is never listed.

## Runs

`lyn retire --record DIR PROGRAM [ARG..]` runs PROGRAM with `lyn prof` and `LYN_PROF_ALLOC=1`, which already lists every function
that ran (`docs/QA_DEBUG.md`). It shows what the program printed, and writes `DIR/run-MS.trace`: `program`, `exit`, and a line
`ran\tmodule.function\t1` for each function that ran. MS is when it ran, in ms since 1970; `--days` counts from it. The command
ends with the program's exit. A recording that failed and listed no function is not kept. `.git` and `target` are not looked at,
and a symlink already seen is not followed again.

`--days` is a number of at least 1. `--runs` needs a folder that is there.

## What it does not see

Calls in a text that runs (`proc.run([lyn,...])`), files that were not given, and runs that were not recorded.

Test: `tests/cmd/retire_one.lyn`.
