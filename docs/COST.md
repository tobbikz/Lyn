# Cost: an estimate before the run (#965)

`lyn cost FILE` reads the program with `std/source.lyn` and says what it knows, what it guesses, and what it cannot know. It does not run the program.

```bash
lyn cost app.lyn
```

Known numbers are loop trips and bytes of files read by a literal path. Trips come from `range()`, from a list literal, and from a bounded `@` loop whose start, step and limit are known. Nested loops multiply. Calls are followed from `main`. A function called twice is counted twice; only recursion is unknown. A constant that is reassigned is dropped. Constant arguments are passed to a callee. The size of a file is taken with `stat`; the file is not read.

A loop without a known end is `unknown`, not a number. The unknown line names the source line and the reason. When something is unknown, the totals say `at least`.

Guesses are memory and time, with units. Memory follows allocations of `range`, list literals, `push` and reads. Time is calibrated against a measured loop in `lyn cost` itself.

On this tree, `lyn cost` of a program with `%i~range(0,4)` printed:

```text
known: trips 4
known: bytes 0 bytes
guess: memory 48 bytes
guess: time 1 ms
unknown: none
the estimate is not the run
```

The run printed `4` and `0` (the program counted its own trips and bytes). Nested `%i~range(0,3)` around `%j~range(0,4)` printed `known: trips 15`. A loop `@i<n` whose `n` is `len(args())` printed:

```text
known: at least trips 0
known: at least bytes 0 bytes
guess: at least memory 0 bytes
guess: at least time 1 ms
unknown: line 5: a loop without a known end
the estimate is not the run
```

## The error of the estimate

`tests/cmd/cost_one.lyn` runs eight programs that count their own trips and bytes, then compares those counts with `lyn cost`. On this tree the test printed `qa-note: error trips 0 bytes 0` and this table:

| program | estimated trips / run | estimated bytes / run |
|---|---|---|
| p1.lyn `%i~range(0,4)` | 4 / 4 | 0 / 0 |
| p2.lyn nested `range(0,3)` and `range(0,4)` | 15 / 15 | 0 / 0 |
| p3.lyn `@i<3` from 0 step 1 | 3 / 3 | 0 / 0 |
| p4.lyn `read_file` of a 4-byte file | 0 / 0 | 4 / 4 |
| p5.lyn a function called twice | 4 / 4 | 0 / 0 |
| p6.lyn a list literal of 3 | 3 / 3 | 0 / 0 |
| p7.lyn a one-line loop that reads the file twice | 2 / 2 | 8 / 8 |
| p8.lyn a callee given the constant 5 | 5 / 5 | 0 / 0 |

Time stays a guess. The test does not treat a timing difference as a trip or byte error.

## What it does not see

A path that is computed when the program runs, a function given as a value, and a call made from a text. Those stay unknown, with the line and the reason.

Test: `tests/cmd/cost_one.lyn`.
