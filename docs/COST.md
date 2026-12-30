# Cost: an estimate before the run (#965)

`lyn cost FILE` reads the program with `std/source.lyn` and says what it knows, what it guesses, and what it cannot know. It does not run the program.

```bash
lyn cost app.lyn
```

Known numbers are loop trips and bytes of files read by a literal path. Trips come from `range()` and from a bounded `@` loop whose limit is a constant or a name bound to a constant. Nested loops multiply. Calls are followed from `main`. The size of a file is taken with `stat`; the file is not read.

A loop without a known end is `unknown`, not a number.

Guesses are memory and time. They follow the known trips and bytes. They are not the run.

On this tree, `lyn cost` of a program with `%i~range(0,4)` and `read_file` of a 4-byte file printed:

```text
known: trips 4
known: bytes 4
guess: memory 132
guess: time 1
unknown: none
the estimate is not the run
```

The run printed `6` (the sum of `0+1+2+3`). Nested `%i~range(0,3)` around `%j~range(0,4)` printed `known: trips 15` (3 outer trips, then 12 inner trips). A loop `@i<n` whose `n` is `len(args())` printed `unknown: a loop without a known end`.

## The error of the estimate

`tests/cmd/cost_one.lyn` compares the estimate with the real run on several programs. Trip counts and bytes are exact. `lyn qa` printed `qa: error trips 0 bytes 0 time_ms 14`. Time is a guess; that `time_ms` is the absolute difference on that run. Timing assertions stay loose so the test is stable.

## What it does not see

A path that is computed when the program runs, a function given as a value, and a call made from a text. Those stay unknown.

Test: `tests/cmd/cost_one.lyn`.
