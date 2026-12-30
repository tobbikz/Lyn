# lyn review: what a change means (#997)

Agents write more code than a person can read. `lyn review OLD NEW` compares two files, or two folders file by file, and writes a short summary instead of 2,000 lines. Extra arguments, or a file against a folder, end with 2. `.git` and `target` are skipped. A binary file is `could not analyze`.

```
$ lyn review base mix
removed check: base/app.lyn:4: assert(n>0)
erased test: base/tests/app_test.lyn:2: // expect: 5
new effect: mix/app.lyn:17: w:=write_file("/tmp/lyn_review_doc","y")
changed function: port at base/app.lyn:3
changed function: main at base/app.lyn:16
not verified: mix/app.lyn:3: port changed and no test calls it
could not analyze: mix:1: what the programs print when they run, unless a test or a pure function of I is offered above
review: 7 lines; this is not a verdict. A person approves
```

## What each line is

Every line has a link, `file:line`, to the code that proves it: the old file for what was taken away, the new one for what came. Comparison is per function, so a check moved to another function is a removed check and a new line.

| Order | Line | When |
|---|---|---|
| 1 | `removed check` | `assert(`, `fail(`, `verify.`, `exit(1)`, `sys.fail(`, `@pre{`, `@post{`, a `^Err(`, or a guard `?cond{` (also when `{` is on the next line) is gone from that function |
| 2 | `erased test` | a test (`// expect:`) is gone, or one of its expected lines |
| 3 | `test made weaker` | a line of a test with `FAIL` or `assert(` is gone or changed, or a limit of a test was raised |
| 4 | `result changed` | an expected line of a test became another one: both are shown; or a pure function of `I` changed, and the line offers to run both versions on the same inputs |
| 5 | `new effect` | a new call that writes, erases, goes to the network, runs a program or calls C; or an effect that the head of a function did not declare |
| 6 | `new dependency` | a new `i/` |
| 7 | `changed function` | each function with a line that changed, once |
| 8 | `not verified` | `--check` of the new file failed, a changed function that no test calls, or a value from outside that reaches a place with no verifier |
| 9 | `could not analyze` | a file that is not Lyn and changed, a binary file, a removed file that is not Lyn, a call that review does not follow, and always: what the programs print when they run |

Removed checks and erased tests always come first. It never says "safe": the last line says that a person approves. A removed source file reports its removed checks and its functions.

## Measured: 20 changes with an error put on purpose

`tests/cmd/review_one.lyn` makes one program with a test, and 20 copies, each with one change: a removed `assert`, a removed `@pre`, a removed `sys.fail`, a removed guard, an erased test file, a changed expected line, a removed `FAIL` line of a test, a new write, a new dependency, an `assert` put in a comment, a `+` that became `-` (shown as a changed function, and as a pure function to run), a raised port limit, a test condition made false, an undeclared effect, a binary data file, a lowered port limit, an erased expected line, another changed expected line, a new `http_get`, and a moved `assert`.

Result, the one that the test checks against this line:

**planted 20, named 20, not shown 0**

The errors were written by who wrote the review, who knew what it looks for. This is not a measure on changes that it did not know: it is a floor of what it shows, not a rate of what it finds.

## What it does not do

- It compares functions as text. A result that changes without a change of a test is offered as a run of both versions, and is not itself executed here.
- Calls made by a name built at run time, and modules of `std` that changed inside, are not followed.

#946 is `lyn diff`; #962 is `lyn rehearse`; #963 shows effects that are declared and not used.
