# Bait data (#966)

When data leaks, a false value among the real ones says from where. `lyn bait` puts one in, runs the program and the modules it takes, and says each place where
it left, in which function, and the way it came.

```
lyn bait [--plant DATA [--row ROW]] [--also VALUE].. [--dry] [-t SECONDS] VALUE PROGRAM [ARG..]
```

```
$ lyn bait --plant customers.csv --row "Zed Trap,zed@trap.example,4242" --also 4242 zed@trap.example shop.lyn customers.csv
bait: Zed Trap,zed@trap.example,4242 is at line 3 of a copy of customers.csv; customers.csv is as it was
total 4492
rows 6
hello ana@example.org
hello zed@trap.example
hello bo@example.org
hello cy@example.org
zed@trap.example
bait: notice: at amount:11 the bait was made a number (sys.int): a total or count made of it has a value that is not real
bait: notice: at count:33 a count or total went over rows that hold the bait (len): the number is not real
bait: notice: at count:34 a count or total went over rows that hold the bait (len): the number is not real
bait: it left at greet:22 through print, in fn greet
  it came in at load:6: read_file /tmp/lyn_bait_1000/planted-customers.csv
  it was made a number at amount:11: sys.int
  a count went over it at count:33: len
  a count went over it at count:34: len
  the functions that ran from where it came in to where it left: load, total, real, amount, count, greet, email
bait: it left at spill:3 through print, in fn spill
  it came in at load:6: read_file /tmp/lyn_bait_1000/planted-customers.csv
  it was made a number at amount:11: sys.int
  a count went over it at count:33: len
  a count went over it at count:34: len
  the functions that ran from where it came in to where it left: load, total, real, amount, count, greet, email, spill
bait: it left at report:27 through write_file mailing.txt, in fn report
  it came in at load:6: read_file /tmp/lyn_bait_1000/planted-customers.csv
  it was made a number at amount:11: sys.int
  a count went over it at count:33: len
  a count went over it at count:34: len
  the functions that ran from where it came in to where it left: load, total, real, amount, count, greet, email, spill, report
bait: at notify:30 it went to another program (proc.run /bin/true), in fn notify: what that program does with it is not seen
bait: places where it left: 3; where it went to another program: 1; where it was made a number: 1; counts over it: 2
bait: it only sees what happens inside programs in Lyn: the program and the modules it takes, not another program, a library through ffi, the kernel or a person
```

It ends with 1 when the bait left or went to another program, 0 when not, and 2 when it could not run the watched copy.

`--dry` does not write files or send requests. The same shop with `--dry` still names `write_file mailing.txt`, and `mailing.txt` is not written.

## The bait

- `VALUE` is what is followed: a text that is in no real data, as `zed@trap.example`. `--also` follows one more, as the amount of a
  false row. `4242` is not found inside `14242`: the bait is a whole token, with letters and digits on neither side.
- `--plant DATA` puts `VALUE`, or `ROW` that has it, in the middle of the lines of a copy of DATA. The program reads the copy: each
  `ARG` that is DATA, and each `"DATA"` text of the program, is the copy. DATA does not change. Without `--plant`, the bait is already
  in the data.

## How it sees it

It runs a copy of PROGRAM and of the modules beside it in which:

| Call | What the copy does |
|---|---|
| `read_file`, `sys.lines` | says where the bait came in |
| `sys.int`, `sys.float`, `sys.number`, `num.int`, `num.float` | a notice when a text with the bait is made a number |
| `len`, `str_len` | a notice when a count or a length goes over a row that holds the bait |
| `print`, `sys.line`, `sys.say`, `sys.put`, `write_file`, `http_get`, `sql_eval` | says that it left, and where |
| `proc.run`, `proc.run_quiet`, `sh_eval` | says that it went to another program |
| each function, when it begins | is noted, in order, for the way it came |

Without `--dry`, each call does what it did, and the program gets what it got: the run is real, with the copy of the data. A file it writes is written,
and what it sends is sent. Give it data and places of a test. With `--dry`, writes and requests are not done. The output of the program is shown as it gave it.

The place is `function:line` of the program or of the module. The way it came is where it came in, where it was made a number, and the functions that ran
from there to where it left: those ran between, but not each of them had the bait.

## Totals and reports

A total or a count is made of numbers. The bait is a text when it comes in; where a text with it is made a number, there is a notice.
A count of rows that hold the bait (`len(rows)`) also gets a notice: the number is not real. A report is something that leaves: each one with the bait is said, with its place.

## What it does not see

It only sees what happens inside programs in Lyn: the program and the modules it takes. What another program, a library through `ffi_call`, the kernel or a person does with the bait is
not seen. A value that is made of the bait but no longer has its text (a hash of it, its letters in another order) is lost.

Test: `tests/cmd/bait_one.lyn`.
