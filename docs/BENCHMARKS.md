# Benchmarks

The numbers below are the measurement of 2026-12-23. This page does not measure them again. A clone of `tobbikz/Lyn` can run `lyn bench`. That command prints the times of the machine that runs it. It does not reprint the milliseconds of 2026-12-23 unless that machine is the one that was measured.

The `.lyn` table and the pack table are different claims. The pack table is not a result of a program in Lyn. The headline column is Lyn with `LYN_MEMO=0`. The long section below is the text of `main` 5ea408a, with the same numbers.

## Performance

![Lyn, C, and Rust, three bars](art/speed.svg)

![The same three bars, growing](art/speed.gif)

The overview adds the 30 programs that are not early exit. Lyn is 643.2 ms, C `-O3` is 1290.5 ms, and Rust is 1244.0 ms. A shorter bar is faster. The five early-exit rows are left out of that sum, because they skip work that C and Rust still do.

Each GIF below has three programs, except the last, which has the two that remain. The bars of one GIF use one scale.

![Programs 1 to 3](art/speed-01.gif)
![Programs 4 to 6](art/speed-02.gif)
![Programs 7 to 9](art/speed-03.gif)
![Programs 10 to 12](art/speed-04.gif)
![Programs 13 to 15](art/speed-05.gif)
![Programs 16 to 18](art/speed-06.gif)
![Programs 19 to 21](art/speed-07.gif)
![Programs 22 to 24](art/speed-08.gif)
![Programs 25 to 27](art/speed-09.gif)
![Programs 28 to 30](art/speed-10.gif)
![Programs 31 to 33](art/speed-11.gif)
![Programs 34 and 35](art/speed-12.gif)

The frames were joined with:

```bash
ffmpeg -framerate 8 -i f%03d.png -vf "split[s0][s1];[s0]palettegen=max_colors=16[p];[s1][p]paletteuse" docs/art/speed.gif
```

Two things — do not mix the claims:

| Path | What it is | vs C |
|------|------------|------|
| **`.lyn`** | `lyn file.lyn` or `lyn --aot`: the same machine code | Faster than C `-O3` in 33 of the 35 programs of the table below and the same in the two last ones, and faster than Rust `opt-level=3` in 34; the other ones are said there. Also against C and Rust made for the processor of the test, in 33 of the 35 |
| **Pack kernels** | Hand-written asm, outside of this repo (`$LYN_VAULT`) · #508 | Beats C++ and Rust on Top-10 (table of 2026-12-17). It says nothing about programs in Lyn |

Measured 2026-12-23, the best of 11 runs of each, 2 cores, start of the program included. Whole numbers of Lyn say when they do not fit and lists when a
place is not there; those of C and Rust as measured here do not say the first one. The programs are in `tests/bench`. The C is `gcc -O3` 13 and the Rust
`rustc -C opt-level=3` 1.97, the same algorithm by hand (the map: open addressing and FNV in C, `HashMap` in Rust).

A function of up to three whole numbers that only computes and calls itself from two places remembers its last answers. `LYN_MEMO=0` turns that off: the
second column says it. Five programs do less than what is written also without that memory, because the answer is seen before: the first one, `fib(38)`, the
pairs `i < j`, `ack` and the sum of the numbers. Those rows do not say how fast a loop goes:

