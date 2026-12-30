# Plan: steps from trusted input only (#1064)

`std/plan.lyn` keeps the planner away from unverified data. The planner takes a `Plan` whose body is `V[S,program]`. A `Tn` text is `E340`. The reader of a document is a function the caller supplies, with no effects. `lyn plan --check FILE` runs `lyn --check`, then refuses a function that returns `Filled` and declares effects, a function with effects that produces the value given to `plan.fill`, and `plan.fill` fed directly in `main`. `--check` does not track effects of a `Fn` parameter, so the reader is called by name, not passed as `Fn`.

Each step is an action with typed slots, for example `save {n} {choice}`. The action word of each step is a literal. A slot is an integer in a range (`int n 0 10`), one of a fixed set of choices (`one choice keep hold`), or a verified token (`value name`). `plan.of` and `plan.fill` refuse a malformed or duplicate declaration, an undeclared slot, and a choice that holds a space or a brace. Executing the plan fills slots and never adds, removes or reorders steps. A value that does not fit its slot is an error. Duplicate slot values are refused. A failed fill ends with a nonzero code. A bad plan file is reported with a message.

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

The command ended with 1. With a document `n=3` and `choice=keep` it printed:

```text
plan
save 3 keep
the document did not choose a step
```

`lyn --check` refuses a program that gives the document to `plan.of`:

```text
lyn: E340: `of` takes the name of a program, and here it gets what `read_file` brings from outside in unv.main at /tmp/lyn_plan_docs_1000/unv.lyn:4: a function that looks at it first, and whose head says >V[S,program], can let it in (in fn unv.main) at /tmp/lyn_plan_docs_1000/unv.lyn:5
```

A reader with `/io` cannot be called from a function that has no effects:

```text
lyn: E311: reader needs / io (in fn fx.go) at /tmp/lyn_plan_docs_1000/fx.lyn:8
  lyn fix FILE writes it in every function that needs it, up to main (lyn fix -n FILE: only says which)
```

An impure reader called straight from `main` still passes that `--check`, because `main` already has `/io`. `lyn plan --check` of that file printed:

```text
lyn: plan: reader returns Filled and has effects
```

`plan.of("{a} x\nvalue a")` is refused: the action word of a step must be a literal.

Test: `tests/cmd/plan_one.lyn`.
