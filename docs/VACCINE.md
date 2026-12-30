# Vaccine: a failure becomes a test (#939)

When a program fails, `lyn vaccine PROGRAM OUT [ARG...]` runs it and writes `OUT`: a test of `lyn qa` that runs the program again with the same
input. The test fails while the program still fails, and passes when the program no longer fails.

```bash
lyn vaccine bad.lyn saved.lyn boom password=hunter2
```

```
saved /datos/Proyectos/wt/scratch/probe1118/boom.lyn
failure: it broke
1 of the input kept out of the test: the test reads them from the environment when it runs
a person reads it and accepts it before it goes to tests/
```

The saved test, before the fix:

```
FAIL it broke
```

A secret or a personal datum is not written in the test. A value that is already in the environment is read with `env_get`. Any other secret
argument is read from `VACCINE_ARG_N`, where N is its place, from 1. The person who accepts the test sets that variable. `tests/` is written only
with `--yes`.

```
// vaccine: it failed with it broke
  got:=proc.run([lyn,"/datos/Proyectos/wt/scratch/probe1118/bad.lyn","boom",env_get("VACCINE_ARG_2")],[],"",20000)
```

Test: `tests/cmd/vaccine_one.lyn`.
