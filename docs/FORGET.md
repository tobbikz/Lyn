# Forget: all that a program computed from one piece of data (#947)

When the data of a person have to be erased, `lyn forget PROGRAM SOURCE VALUE` lists what PROGRAM computed from SOURCE, inside of what Lyn
follows: the files that it writes with what it read from there. A file that has VALUE is a copy; one that does not is a total, that counts it
without saying it.

```
$ lyn forget report.lyn clients.csv Ana
from report.lyn:13 (main.rows reads clients.csv)
  total: total.txt is computed from clients.csv and does not say it: it counts it, and has to be computed again
  copy: big.csv has it in line 1
  source: clients.csv has it in line 2, 4
  also: other.txt has it, and does not come from clients.csv as far as Lyn follows: look at it yourself; it is not erased
it cannot see: backups and copies of these files, other programs that read them, what was already sent or printed, and what is kept in memory or in a database
it does not say that this is enough for any law
nothing was erased: --yes erases, after you read this list
```

Where the program sends what it read (`http_get`, `web.fetch`, `proc.run`..), the line says `sent: line 4 (http_get): what was sent cannot be
called back from here`. A file whose name is computed when the program runs is `not followed`.

## A person accepts first

Without `--yes` nothing is erased. With `--yes`:

1. the lines of SOURCE with VALUE are taken out;
2. PROGRAM runs again, so that it computes the copies and the totals again without them;
3. a file of the list that still has VALUE (the program did not write it again) loses its lines with it;
4. it says `no file of the list has it now`.

## How it follows

`source.follow` (`docs/SOURCE.md`) from the name that `read_file(SOURCE)` gives: assignments, loops (`%r~rows{`), matches, calls and
returns, to each `write_file` whose path is written in the program (or a name given a written text).

## What it cannot see, and the law

It cannot see backups and copies of these files, other programs that read them, what was already sent or printed, what is kept in memory
or in a database, and a value that a file keeps and that another program reads again. It does not say that this is enough for any law.

Test: `tests/cmd/forget_one.lyn`.
