# lyn review: what a change means (#997)

Agents write more code than a person can read. `lyn review OLD NEW` compares two files, or two folders file by file, and writes a short summary
instead of 2,000 lines.

```
$ lyn review base mix
removed check: base/app.lyn:3: assert(n>0)
erased test: base/tests/app_test.lyn:2: // expect: 5
new effect: mix/app.lyn:7: w:=write_file("/tmp/x","y")
changed function: port at base/app.lyn:3
changed function: main at base/app.lyn:6
not verified: what the programs do when they run, calls by a name that is made at run time, and values from outside that no test opened
could not analyze: what the programs do when they run, and calls by a name that is made at run time
review: 5 lines; this is not a verdict. A person approves
```

## What each line is

Every line has a link, `file:line`, to the code that proves it: the old file for what was taken away, the new one for what came.

| Order | Line | When |
|---|---|---|
| 1 | `removed check` | a line with `assert(`, `fail(`, `verify.`, `exit(1)`, `debate.`, `contract.rows(` or `approve.ask(` is gone or changed; or a guard that returns early (`?cond{^`) is gone |
| 2 | `erased test` | a test (`// expect:`) is gone, or one of its expected lines |
| 3 | `test made weaker` | a line of a test with `FAIL` or `assert(` is gone or changed |
| 4 | `result changed` | an expected line of a test became another one: both are shown; or a `+` became a `-` |
| 5 | `new effect` | a new call that writes, erases, goes to the network, runs a program or calls C; or an effect that the head of a function did not declare |
| 6 | `new dependency` | a new `i/` |
| 7 | `changed function` | each function with a line that changed, once |
| 8 | `not verified` | a value from outside that reaches a place with no verifier, as far as `source.follow` sees |
| 9 | `could not analyze` | a file that is not Lyn and changed, a file that is gone and is no test, and always: what the programs do when they run |

Removed checks and erased tests always come first. It never says "safe", "ok" or "approved": the last line says that a person approves. It always says what is not verified.

## Measured: 20 changes with an error put on purpose

`tests/cmd/review_one.lyn` makes one program with a test, and 20 copies, each with one error of 15 kinds: a removed `assert`, a removed or
widened limit, a validation put in a comment, a removed `exit(1)`, a removed `verify`, an erased test file, an erased expected line, a changed
expected line, a check of a test removed or made always false, a new write, network call, program run and C call, an undeclared effect, a new
dependency, a guard that returns without `fail`, a `+` that became `-`, and a changed data file.

Result, the one that the test checks against this line:

**planted 20, named 19, only as a changed function 0, not analyzed 1, not shown 0**

- 19 are shown with the label that names the error.
- 0 are shown only as `changed function`.
- 1 is shown only as `could not analyze`: the data file.

The errors were written by who wrote the review, who knew what it looks for. This is not a measure on changes that it did not know: it is a floor
of what it shows, not a rate of what it finds.

## What it does not do

- It compares lines, not meaning: a check moved to another function is a removed check and a new line.
- It does not run the programs, so a result that changes without a change of a test is not seen, unless a `+` became a `-` on the same line.
- Calls made by a name built at run time, and modules of `std` that changed inside, are not followed.

#946 is `lyn diff`; #962 is `lyn rehearse`; #963 shows effects that are declared and not used.
