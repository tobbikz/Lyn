# Examples: the programs of the documents (#950)

`lyn qa` runs `lyn examples`. Each ````lyn` program of `README.md` and `docs/` that has `f/main`, when the next fence is the output, is run and compared. A miss names the file and the line. A speed number with no command is listed. `tests/dogfood/verify_page.lyn` still runs `docs/VERIFY.md`, `docs/MATCH.md` and `std/README.md`. `tests/dogfood/syntax_reference.lyn` still runs `docs/SYNTAX.md`.

```bash
lyn examples
```

```text
examples: 45
bad: 0
bare: 0
```

A fixture whose ````lyn` program prints `hi` and whose output block says `ho`:

```text
/tmp/lync/old/s1110/exfail/docs/bad.md: 3: hi
examples: 1
bad: 1
bare: 0
```

The times of `docs/BENCHMARKS.md` are from `lyn bench`. `lyn examples --speed` runs `lyn bench` and a time more than twice the number on the page is a miss. That check is not part of each `lyn qa`.

Test: `tests/dogfood/docs_examples.lyn`, `tests/cmd/examples_one.lyn`.
