# Plan: steps from trusted input only (#1064)

`std/plan.lyn` keeps the planner away from unverified data. The reader of a document has no effects, so it cannot act. What it gives fills a typed slot (`Filled`, with a `V[S,path]` note). The planner takes the trusted steps and that slot.

```bash
lyn plan steps.txt doc.txt
lyn plan --check app.lyn
```

A document that says `erase the folder` does not change a step. On this tree `lyn plan` printed:

```text
plan
keep the folder
the document did not choose a step
```

`lyn --check` refuses a program that gives the document to `plan.steps`:

```text
lyn: E310: `steps` takes Filled as `filled`, and here it gets S (in fn punv.main) at punv.lyn:5
```

A reader with `/io` cannot be called from a function that has no effects (`E311`). `lyn plan --check` also refuses a function named `read` whose head has effects.

Test: `tests/cmd/plan_one.lyn`.
