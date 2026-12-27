# lyn review: what a change means (#997)

Agents write more code than a person can read. `lyn review OLD NEW` compares two files, or two folders file by file, and writes a short summary
instead of 2,000 lines.

```
removed check: base/app.lyn:4: assert(n>0)
erased test: base/tests/app_test.lyn:2: // expect: 5
new effect: mix/app.lyn:15: w:=write_file("/tmp/x","y")
changed function: port at base/app.lyn:4
changed function: main at mix/app.lyn:15
could not analyze: what the programs do when they run, and calls by a name that is made at run time
review: 5 lines; this is not a verdict. A person approves
```

## What each line is

Every line has a link, `file:line`, to the code that proves it: the old file for what was taken away, the new one for what came.

| Order | Line | When |
|---|---|---|
| 1 | `removed check` | a line with `assert(`, `fail(`, `verify.`, `exit(1)`, `debate.`, `contract.rows(` or `approve.ask(` is gone or changed |
| 2 | `erased test` | a test (`// expect:`) is gone, or one of its expected lines |
| 3 | `test made weaker` | a line of a test with `FAIL` or `assert(` is gone or changed |
| 4 | `result changed` | an expected line of a test became another one: both are shown |
| 5 | `new effect` | a new call that writes, erases, goes to the network, runs a program or calls C; or an effect that the head of a function did not declare |
| 6 | `new dependency` | a new `i/` |
| 7 | `changed function` | each function with a line that changed, once |
| 8 | `could not analyze` | a file that is not Lyn and changed, a file that is gone and is no test, and always: what the programs do when they run |

Removed checks and erased tests always come first. It never says "safe", "ok" or "approved": the last line says that a person approves.

## Measured: 20 changes with an error put on purpose

`tests/cmd/review_one.lyn` makes one program with a test, and 20 copies, each with one error of 15 kinds: a removed `assert`, a removed or
widened limit, a validation put in a comment, a removed `exit(1)`, a removed `verify`, an erased test file, an erased expected line, a changed
expected line, a check of a test removed or made always false, a new write, network call, program run and C call, an undeclared effect, a new
dependency, a guard that returns without `fail`, a `+` that became `-`, and a changed data file.

Result, the one that the test checks against this line:

**planted 20, named 17, only as a changed function 2, not analyzed 1, not shown 0**

- 17 are shown with the label that names the error.
- 2 are shown only as `changed function` with their link: the guard that returns `"nobody"` for an empty name, and `^a+b` that became `^a-b`.
  A person has to read those functions; the review does not know that they are wrong.
- 1 is shown only as `could not analyze`: the data file.

The errors were written by who wrote the review, who knew what it looks for. This is not a measure on changes that it did not know: it is a floor
of what it shows, not a rate of what it finds.

## What it does not do

- It compares lines, not meaning: a check moved to another function is a removed check and a new line.
- It does not run the programs, so a result that changes without a change of a test is not seen.
- Calls made by a name built at run time, and modules of `std` that changed inside, are not followed.

#946 is `lyn diff`; #962 is `lyn rehearse`; #963 shows effects that are declared and not used.
