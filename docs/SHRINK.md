# Shrink: the effects that the tests did not use (#963)

Programs say more effects than they use. `lyn shrink FILE [TEST...]` runs the tests with a watched copy of FILE and names, for each function,
each effect of its head that they did not use.

```bash
lyn shrink app.lyn small_test.lyn       # the tests that use app.lyn
lyn shrink tool.lyn                     # FILE has main: it is the program that runs
lyn shrink --yes app.lyn small_test.lyn # writes the heads of the proposal
```

```
save /fs: not used in these tests; line 4 (write_file, did not run in them) asks for it
save /net: not used in these tests, and no line of save asks for it
twice /fs: not used in these tests; line 9 (save says it, and did not use it in them) asks for it
twice /net: not used in these tests, and no line of twice asks for it
quiet /io: not used in these tests, and no line of quiet asks for it
proposal: save /io,fs,net -> /io,fs
proposal: twice /io,fs,net -> /io,fs
proposal: quiet /io -> 
nothing was changed: --yes writes the proposal
```

It says "not used in these tests", never that an effect is not needed: other tests may use it. When a line that the tests did not reach asks for
the effect, it says which line: to take that effect away, a test has to reach that line and show that it is not wanted, or the line has to go.

## How

1. FILE has to pass `lyn --check` as it is.
2. Each call in a function that asks for an effect is found: a function of the language (the effect is what `lyn --check` asks for when
   it is called from a function without effects), a function of a module (the effects of its head), or a function of FILE.
3. The watched copy (`std/source.lyn`, `docs/SOURCE.md`) has `source.note("ran\t4\t7"); ` just before each of those calls, after the `{`
   of its block or at the start of its statement, and `source.enter("save"); ` when each function begins. The lines keep their numbers.
   A call with no such place on its line counts as run when its function ran: that can only say that more was used.
4. The tests run with the copy in place of FILE; when a test gives another output with the copy, the line says so.
5. A function used an effect when a call that asks for it ran, or when it called a function of FILE that used it.
6. The proposal is each head with only what its lines ask for, with the heads of its callees as they would be.

## It changes nothing without a person

Without `--yes` it writes nothing. With `--yes` it writes the proposal, runs `lyn --check` and the tests again, and puts FILE back as it was
when the check fails or a test gives something else.

## What it does not see

Effects of calls in a text that runs (`proc.run([lyn,...])`), of functions given as values, and of other files. A test that does not run is
not counted.

Test: `tests/cmd/shrink_one.lyn`.