| Program | Lyn | Lyn, `LYN_MEMO=0` | C `-O3` | Rust | C, native | Rust, native | Lyn / C | Lyn / Rust | Lyn / the best native |
|---|---|---|---|---|---|---|---|---|---|
| 100 million `x * 0.5 + 1.25` | 0.8 ms | same | 183.8 ms | 177.9 ms | 125.5 ms | 178.2 ms | 0.00 | 0.00 | 0.01 |
| `fib(38)`: recursion | 0.9 ms | 1.0 ms | 64.8 ms | 119.5 ms | 62.4 ms | 119.3 ms | 0.02 | 0.01 | 0.02 |
| count pairs `i < j`, 20,000 x 10,000 | 1.1 ms | same | 68.0 ms | 43.6 ms | 25.6 ms | 23.4 ms | 0.02 | 0.03 | 0.05 |
| `ack(2, 300)`, 400 times: recursion | 1.4 ms | 1.3 ms | 30.3 ms | 1.5 ms | 30.3 ms | 1.4 ms | 0.04 | 0.87 | 0.93 |
| random numbers (multiply, add, 31 bits) | 9.5 ms | same | 129.2 ms | 64.1 ms | 129.3 ms | 27.9 ms | 0.07 | 0.15 | 0.34 |
| build a text of 400,000 letters, two at a time, 20 times | 1.1 ms | same | 10.1 ms | 3.8 ms | 9.6 ms | 3.9 ms | 0.11 | 0.29 | 0.28 |
| go over a list of 100,000 records, 300 times | 9.0 ms | same | 49.6 ms | 41.5 ms | 48.0 ms | 37.7 ms | 0.18 | 0.22 | 0.24 |
| primes by division | 28.5 ms | same | 97.1 ms | 63.7 ms | 98.4 ms | 65.1 ms | 0.29 | 0.45 | 0.44 |
| 200 million `s + (i + i - i / 7)` | 44.9 ms | same | 137.7 ms | 127.3 ms | 137.5 ms | 93.9 ms | 0.33 | 0.35 | 0.48 |
| add what is between two numbers, less one for the others: 20,000, 1,000 times | 5.5 ms | same | 13.8 ms | 54.8 ms | 13.8 ms | 6.0 ms | 0.40 | 0.10 | 0.92 |
| `tak`: recursion | 3.3 ms | 21.6 ms | 53.1 ms | 84.0 ms | 53.0 ms | 83.7 ms | 0.41 | 0.26 | 0.41 |
| add a list of lists, 300 x 300, 2,000 times | 13.9 ms | same | 33.6 ms | 63.4 ms | 20.6 ms | 68.1 ms | 0.41 | 0.22 | 0.67 |
| biggest of a list, and a list of the even ones, 1,000 times | 8.7 ms | same | 21.0 ms | 13.4 ms | 13.6 ms | 10.7 ms | 0.41 | 0.65 | 0.81 |
| the same record with `fma` | 7.4 ms | same | 16.0 ms | 28.1 ms | 8.6 ms | 7.8 ms | 0.46 | 0.26 | 0.95 |
| go over a list of 1 million, 50 times | 9.6 ms | same | 20.3 ms | 19.7 ms | 18.7 ms | 19.0 ms | 0.47 | 0.49 | 0.51 |
| each record of a list with each other one, 2,000 x 2,000 | 2.1 ms | same | 4.4 ms | 4.7 ms | 2.4 ms | 3.5 ms | 0.48 | 0.45 | 0.88 |
| product of two lists of 10,000 numbers, 5,000 times | 9.1 ms | same | 19.0 ms | 24.2 ms | 10.5 ms | 10.8 ms | 0.48 | 0.38 | 0.87 |
| go over a list of 100,000 Floats and add them, 500 times | 18.1 ms | same | 32.8 ms | 33.0 ms | 32.8 ms | 33.2 ms | 0.55 | 0.55 | 0.55 |
| where is a number in a list of 20,000, 2,000 times | 7.6 ms | same | 13.2 ms | 13.3 ms | 13.1 ms | 13.3 ms | 0.58 | 0.57 | 0.58 |
| build a list of 200,000, 20 times | 2.1 ms | same | 3.6 ms | 4.7 ms | 3.1 ms | 4.5 ms | 0.58 | 0.45 | 0.68 |
| cut a text at its commas, and compare the pieces | 6.4 ms | same | 10.8 ms | 11.7 ms | 11.3 ms | 11.7 ms | 0.59 | 0.55 | 0.57 |
| Mandelbrot, 500 x 500 | 22.1 ms | same | 37.0 ms | 38.5 ms | 36.0 ms | 38.8 ms | 0.60 | 0.57 | 0.61 |
| sum of the numbers up to 1,000 million | 0.6 ms | same | 1.0 ms | 1.2 ms | 1.0 ms | 1.2 ms | 0.60 | 0.50 | 0.60 |
| count words in a map of 3,000 names, 900,000 times | 11.9 ms | same | 19.0 ms | 14.0 ms | 19.0 ms | 14.6 ms | 0.63 | 0.85 | 0.82 |
| greatest common divisors | 65.0 ms | same | 102.7 ms | 84.6 ms | 105.0 ms | 84.2 ms | 0.63 | 0.77 | 0.77 |
| letters of a text of 737,000, 100 times | 24.6 ms | same | 38.8 ms | 45.5 ms | 40.0 ms | 53.5 ms | 0.63 | 0.54 | 0.61 |
| a list where each number is the sum of those before it, 20,000, 1,000 times | 6.0 ms | same | 9.4 ms | 17.4 ms | 9.5 ms | 17.5 ms | 0.64 | 0.34 | 0.63 |
| Collatz: steps of each number | 135.0 ms | same | 209.3 ms | 158.8 ms | 206.1 ms | 154.1 ms | 0.65 | 0.85 | 0.88 |
| pi as a sum of fractions | 39.3 ms | same | 59.7 ms | 57.3 ms | 57.6 ms | 56.3 ms | 0.66 | 0.69 | 0.70 |
| a tree of calls, each one with another question | 1.9 ms | 16.0 ms | 22.9 ms | 37.0 ms | 22.7 ms | 33.2 ms | 0.70 | 0.43 | 0.70 |
| make a list of 100,000 records and add them, 20 times | 4.2 ms | same | 5.6 ms | 8.4 ms | 5.0 ms | 7.5 ms | 0.75 | 0.50 | 0.84 |
| eight queens | 1.1 ms | 1.3 ms | 1.7 ms | 1.7 ms | 1.7 ms | 1.7 ms | 0.76 | 0.76 | 0.76 |
| sum of the digits of 5 million numbers | 20.2 ms | same | 23.5 ms | 27.3 ms | 23.8 ms | 26.3 ms | 0.86 | 0.74 | 0.85 |
| 30 million `x * (1 - x) * 3.9` | 82.3 ms | same | 85.2 ms | 85.3 ms | 85.0 ms | 85.2 ms | 0.97 | 0.96 | 0.97 |
| a record that gets another one, 5 million times | 10.2 ms | same | 10.4 ms | 12.8 ms | 8.6 ms | 10.6 ms | 0.98 | 0.80 | 1.19 |

