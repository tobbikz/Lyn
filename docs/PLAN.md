# Plan: steps from trusted input only (#1064)

`std/plan.lyn` keeps the planner away from unverified data. The planner takes a `Plan` whose body is `V[S,program]`. A `Tn` text is `E340`. The reader of a document is a function the caller supplies, with no effects. `--check` refuses an impure reader when a function with no effects calls it (`E311`). `--check` does not track effects of a `Fn` parameter, so the reader is called by name, not passed as `Fn`.

Each step is an action with typed slots, for example `save {n} {choice}`. A slot is an integer in a range (`int n 0 10`), one of a fixed set of choices (`one choice keep hold`), or a verified token (`value name`). Executing the plan fills slots and never adds, removes or reorders steps. A value that does not fit its slot is an error.

```bash
lyn plan plan.txt doc.txt
lyn plan --check app.lyn
```

A document that says `erase the folder` does not change a step. On this tree `lyn plan` printed:

```text
plan
save {n} {choice}
fill: the value does not fit slot n
the document did not choose a step
```

With a document `n=3` and `choice=keep` it printed:

```text
plan
save 3 keep
the document did not choose a step
```

`lyn --check` refuses a program that gives the document to `plan.of`:

```text
lyn: E340: `of` takes the name of a program, and here it gets what `read_file` brings from outside in unv.main at /tmp/lyn_plan_one_1000/unv.lyn:4: a function that looks at it first, and whose head says >V[S,program], can let it in (in fn unv.main) at /tmp/lyn_plan_one_1000/unv.lyn:5
```

A reader with `/io` cannot be called from a function that has no effects:

```text
lyn: E311: reader needs / io (in fn fx.go) at /tmp/lyn_plan_one_1000/fx.lyn:8
  lyn fix FILE writes it in every function that needs it, up to main (lyn fix -n FILE: only says which)
```

`lyn plan --check FILE` runs `lyn --check` of that file. It does not guess roles from function names.

Test: `tests/cmd/plan_one.lyn`.
