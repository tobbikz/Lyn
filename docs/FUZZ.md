# Fuzz: damaged programs (#793, #561)

`lyn fuzz [-s SEED] [N]` takes programs of ours, damages them by chance, and gives each one to `lyn --check`, `lyn --fmt` and, one of each four, `lyn easy`. An error is fine. A signal, an internal error, and a `--check` that does not end are not.

A program that can touch no file, no network and no other program runs too. When `--check` takes it, its answer has to be the same with `LYN_OPT=0`.

```bash
lyn fuzz            # 200 programs
lyn fuzz 20000      # more
lyn fuzz -s 77 1    # only the program number 77, that is always the same one
```

`lyn fuzz 200` printed:

```text
fuzz ok: 200 damaged programs, 76 of them run too
```

It took 2.4 seconds on 2 cores. A damage takes a piece out, writes it twice, cuts the program, puts a letter or a word of the language in it, repeats `(` 3,000 times, changes two pieces of place, or brings a piece of another program. Each program gets from one to four.

One that is wrong is made as short as it can be, and printed with its number. First of all go the ones that were wrong once: they are written in `tools/cmd/fuzz.lyn`.

## What it found

The first 90,000 found this, and all of it is right now:

| What | Before |
|---|---|
| `P{n:nope(1)}`, `nope(1).n`, `nope(1)(2)` | `--check` did not look inside: a function that does not exist, other arguments, and an effect that the head does not say, all passed |
| `string h = 1` in the easy form | it passed, and `h` was a number |
| `one(\|\|0)`, `list_map(xs,\|a,b\|a)` | a closure where a number is asked, or that takes 2 values and gets 1, was seen only when it ran |
| `h = try half(n)`, when `half` cannot give that | in the easy form, `--check` did not end |

`tests/dogfood/check_inside.lyn` has them. `tests/dogfood/fuzz_check.lyn` runs `lyn fuzz 400`, and 40 in Windows, where a program takes longer to start.

## Functions against a slow one

`tests/dogfood/by_chance.lyn` asks the functions of texts, numbers, lists and maps the same as a simple one that goes letter by letter, with values made by chance. `LYN_TRY=20000 LYN_SEED=1 lyn tests/dogfood/by_chance.lyn` runs more.
