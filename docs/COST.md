# Cost: an estimate before the run (#965)

`lyn cost FILE` reads the program with `std/source.lyn` and says what it knows, what it guesses, and what it cannot know. It does not run the program.

```bash
lyn cost app.lyn
```

Known numbers are loop trips and bytes of files read by a literal path. Trips come from `range()`, from a list literal, and from a bounded `@` loop whose start, step and limit are known. Statements are read wherever they stand on the line, so a loop that does not start the line still counts. Nested loops multiply. Calls are followed from `main`, including a local module beside the file. A function called twice is counted twice; only recursion is unknown. A constant that is reassigned is dropped. Constant arguments are passed to a callee and stay known. The size of a file is taken with `stat`; the file is not read.

A loop without a known end is `unknown`, not a number. A conditional increment or a second increment in an `@` loop is unknown. The unknown line names the source line and the reason. When something is unknown, the totals say `at least`.

Work under `?` is a guess: the trips of that branch are a range. Guesses are also memory and time, with units. Memory follows allocations of `range`, list literals, `push` and reads. Time is calibrated against a measured loop in `lyn cost` itself; the loop grows until it takes measurable time.

On this tree, `lyn cost` of a program with `%i~range(0,4)` printed:

```text
known: trips 4
known: bytes 0 bytes
guess: memory 48 bytes
guess: time 1 ms
unknown: none
the estimate is not the run
```

The run printed `4` and `0` (the program counted its own trips and bytes). Nested `%i~range(0,3)` around `%j~range(0,4)` printed `known: trips 15`. A one-line loop `t:=0 %i~range(0,1000){t=t+i}` printed `known: trips 1000`. A loop `@i<n` whose `n` is `len(args())` printed:

```text
known: at least trips 0
known: at least bytes 0 bytes
guess: at least memory 0 bytes
guess: at least time 1 ms
unknown: line 5: a loop without a known end
the estimate is not the run
```

A branch `?n>0{ %i~range(0,4){...} }` printed `known: trips 0` and `guess: trips 0 to 4`.

## The error of the estimate

`tests/cmd/cost_one.lyn` runs eight programs that count their own trips and bytes, then compares those counts with `lyn cost`. The same test then runs three programs with a branch, a data-dependent loop and a growing list, measures guessed memory, allocated KB, guessed time and wall against `lyn prof`, and fails unless this page contains the guessed memory, the allocated KB, the guessed time and the published error. On this tree the known programs had trip error 0 and byte error 0. The realistic programs are below.

published error: memory 1863174 bytes, time 1.19 ms

The memory error is the sum of the absolute differences between the guessed bytes and the allocated column of `lyn prof`, converted at 1024 bytes per KB. The time error is the sum of the absolute differences between the guessed milliseconds and the wall times in the table. The wall times are of that one `lyn prof` run. The estimate of allocations is not the allocator of the run, and a loop whose bound is `len(args())` stays unknown.

| program | estimated trips / run | estimated bytes / run |
|---|---|---|
| p1.lyn `%i~range(0,4)` | 4/4 | 0/0 |
| p2.lyn nested `range(0,3)` and `range(0,4)` | 15/15 | 0/0 |
| p3.lyn `@i<3` from 0 step 1 | 3/3 | 0/0 |
| p4.lyn `read_file` of a 4-byte file | 0/0 | 4/4 |
| p5.lyn a function called twice | 4/4 | 0/0 |
| p6.lyn a list literal of 3 | 3/3 | 0/0 |
| p7.lyn a one-line loop that reads the file twice | 2/2 | 8/8 |
| p8.lyn a callee given the constant 5 | 5/5 | 0/0 |

| program | cost memory | lyn prof allocated | cost time | lyn prof wall |
|---|---|---|---|---|
| r1.lyn a branch, a loop of 200000 and a 16000-byte read | 1616016 bytes | 15.7 KB | 1 ms | 0.55 ms |
| r2.lyn `@i<n` with `n` from `len(args())` | 0 bytes | 0.1 KB | 1 ms | 0.45 ms |
| r3.lyn a list grown with 20000 `push` | 480016 bytes | 211.8 KB | 1 ms | 0.81 ms |

Time stays a guess. The test matches guessed memory, allocated KB and guessed time with the live run, and the published error with the live memory error and with the time error of this table. The test measures the live wall of each program. The page records the wall of one `lyn prof` run. A timing difference stays separate from the trip and byte error of the eight known programs.

## What it does not see

A path that is computed when the program runs, a function given as a value, a call into a module that is not beside the file, `http_get` and other reads whose size is not a file of known length, and a call made from a text. Those stay unknown, with the line and the reason.

Test: `tests/cmd/cost_one.lyn`.
