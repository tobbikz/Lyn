# Bait data (#966)

When data leaks, a false value among the real ones says from where. `lyn bait` puts one in, runs the program, and says each place where
it left, in which function, and the way it came.

```
lyn bait [--plant DATA [--row ROW]] [--also VALUE].. [-t SECONDS] VALUE PROGRAM [ARG..]
```

```
$ lyn bait --plant customers.csv --row "Zed Trap,zed@trap.example,4242" --also 4242 zed@trap.example shop.lyn customers.csv
bait: Zed Trap,zed@trap.example,4242 is at line 3 of a copy of customers.csv; customers.csv is as it was
total 4492
hello ana@example.org
hello zed@trap.example
hello bo@example.org
hello cy@example.org
bait: notice: at amount:10 the bait was made a number (sys.int): a total or count made of it has a value that is not real
bait: it left at greet:21 through print, in fn greet
  it came in at load:5: read_file /tmp/lyn_bait_1000/planted-customers.csv
  it was made a number at amount:10: sys.int
  the functions that ran from where it came in to where it left: load, total, real, amount, greet, email
bait: it left at report:26 through write_file /tmp/mailing.txt, in fn report
  ...
bait: at notify:29 it went to another program (proc.run /bin/true), in fn notify: what that program does with it is not seen
bait: places where it left: 2; where it went to another program: 1; where it was made a number: 1
bait: it only sees what happens inside programs in Lyn: the program itself, not what its modules do inside, nor another program, a library through ffi, the kernel or a person
```

It ends with 1 when the bait left or went to another program, 0 when not, and 2 when it could not run the watched copy.

## The bait

- `VALUE` is what is followed: a text that is in no real data, as `zed@trap.example`. `--also` follows one more, as the amount of a
  false row: a number of the bait should be one that real data does not have inside it either (`4242` is also inside `14242`).
- `--plant DATA` puts `VALUE`, or `ROW` that has it, in the middle of the lines of a copy of DATA. The program reads the copy: each
  `ARG` that is DATA, and each `"DATA"` text of the program, is the copy. DATA does not change. Without `--plant`, the bait is already
  in the data.

## How it sees it

It runs a copy of PROGRAM in which:

| Call | What the copy does |
|---|---|
| `read_file`, `sys.lines` | says where the bait came in |
| `sys.int`, `sys.float`, `sys.number`, `num.int`, `num.float` | a notice when a text with the bait is made a number |
| `print`, `sys.line`, `sys.say`, `sys.put`, `write_file`, `http_get`, `sql_eval` | says that it left, and where |
| `proc.run`, `proc.run_quiet`, `sh_eval` | says that it went to another program |
| each function, when it begins | is noted, in order, for the way it came |

Each call does what it did, and the program gets what it got: the run is real, with the copy of the data. A file it writes is written,
and what it sends is sent. Give it data and places of a test. The output of the program is shown as it gave it.

The place is `function:line` of PROGRAM. The way it came is where it came in, where it was made a number, and the functions that ran
from there to where it left: those ran between, but not each of them had the bait.

## Totals and reports

A total or a count is made of numbers. The bait is a text when it comes in; where a text with it is made a number, there is a notice.
A total made after it has a value that is not real. A report is something that leaves: each one with the bait is said, with its place.
A count of rows that never makes a number of the bait (`len(rows)`) has no notice.

## What it does not see

It only sees what happens inside programs in Lyn, and of those only PROGRAM itself: what a module that it takes does inside is not
watched, only the calls of PROGRAM. What another program, a library through `ffi_call`, the kernel or a person does with the bait is
not seen. A value that is made of the bait but no longer has its text (a hash of it, its letters in another order) is lost.

Test: `tests/cmd/bait_one.lyn`.
