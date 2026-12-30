# Witness: who wrote a function, and which tests approved it (#936)

`lyn witness FILE FN` shows the witnesses of one function: who wrote it, as declared, its hash, and the tests that passed and ran it
with that hash. `lyn witness FILE` shows each function, and how many have a valid approval.

The sample of `tests/cmd/witness_one.lyn` printed:

```
$ lyn witness --approve calc.lyn total --author Ana total_test.lyn half_test.lyn wrong_test.lyn
total_test.lyn: it passed, and ran total
half_test.lyn: it passed, and did not run total: it is not a witness
wrong_test.lyn: it did not pass (FAIL): it is not a witness
kept in calc.lyn.witness: total with hash 0aa261f087bc, by Ana (person, declared), 1 witnesses
$ lyn witness calc.lyn total
total (calc.lyn:2), hash 0aa261f087bc
  author: Ana, a person (declared, not proved: there is no signature)
  approved: total_test.lyn passed and ran it, 0 days ago, with this hash
  approval: valid
```

`--agent` says that an agent wrote it. It ends with 0 when the approval is valid, and with 1 when it is not.

## How a test becomes a witness

Each test runs with a watched copy of FILE (`std/source.lyn`), where each function says when it begins. A test is a witness when it
passes (it ends with 0, and gives what its `// expect:` says, or says no `FAIL`) and the function ran in it.

## A change takes the approval away

The book, `FILE.witness`, keeps for the function the hash (SHA-256) of its text, its head and its body, the hash of the functions it
calls, and of each test. When the text of the function is not the same, the approval goes:

```
  approval removed: total changed after it was approved (hash 0aa261f087bc then, cf5c5b4a2a9b now): approve it again
```

A change of a function that it calls also takes the approval away. A change of another function of the file that it does not call
does not touch it. A test that changed, or that is not there, is not a witness any more.

## What this does not prove

- The author is declared, not proved: there is no signature, and anybody can write any name.
- The book is a file: whoever can write it can write another hash. It shows that the function changed, not who changed the book.
- A test that passed proves what it checks, and nothing more: a weak test is a weak witness.

Test: `tests/cmd/witness_one.lyn`.
