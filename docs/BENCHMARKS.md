# Benchmarks

Faster than C `-O3` in 35 of 35. 2026-12-23. `LYN_MEMO=0`.

LYN_MEMO remembers the last answers of a small function that only computes and calls itself. `LYN_MEMO=0` turns that memory off. The Lyn column is that. With that memory off, a row can still be faster than C because the optimizer asks less. Each Lyn / C below 0.10 is marked on the row: work avoided.

`fib(38)` with `LYN_MEMO=0` stays near 1 ms because `src/host/x86_64/opt.S` writes a function that calls itself into itself, up to 4 times (`odeep` at line 19143, `oinl` at line 3164), and a call whose arguments were already asked is not made again (line 2241). On this tree, `tests/bench/fib.lyn` with `LYN_MEMO=0` printed `39088169` and the median of 7 runs was 1.3 ms. Five runs with `LYN_OPT=0` printed the same `39088169` and the median was 1983.0 ms. The 38 is not folded away: `fib` of `38` read from the arguments, with `LYN_MEMO=0`, printed `39088169` and the median of 7 runs was 2.0 ms; seven runs with `LYN_OPT=0` printed the same answer and the median was 2108.5 ms. The other four rows below 0.10 keep their answers with `LYN_OPT=0` and take longer: the float loop median 1.3 ms and 730.0 ms, the pairs 2.9 ms and 177.3 ms, `ack` 1.9 ms and 1485.9 ms, the random numbers 7.5 ms and 342.4 ms.

## Performance

![Lyn, C, and Rust, three bars](art/speed.svg)

| | |
|---|---|
| ![Program 1](art/speed-01.png) | ![Program 2](art/speed-02.png) |
| ![Program 3](art/speed-03.png) | ![Program 4](art/speed-04.png) |
| ![Program 5](art/speed-05.png) | ![Program 6](art/speed-06.png) |
| ![Program 7](art/speed-07.png) | ![Program 8](art/speed-08.png) |
| ![Program 9](art/speed-09.png) | ![Program 10](art/speed-10.png) |
| ![Program 11](art/speed-11.png) | ![Program 12](art/speed-12.png) |
| ![Program 13](art/speed-13.png) | ![Program 14](art/speed-14.png) |
| ![Program 15](art/speed-15.png) | ![Program 16](art/speed-16.png) |
| ![Program 17](art/speed-17.png) | ![Program 18](art/speed-18.png) |
| ![Program 19](art/speed-19.png) | ![Program 20](art/speed-20.png) |
| ![Program 21](art/speed-21.png) | ![Program 22](art/speed-22.png) |
| ![Program 23](art/speed-23.png) | ![Program 24](art/speed-24.png) |
| ![Program 25](art/speed-25.png) | ![Program 26](art/speed-26.png) |
| ![Program 27](art/speed-27.png) | ![Program 28](art/speed-28.png) |
| ![Program 29](art/speed-29.png) | ![Program 30](art/speed-30.png) |
| ![Program 31](art/speed-31.png) | ![Program 32](art/speed-32.png) |
| ![Program 33](art/speed-33.png) | ![Program 34](art/speed-34.png) |

<table>
<tr>
<td colspan="2"><img src="art/speed-35.png" alt="Program 35" width="100%"></td>
</tr>
</table>

## Details

| Program | Lyn | C | Rust |
|---|---|---|---|
| 100 million `x * 0.5 + 1.25` (work avoided) | 0.8 ms | 183.8 ms | 177.9 ms |
| `fib(38)`: recursion (work avoided) | 1.0 ms | 64.8 ms | 119.5 ms |
| count pairs `i < j`, 20,000 x 10,000 (work avoided) | 1.1 ms | 68.0 ms | 43.6 ms |
| `ack(2, 300)`, 400 times: recursion (work avoided) | 1.3 ms | 30.3 ms | 1.5 ms |
| random numbers (multiply, add, 31 bits) (work avoided) | 9.5 ms | 129.2 ms | 64.1 ms |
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
