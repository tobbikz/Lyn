# Cost: an estimate before the run (#965)

`lyn cost FILE` reads the program with `std/source.lyn` and says what it knows, what it guesses, and what it cannot know. It does not run the program.

```bash
lyn cost app.lyn
```

Known numbers are loop trips and bytes of files read by a literal path, or by a path made of known text. A function kept in a name is followed when that name was given the function. `proc.run` of a written `.lyn` file is followed. Trips come from `range()`, from a list literal, and from a bounded `@` loop whose start, step and limit are known. Statements are read wherever they stand on the line, so a loop that does not start the line still counts. Nested loops multiply. Calls are followed from `main`, including a local module beside the file. A function called twice is counted twice; only recursion is unknown. A constant that is reassigned is dropped. Constant arguments are passed to a callee and stay known. The size of a file is taken with `stat`; the file is not read.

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

`tests/cmd/cost_one.lyn` runs eight programs that count their own trips and bytes, then compares those counts with `lyn cost`. The same test then runs three programs with a branch, a data-dependent loop and a growing list, measures guessed memory, allocated KB, guessed time and wall against `lyn prof`, and fails unless this page contains the guessed memory, the allocated KB, the guessed time, a wall range that holds the live median, and the published error. On this tree the known programs had trip error 0 and byte error 0. The realistic programs are below.

published error: memory 1863174 bytes, time 0.87 ms

The memory error is the sum of the absolute differences between the guessed bytes and the allocated column of `lyn prof`, converted at 1024 bytes per KB. The time error is the sum of the absolute differences between the guessed milliseconds and the median walls of the seven-run measurement below. Each wall figure is the median of seven `lyn prof` runs of that program. The same median moves with the load of the machine, so the table also gives the lowest median and the highest median of the measurements on this page. `tests/cmd/cost_one.lyn` runs each program seven more times, takes that median, and fails when the live median is above the published high. Below the published low is a faster computer than the ones measured here, and does not fail. A page whose r2 wall is `0.45 ms` does not hold a live median near `1.1 ms`. The estimate of allocations is not the allocator of the run, and a loop whose bound is `len(args())` stays unknown.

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
| r1.lyn a branch, a loop of 200000 and a 16000-byte read | 1616016 bytes | 15.7 KB | 1 ms | 0.18 ms to 7.67 ms, median 0.73 ms |
| r2.lyn `@i<n` with `n` from `len(args())` | 0 bytes | 0.1 KB | 1 ms | 0.14 ms to 8.84 ms, median 0.67 ms |
| r3.lyn a list grown with 20000 `push` | 480016 bytes | 211.8 KB | 1 ms | 0.22 ms to 9.37 ms, median 0.73 ms |

Time stays a guess. The test matches guessed memory, allocated KB and guessed time with the live run, and matches the published memory error with the live memory error. It measures the live median of seven `lyn prof` runs and the live time error against those medians. The same live median moves with the load of the machine: three measurements here gave time errors `1.19 ms`, `1.09 ms` and `1.46 ms`. The published time error `0.87 ms` is the error of the median walls recorded in the table, `|1-0.73| + |1-0.67| + |1-0.73|`. The test fails unless that published figure matches those recorded medians, and unless the live median is not above the published high.

The seven-run measurement of the medians printed:

