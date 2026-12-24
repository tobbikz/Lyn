# How to work on Lyn

How to build, test, search and debug is in [docs/QA_DEBUG.md](docs/QA_DEBUG.md). Here are only the rules, that the owner has decided.

1. **Correct before fast.** A fast program that is wrong is wrong. The faults of the optimizer that were known are closed (#831); from now on an optimization enters
   only with an automatic comparison against the simple path, and with 0 differences:

   ```bash
   LYN_TRY=100000 LYN_SEED=5000 lyn tests/dogfood/two_paths.lyn    # programs at random, as always and with LYN_OPT=0
   ```

   If those programs do not have what the optimization changes, teach `two_paths.lyn` to write it, in the same change.
2. **Only `.lyn` and our own `.S`.** No other language, and no library of somebody else. `tests/dogfood/only_lyn.lyn` looks at it, and its lists only get shorter.
3. **General, never for one product.** What is made with Lyn does not bend it. If a program needs something, ask what all programs need.
4. **Each fix has a test that fails before it** and passes after it. It says in one line what went wrong and which issue it is.
5. **`lyn qa` before each commit.** There is no CI, and that is a decision: who makes the change runs the tests and says what came out.
6. **`tests/bench` before and after**, in the same computer and in turns, one and the other. No program may get slower. If one does, say it.
7. **One branch for each theme, from `main`.** No pull request on top of another one.
8. **A claim comes with the command that shows it.** "Faster", "the same", "fixed": with what was run and what it said. What was not tried is said too.
9. **A change of the syntax starts with a short design**, with examples. The owner says yes before there is code.

What can be used to attack somebody goes by [SECURITY.md](SECURITY.md).
