# Bait data (#966)

When data leaks, a false value among the real ones says from where. `lyn bait` puts one in, runs the program and the modules it takes, and says each place where it left, in which function, and the way it came.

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
bait: notice: at total:15 a count or total went over rows that hold the bait (rows): the number is not real
bait: notice: at amount:7 the bait was made a number (sys.int): a total or count made of it has a value that is not real
bait: notice: at greet:11 a count or total went over rows that hold the bait (rows): the number is not real
bait: it left at greet:11 through print, in fn greet
  it came in at load:3: read_file /tmp/lyn_bait_2456983_1798648422/planted-customers.csv
  a count went over it at total:15: rows
  it was made a number at amount:7: sys.int
  a count went over it at greet:11: rows
  the functions that ran from where it came in to where it left: load, total, amount, greet, email
bait: places where it left: 1; where it went to another program: 0; where it was made a number: 1; counts over it: 2
bait: effectful calls left unwatched: none of the listed ones
bait: it only sees what happens inside programs in Lyn: the program and the modules it takes, not another program, a library through ffi, the kernel or a person
```

It ends with 1 when the bait left or went to another program, 0 when not, and 2 when it could not run the watched copy, when the program crashed or timed out, or when the usage is wrong.

`--dry` does not write files, delete files, or send requests. An effectful call that `--dry` cannot watch ends the run with 2.

## The bait

- `VALUE` is what is followed: a text that is in no real data, as `zed@trap.example`. `--also` follows one more, as the amount of a false row. For a bait of digits, `4242` is not found inside `14242`: a digit on either side is a boundary. A text bait is found inside a longer word: `user_zed` holds `zed`.
- `--plant DATA` puts `VALUE`, or `ROW` that has it, in the middle of the lines of a copy of DATA. The program reads the copy: each `ARG` that is DATA, and each read of that full path, is the copy. DATA does not change. Without `--plant`, the bait is already in the data.
- Each run uses a unique folder under `/tmp` (or `$TMPDIR`) and removes it after.

## How it sees it

It runs a copy of PROGRAM and of the modules beside it in which:

| Call | What the copy does |
|---|---|
| `read_file`, `sys.lines` | redirects the planted full path, and says where the bait came in |
| `sys.int`, `sys.float`, `sys.number`, `num.int`, `num.float`, `num.int_or`, `num.float_or` | a notice when a text with the bait is made a number |
| a loop over rows, or `len` of a list of rows, including a list of records | a notice when a count goes over a row that holds the bait |
| `print`, `sys.line`, `sys.say`, `sys.put`, `sys.fail`, `write_file`, `http_get`, `sql_eval` | says that it left, and where |
| `sys.unlink`, `sys.rename`, `sys.mkdir` | says that it left; `--dry` does not do them |
| `proc.run`, `proc.run_quiet`, `sh_eval` | says that it went to another program |
| each function, when it begins | is noted; a function that received the bait as `S` or `L[S]` is named |

Without `--dry`, each call does what it did, and the program gets what it got: the run is real, with the copy of the data. A file it writes is written, and what it sends is sent. Give it data and places of a test. With `--dry`, writes, deletes and requests are not done. The output of the program is shown as it gave it. A mark after `print` is not put on `sys.put`.

The place is `function:line` of the program or of the module. The way it came is where it came in, where it was made a number, and the functions that received the bait.

Calls left unwatched, when they appear: `ffi_call`, `ffi_callf`, `net.dial`, `net.say`, `web.fetch`, `web.save`, `proc.start`, `proc.leave`, `pg_eval`, `html_write`, `http.ask`. Every run lists which of those the program has.

## Totals and reports

A total or a count is made of numbers. The bait is a text when it comes in; where a text with it is made a number, there is a notice. A count of rows that hold the bait, including a loop `%x~xs{n=n+1}` and a list of records, also gets a notice: the number is not real. A report is something that leaves: each one with the bait is said, with its place.

## What it does not see

It only sees what happens inside programs in Lyn: the program and the modules it takes. What another program, a library through `ffi_call`, the kernel or a person does with the bait is not seen. A value that is made of the bait but no longer has its text (a hash of it, its letters in another order) is lost.

Test: `tests/cmd/bait_one.lyn`.