"Native" is C with `-march=native` and Rust with `target-cpu=native`: made for this very processor, that has four and eight numbers at a time (AVX2, AVX-512).
Lyn is the same file for all of them, and asks where it runs; it uses AVX2.

The three last columns are with `LYN_MEMO=0`. Up to 3% of difference is noise. Where Lyn does not win:

- The record that gets another one is a tie with C `-O3` here (2%), and 9% less than it on an i7-1355U. Each round waits for the one before it. Lyn makes the round in
  one step, that rounds once, as a guess, and beside it the two steps that the program says: where a bit is not the same, those are the ones that count. Which way is
  sooner depends on the processor, so both are measured with the first rounds and the rest is done with that one. The digits are those of C `-O3`. Native C does
  only the one step: it takes less and says other last digits (`-3.67605013500175e+108`, and it is `-3.67605013499969e+108`). Native C with `-ffp-contract=off`, that
  says the digits of the program, takes more than Lyn: 10.1 ms here, and 8.6 against 7.1 on the i7. A program in Lyn that wants that says it, `fma(a, b, c)`, and then it takes less than native C
  and native Rust, with the same digits as they.
- `x * (1 - x) * 3.9` is a tie with all of them: three steps that wait for one another, in all. The guess was tried here too, and it is wrong once in eight: slower.
- Measured again the same day with C written anew for the same algorithms, each answer compared with that of Lyn, and `LYN_MEMO=0`: of 37 programs, those of the table
  among them, Lyn is slower than C `-O3` in one (letters of a text) and the same in two (the record, and `x * (1 - x) * 3.9`). Against native C it is slower in three (go over a
  list of 1 million, the record, and the list of records) and the same in one. How the C is written changes that: #735 has the numbers.

What two of the numbers are, so that nobody takes them for what they are not. `x * 0.5 + 1.25` comes to 2.5 after some fifty rounds and stays there: Lyn sees that
a round left it as it was, to the last bit, and the ones that are left are over. C and Rust do the 100 million. While the number changes, each round takes the same as
native C: that is what the line of `3.9` is for. And in `ack` the 400 calls are the same one: Lyn and Rust make it once, C each time.

With another compiler and processor (gcc 11, i7-1355U) it is the same: C `-O3` wins in none of them, and native C only in the record without `fma`.

