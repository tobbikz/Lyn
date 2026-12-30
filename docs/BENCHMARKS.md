# Benchmarks

Faster than C `-O3` in 33 of 35. The last two are the same. 2026-12-23. `LYN_MEMO=0`.

The `.lyn` table and the pack GIF are different claims. Pack is not a program in Lyn.

LYN_MEMO remembers the last answers of a small function that only computes and calls itself. `LYN_MEMO=0` turns that memory off. The Lyn column is that.

## Performance

![Lyn, C, and Rust, three bars](art/speed.svg)

![Programs 1 to 3](art/speed-01.png)

![Programs 4 to 6](art/speed-02.png)

![Programs 7 to 9](art/speed-03.png)

![Programs 10 to 12](art/speed-04.png)

![Programs 13 to 15](art/speed-05.png)

![Programs 16 to 18](art/speed-06.png)

![Programs 19 to 21](art/speed-07.png)

![Programs 22 to 24](art/speed-08.png)

![Programs 25 to 27](art/speed-09.png)

![Programs 28 to 30](art/speed-10.png)

![Programs 31 to 33](art/speed-11.png)

![Programs 34 and 35](art/speed-12.png)

Five programs are early exit: the first one, `fib(38)`, the pairs `i < j`, `ack`, and the sum of the numbers. Those rows do not say how fast a loop goes.

| Program | Lyn | C | Rust |
|---|---|---|---|
| 100 million `x * 0.5 + 1.25` | 0.8 ms | 183.8 ms | 177.9 ms |
| `fib(38)`: recursion | 1.0 ms | 64.8 ms | 119.5 ms |
| count pairs `i < j`, 20,000 x 10,000 | 1.1 ms | 68.0 ms | 43.6 ms |
| `ack(2, 300)`, 400 times: recursion | 1.3 ms | 30.3 ms | 1.5 ms |
| random numbers (multiply, add, 31 bits) | 9.5 ms | 129.2 ms | 64.1 ms |
| build a text of 400,000 letters, two at a time, 20 times | 1.1 ms | 10.1 ms | 3.8 ms |
| go over a list of 100,000 records, 300 times | 9.0 ms | 49.6 ms | 41.5 ms |
| primes by division | 28.5 ms | 97.1 ms | 63.7 ms |
| 200 million `s + (i + i - i / 7)` | 44.9 ms | 137.7 ms | 127.3 ms |
| add what is between two numbers, less one for the others: 20,000, 1,000 times | 5.5 ms | 13.8 ms | 54.8 ms |
| `tak`: recursion | 21.6 ms | 53.1 ms | 84.0 ms |
| add a list of lists, 300 x 300, 2,000 times | 13.9 ms | 33.6 ms | 63.4 ms |
| biggest of a list, and a list of the even ones, 1,000 times | 8.7 ms | 21.0 ms | 13.4 ms |
| the same record with `fma` | 7.4 ms | 16.0 ms | 28.1 ms |
| go over a list of 1 million, 50 times | 9.6 ms | 20.3 ms | 19.7 ms |
| each record of a list with each other one, 2,000 x 2,000 | 2.1 ms | 4.4 ms | 4.7 ms |
| product of two lists of 10,000 numbers, 5,000 times | 9.1 ms | 19.0 ms | 24.2 ms |
| go over a list of 100,000 Floats and add them, 500 times | 18.1 ms | 32.8 ms | 33.0 ms |
| where is a number in a list of 20,000, 2,000 times | 7.6 ms | 13.2 ms | 13.3 ms |
| build a list of 200,000, 20 times | 2.1 ms | 3.6 ms | 4.7 ms |
| cut a text at its commas, and compare the pieces | 6.4 ms | 10.8 ms | 11.7 ms |
| Mandelbrot, 500 x 500 | 22.1 ms | 37.0 ms | 38.5 ms |
| sum of the numbers up to 1,000 million | 0.6 ms | 1.0 ms | 1.2 ms |
| count words in a map of 3,000 names, 900,000 times | 11.9 ms | 19.0 ms | 14.0 ms |
| greatest common divisors | 65.0 ms | 102.7 ms | 84.6 ms |
| letters of a text of 737,000, 100 times | 24.6 ms | 38.8 ms | 45.5 ms |
| a list where each number is the sum of those before it, 20,000, 1,000 times | 6.0 ms | 9.4 ms | 17.4 ms |
| Collatz: steps of each number | 135.0 ms | 209.3 ms | 158.8 ms |
| pi as a sum of fractions | 39.3 ms | 59.7 ms | 57.3 ms |
| a tree of calls, each one with another question | 16.0 ms | 22.9 ms | 37.0 ms |
| make a list of 100,000 records and add them, 20 times | 4.2 ms | 5.6 ms | 8.4 ms |
| eight queens | 1.3 ms | 1.7 ms | 1.7 ms |
| sum of the digits of 5 million numbers | 20.2 ms | 23.5 ms | 27.3 ms |
| 30 million `x * (1 - x) * 3.9` | 82.3 ms | 85.2 ms | 85.3 ms |
| a record that gets another one, 5 million times | 10.2 ms | 10.4 ms | 12.8 ms |

## Pack

Pack asm, not a program in Lyn. [#508](https://github.com/tobbikz/Lyn/issues/508). 2026-12-17.

![Pack Top-10](art/pack.gif)
