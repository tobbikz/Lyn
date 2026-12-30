# Examples: the programs of the documents (#950)

`lyn qa` runs `lyn examples`. Each ```lyn program of `README.md` and `docs/` that has `f/main`, when the next fence is the output, is run in a folder of its own and compared, line by line. A miss names the file and the line, and the line that was printed against the line the page says. A program that ends with a run-time error is run too, and its error is compared. A speed number with no command beside it is listed; that listing does not fail `lyn qa`. `tests/dogfood/verify_page.lyn` still runs `docs/VERIFY.md`, `docs/MATCH.md` and `std/README.md`. `tests/dogfood/syntax_reference.lyn` still runs `docs/SYNTAX.md`. The test asks for at least 40 programs, so a later page can add one.

```bash
lyn examples
```

```text
docs/QA_DEBUG.md:382: a speed number without its command: A second connection to the same server goes on from the first one (TLS 1.3, `psk_dhe_ke`): new keys, and no certificates nor signatures; from 17 to 5 ms with a
examples: 48
bad: 0
bare: 1
```

A fixture whose ```lyn program prints `hi` and whose output block says `ho`:

```text
docs/bad.md:3: line 1 of its output is `hi` and the page says `ho`
examples: 1
bad: 1
bare: 0
```

The times of `docs/BENCHMARKS.md` are from `lyn bench`. `lyn examples --speed` runs `lyn bench` with `LYN_MEMO=0`, matches each row by the benchmark name, and a time more than twice the number on the page is a miss. If no row matched, `--speed` fails. `--bench-text FILE` reads a saved `lyn bench` listing instead of running it; `tests/cmd/examples_one.lyn` uses that. That check is not part of each `lyn qa`. Units `ms`, `us` and `ns` are read. A command is a `lyn` invocation named near the number, not any line that happens to contain the letters `lyn `.

Test: `tests/dogfood/docs_examples.lyn`, `tests/cmd/examples_one.lyn`.