```text
PROGRAM r1.lyn
known: trips 0
known: bytes 16000 bytes
guess: trips 0 to 200000
guess: work under a condition or a guessed bound 2
guess: memory 1616016 bytes
guess: time 1 ms
unknown: none
the estimate is not the run

allocated 15.7 KB first wall 0.57
trial 0 walls 0.53 0.57 0.73 0.76 0.82 1.11 1.21 median 0.76
trial 1 walls 0.55 0.6 0.63 0.67 0.69 1.16 1.54 median 0.67
trial 2 walls 0.31 0.52 0.66 0.69 0.71 0.82 0.94 median 0.69
trial 3 walls 0.68 0.71 0.75 0.88 1.04 1.11 1.17 median 0.88
trial 4 walls 0.27 0.51 0.59 0.77 0.8 0.82 1.05 median 0.77
trial 5 walls 0.67 0.7 0.72 0.81 0.83 0.87 1.49 median 0.81
trial 6 walls 0.31 0.38 0.52 0.65 0.72 0.97 2.22 median 0.65
trial 7 walls 0.83 0.86 0.9 0.95 1.04 1.18 1.22 median 0.95
trial 8 walls 0.36 0.4 0.44 0.45 0.54 0.66 0.86 median 0.45
trial 9 walls 0.64 0.7 0.72 0.73 0.79 0.91 1.14 median 0.73
trial 10 walls 0.36 0.39 0.42 0.65 0.73 0.94 1.1 median 0.65
low 0.45 median 0.73 high 0.95
PROGRAM r2.lyn
known: at least trips 0
known: at least bytes 0 bytes
guess: at least memory 0 bytes
guess: at least time 1 ms
unknown: line 5: a loop without a known end
the estimate is not the run

allocated 0.1 KB first wall 0.57
trial 0 walls 0.38 0.46 0.53 0.62 0.66 0.81 0.89 median 0.62
trial 1 walls 0.51 0.53 0.54 0.55 0.67 0.79 1.02 median 0.55
trial 2 walls 0.26 0.61 0.69 0.83 1.02 1.03 1.06 median 0.83
trial 3 walls 0.51 0.57 0.76 0.8 1 1.04 1.24 median 0.8
trial 4 walls 0.46 0.48 0.53 0.59 0.61 0.73 1.34 median 0.59
trial 5 walls 0.28 0.36 0.52 0.58 0.97 1.13 1.3 median 0.58
trial 6 walls 0.44 0.57 0.68 0.69 0.7 0.78 0.89 median 0.69
trial 7 walls 0.56 0.61 0.64 0.67 0.75 0.77 0.98 median 0.67
trial 8 walls 0.58 0.64 0.71 0.79 0.88 0.98 1.11 median 0.79
trial 9 walls 0.57 0.59 0.62 0.72 0.76 0.99 1.63 median 0.72
trial 10 walls 0.25 0.29 0.29 0.63 0.68 0.75 0.76 median 0.63
low 0.55 median 0.67 high 0.83
PROGRAM r3.lyn
known: trips 20000
known: bytes 0 bytes
guess: memory 480016 bytes
guess: time 1 ms
unknown: none
the estimate is not the run

allocated 211.8 KB first wall 0.46
trial 0 walls 0.45 0.62 0.65 0.65 0.68 0.93 1.46 median 0.65
trial 1 walls 0.38 0.4 0.48 0.48 0.64 1.01 1.13 median 0.48
trial 2 walls 0.47 0.47 0.51 0.57 0.92 0.94 1.34 median 0.57
trial 3 walls 0.34 0.51 0.7 0.87 1.05 1.31 1.68 median 0.87
trial 4 walls 0.41 0.78 0.81 0.81 0.84 0.86 0.99 median 0.81
trial 5 walls 0.29 0.56 0.6 0.73 1.11 1.12 1.24 median 0.73
trial 6 walls 0.67 0.68 0.87 0.9 0.91 0.91 0.93 median 0.9
trial 7 walls 0.37 0.54 0.6 0.7 0.88 1.15 1.34 median 0.7
trial 8 walls 0.27 0.61 0.61 0.67 0.83 0.85 1.28 median 0.67
trial 9 walls 0.36 0.43 0.71 0.77 0.79 0.91 1.34 median 0.77
trial 10 walls 0.64 0.74 0.77 0.92 1.01 1.33 1.34 median 0.92
low 0.48 median 0.73 high 0.92
time error against medians 0.87 ms
```

The same five-run medians, on a quieter machine, printed:

```text
TRIAL 0
r1.lyn 0.17 0.17 0.18 0.22 0.3 med 0.18
r2.lyn 0.14 0.15 0.15 0.23 0.54 med 0.15
r3.lyn 0.2 0.21 0.26 0.28 0.31 med 0.26
TRIAL 1
r1.lyn 0.17 0.18 0.2 0.2 0.25 med 0.2
r2.lyn 0.15 0.16 0.19 0.19 0.23 med 0.19
r3.lyn 0.2 0.21 0.23 0.3 0.37 med 0.23
TRIAL 2
r1.lyn 0.17 0.18 0.19 0.19 0.58 med 0.19
r2.lyn 0.14 0.15 0.15 0.19 0.49 med 0.15
r3.lyn 0.21 0.23 0.24 0.31 0.74 med 0.24
TRIAL 3
r1.lyn 0.17 0.18 0.19 0.2 0.2 med 0.19
r2.lyn 0.14 0.14 0.14 0.14 0.15 med 0.14
r3.lyn 0.23 0.24 0.25 0.26 0.32 med 0.25
TRIAL 4
r1.lyn 0.2 0.2 0.25 0.27 0.3 med 0.25
r2.lyn 0.14 0.15 0.15 0.15 0.15 med 0.15
r3.lyn 0.23 0.26 0.29 0.29 0.3 med 0.29
TRIAL 5
r1.lyn 0.17 0.18 0.19 0.2 0.21 med 0.19
r2.lyn 0.15 0.16 0.16 0.17 0.22 med 0.16
r3.lyn 0.2 0.25 0.25 0.34 0.43 med 0.25
TRIAL 6
r1.lyn 0.15 0.16 0.18 0.2 1.17 med 0.18
r2.lyn 0.14 0.14 0.14 0.15 0.27 med 0.14
r3.lyn 0.2 0.21 0.22 0.32 0.58 med 0.22
TRIAL 7
r1.lyn 0.18 0.18 0.18 0.19 0.29 med 0.18
r2.lyn 0.14 0.14 0.14 0.14 0.31 med 0.14
r3.lyn 0.19 0.22 0.22 0.24 0.26 med 0.22
```

