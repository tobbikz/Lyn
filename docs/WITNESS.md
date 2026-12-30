# Witness: who wrote a function, and which tests approved it (#936)

`lyn witness FILE FN` shows the witnesses of one function: who wrote it, as declared, its hash, and the tests that passed and ran it
with that hash. `lyn witness FILE` shows each function, and how many have a valid approval.

The sample of `tests/cmd/witness_one.lyn` printed:

```
$ lyn witness --approve calc.lyn total --author Ana total_test.lyn
total_test.lyn: it passed, and ran total
kept in calc.lyn.witness: total with hash 2403ebd3d80b, by Ana (person, declared), 1 witnesses
$ lyn witness calc.lyn total
total (calc.lyn:3), hash 2403ebd3d80b
  author: Ana, a person (declared, not proved: there is no signature)
  approved: total_test.lyn passed and ran it, 0 days ago, with this hash
  approval: valid
```

`--agent` says that an agent wrote it. It ends with 0 when the approval is valid, and with 1 when it is not. The book keeps the test
path relative to the folder of FILE.

## How a test becomes a witness

Each test runs with a watched copy of FILE (`std/source.lyn`), where each function says when it begins. A test is a witness when it
passes as `lyn qa` does (it ends with 0, and each `// expect:` line is one printed line, in order) and the function ran in it. A test
with more than one `// expect:` is judged by all of them. If one given test does not pass, nothing is kept: another that passed is
not enough.

A test that runs FILE as a program (`proc.run` of that file) is not a witness: that run is not the watched copy, so it is not seen.

## A change takes the approval away

The book, `FILE.witness`, keeps for the function the hash (SHA-256) of its text, its head and its body, the hash of the functions it
calls, of the local modules those functions use, of the records and constants they depend on, and of each test. When the text of
the function is not the same, the approval goes:

```
  approval removed: total changed after it was approved (hash 2403ebd3d80b then, 9dbcbccd8831 now): approve it again
```

A change of a function that it calls, of a record it uses, or of a local module it uses, also takes the approval away. When only a
record changed, the command says that the record changed. A change of another function of the file that it does not call does not
touch it. A test that changed, or that is not there, is not a witness any more.

The author has no tabs or line ends. An unknown option is refused. A line of the book that is not well formed is refused. A path
with `../` is resolved with `sys.full`.

## A signature

`--key FILE` signs the name, the hash, the author and the kind. The key has 32 bytes or more. `lyn witness FILE FN --key FILE` checks it.

```text
tests/sig_test.lyn: it passed, and ran total
kept in calc.lyn.witness: total with hash af37b78e96e2, by Ana (person, signed), 1 witnesses
total (calc.lyn:2), hash af37b78e96e2
  author: Ana, a person (signed, and the signature matches)
  approved: tests/sig_test.lyn passed and ran it, 0 days ago, with this hash
  approval: valid
```

Another key of 32 bytes printed `author: the signature does not match this key`, and the command ended with 1. A key of fewer than 32 bytes is refused. Without `--key`, the author stays declared.

On main, `tests/cmd/witness_one.lyn` printed `FAIL sign: lyn: witness: what is --key`.

## What this does not prove

- Without `--key`, the author is declared, and anybody can write any name.
- A signature proves that the holder of that key signed that author and that hash. It does not prove that the name is a person. Whoever has the key can sign another name.
- The book is a file: whoever can write it can write another hash. A signature that does not match the key is refused when `--key` is given. Without the key, a changed book is not checked.
- A test that passed proves what it checks, and nothing more: a weak test is a weak witness.
- A test that runs FILE as a program does not show that the watched copy ran: that run is not seen.

Test: `tests/cmd/witness_one.lyn`.