What does it: `src/host/x86_64/opt.S`, a compiler of loops and functions of numbers, of lists of numbers and of texts (ranges, inlining, registers, no
repeated work, some rounds at a time when one waits for another). What a loop only adds is worked out at once, as gcc and LLVM do; lists that are added,
filtered or made from another one, and the search of a divisor, go by fours and eights (`fsum.S`; AVX2, where the processor has it). Any other loop of
numbers whose rounds do not wait for one another, with `?` in it or not, that adds, counts, looks for the biggest, makes lists or takes random numbers, is
done sixteen rounds at a time, also when a list gets what the sum has in each round: what is supposed of its numbers is asked in each block, and the loop as
it was does what is left and says the errors. Floats are added with the same digits as one after another: `fsum.S` says why. `recs.S` writes loops another way
before that: a field is a variable, a list of records is a list for each field, also while it is made, and a function of a text or a record is written in the
loop that calls it. A loop that looks for a letter or a number asks for 64 or 16 at once where the next one is. `words.S` has the texts and the maps: a text
that grows is written at its end, and a map has an index. A loop of Floats whose rounds wait
for one another is done eight rounds in a row, with no copy that is not needed. What a loop supposes is asked before it, and the usual code is there when it is not so. A file made with
`--aot`, and the image of a command, have both: with FMA and without it; the processor where it runs says which.

`lyn build`, that makes Lyn with Lyn: 150 ms, and 905 before. The commands (`lyn cat`, `lyn grep`, `lyn wc`...) with a small file: half of the time of those
of GNU.

## Not in this repository

The pack table and the `$LYN_VAULT` commands below are not reproducible from a clone of this repository alone. This table is pack asm, not a result of a program in Lyn.

### Hot-path Top-10 (pack asm · fair three-way)

Same algorithms in **Lyn pack asm · C++ (`-O3`) · Rust (`opt-level=3`)** — wall (median of 7, `taskset -c 0`). Suite: [#508](https://github.com/tobbikz/Lyn/issues/508) · `f_speed_algo10_bench.sh`. Same N/algos. No C stand-in. Sieve = 5× reps.

**Δ%** = `(1 − lyn/other) × 100`. Positive = Lyn faster.

| KPI | Lyn | C++ | Rust | vs C++ | vs Rust | Verdict |
|-----|-----|-----|------|--------|---------|---------|
| **Compile loop** wall | ~21 ms | ~28 ms *(gcc)* | ~48 ms | **+25%** | **+56%** | win |
| **Compile loop** RSS | ~22 MB | ~38 MB | ~183 MB | **+42%** | **+88%** | win |
| **Ops binary size** | ~13 KB | ~27 KB | ~479 KB | **+52%** | **+97%** | win |
| **Hot kernels** | ratio &lt; 1.0 | baseline | baseline | **win** | **win** | win |
| **1 · Sort** | ~0.30 ms | ~1.76 ms | ~0.65 ms | **+83%** | **+53%** | win |
| **2 · Binary search** | ~3.85 ms | ~15.7 ms | ~5.11 ms | **+76%** | **+25%** | win |
| **3 · Hash map** | ~0.36 ms | ~2.65 ms | ~2.20 ms | **+87%** | **+84%** | win |
| **4 · BFS** | ~0.024 ms | ~0.033 ms | ~0.049 ms | **+28%** | **+51%** | win |
| **5 · DFS** | ~0.008 ms | ~0.047 ms | ~0.130 ms | **+83%** | **+94%** | win |
| **6 · Matmul** | ~0.21 ms | ~0.42 ms | ~0.42 ms | **+50%** | **+50%** | win |
| **7 · Sieve** ×5 | ~0.22 ms | ~0.63 ms | ~1.38 ms | **+65%** | **+84%** | win |
| **8 · String search** | ~2.13 ms | ~41.4 ms | ~4.68 ms | **+95%** | **+54%** | win |
| **9 · CRC32** | ~0.086 ms | ~7.73 ms | ~4.10 ms | **+99%** | **+98%** | win |
| **10 · SAXPY** | ~0.040 ms | ~0.062 ms | ~0.062 ms | **+36%** | **+36%** | win |

**All Top-10 win** vs C++ and Rust (strict `lyn < other`, median-of-7; 16/16 gate loops). This table is **pack asm**, not programs in Lyn.

```bash
"$LYN_VAULT/scripts/f_speed_algo10_bench.sh"
"$LYN_VAULT/scripts/f_lang_10_compile_lean.sh"
"$LYN_VAULT/scripts/f_speed_product_bench.sh"
"$LYN_VAULT/scripts/f_super_mem_bench.sh"
```