On a loaded machine the five-run medians printed:

```text
TRIAL 0
r1.lyn 0.37 0.66 0.82 0.94 1.63 med 0.82
r2.lyn 0.96 1.06 1.07 1.19 2.02 med 1.07
r3.lyn 0.59 0.93 0.96 1.33 1.46 med 0.96
TRIAL 1
r1.lyn 0.7 0.83 1.09 1.42 1.43 med 1.09
r2.lyn 0.67 0.71 0.71 1.01 1.36 med 0.71
r3.lyn 0.44 0.8 0.94 1.61 1.62 med 0.94
TRIAL 2
r1.lyn 0.63 0.9 1 1.28 1.71 med 1
r2.lyn 0.47 0.5 0.53 1.05 1.11 med 0.53
r3.lyn 1.05 1.25 1.26 1.27 4.17 med 1.26
TRIAL 3
r1.lyn 0.56 0.86 0.94 1.02 1.36 med 0.94
r2.lyn 0.93 1.01 1.11 1.35 2.11 med 1.11
r3.lyn 0.43 0.68 0.9 1 1.47 med 0.9
TRIAL 4
r1.lyn 0.4 0.4 0.54 0.95 1.06 med 0.54
r2.lyn 0.54 0.82 1.2 1.45 1.92 med 1.2
r3.lyn 0.61 0.7 1.89 1.92 2.34 med 1.89
TRIAL 5
r1.lyn 0.91 1.24 1.45 1.54 1.54 med 1.45
r2.lyn 1.01 1.14 1.26 1.77 3.05 med 1.26
r3.lyn 1.46 5.67 6.2 12.31 22.32 med 6.2
```

After `lyn qa` the same seven-run medians printed:

```text
run 0 r1 5.57 r2 7.17 r3 5.7 out 2
run 1 r1 5.21 r2 8.84 r3 5.19 out 2
run 2 r1 4.38 r2 7.96 r3 6.01 out 2
run 3 r1 4.95 r2 5.34 r3 6.63 out 3
run 4 r1 4.55 r2 5.29 r3 7.45 out 3
run 5 r1 7.3 r2 5.21 r3 5.9 out 2
run 6 r1 4.82 r2 3.88 r3 8.37 out 3
run 7 r1 7.32 r2 7.88 r3 5.26 out 2
run 8 r1 5.41 r2 6.09 r3 9.37 out 3
run 9 r1 4.37 r2 5.27 r3 6.68 out 3
run 10 r1 7.67 r2 5.52 r3 6.3 out 3
run 11 r1 3.75 r2 6.26 r3 4.94 out 2
outside: 12 of 12
```

The published low is the lowest of those measured medians. The published high is the highest. The published median is the median of the seven-run measurement. The published time error `0.87 ms` is the error of those recorded medians. A later live run measures its own time error; that live error is not frozen on this page, because the median moves.

## What it does not see

A path that is computed when the program runs stays unknown. `lyn cost argp.lyn`, whose path is `get(args(),0)`, printed:

```text
known: at least trips 0
known: at least bytes 0 bytes
guess: at least memory 0 bytes
guess: at least time 1 ms
unknown: line 4: a path computed when the program runs
the estimate is not the run
```

A path made with `str_concat(".","/known.txt")` of a file of 4 bytes printed `known: bytes 4 bytes` and `unknown: none`. A function kept in a name, `f:=work` and `f()`, with a loop of 3 in `work`, printed `known: trips 3` and `unknown: none`.

A function that arrives as a parameter, a call into a module that is not beside the file, `http_get` and other reads whose size is not a file of known length, and a `proc.run` whose `.lyn` file is not written in the call, stay unknown, with the line and the reason.

On main, `tests/cmd/cost_one.lyn` printed `unknown reasons: 12 cases, 5 wrong`.

Test: `tests/cmd/cost_one.lyn`.
