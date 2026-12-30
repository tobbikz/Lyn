# The same rand seed prints the same (#1050)

`rand.seed(n)` starts the generator. Two runs with the same seed print the same output. `seed.require(n, a, b)` is true when the two texts are the same. When they differ it prints `seed N: the two runs differ` and gives false.

A program that seeds 7 and prints two values from 1 to 1000 printed the same two lines on two runs. On this machine those lines were `765` and `334`, on `main` `41dc531` and on this tree. A different seed may print something else. The test does not require that.

`tests/dogfood/seed_same.lyn` printed:

```text
same seed
other seed may differ
seed 7: the two runs differ
mismatch names the seed
```

On `main` that test is not there, and `std/seed.lyn` is not there: `lyn tests/dogfood/seed_same.lyn` cannot open the file. The two runs above already matched on `main`. This change adds the test that names the seed when they do not.
