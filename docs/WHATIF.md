# What if: change one value and see what moves (#948)

`lyn whatif FILE NAME=VALUE [ARG..]` runs FILE as it is and with the value that `NAME:=` gives changed to VALUE, and shows before and
after for each result that moved: each line of what it prints, each file it would write, and how it ends.

```
m/prices
i/sys
f/tax(sub:I,rate:I)>I{^sub*rate/100}
f/main()>U/io,fs{
  sub:=0
  #sys.int(str_trim(read_file("/tmp/wi/data.txt"))){Some(v)>{sub=v} None>{sub=0}}
  rate:=21
  t:=tax(sub,rate)
  print(str_concat("subtotal ",str_int(sub)))
  print(str_concat("tax ",str_int(t)))
  print(str_concat("total ",str_int(sub+t)))
  w:=write_file("/tmp/wi/report.txt",str_concat("total ",str_int(sub+t)))
}
```

With `100` in `/tmp/wi/data.txt`:

```
$ lyn whatif prices.lyn rate=25
prices.lyn:7: rate := 21  ->  25
moved: line 2 of the output: before tax 21 / after tax 25
moved: line 3 of the output: before total 121 / after total 125
moved: /tmp/wi/report.txt: before total 121 / after total 125
3 results moved, 2 did not
neither run wrote, sent or started anything (LYN_SHADOW); prices.lyn is as it was
```

- NAME is the name of a `NAME:=` in FILE. When more than one function gives it a value, it asks which one (`question: which one? n is
  given a value in a.n (line 3), main.n (line 7)`) and ends with 2: say `FN.NAME=VALUE`.
- VALUE is Lyn: `25`, `"Lima"`, `[1,2]`. When it does not fit there, `lyn --check` says why and nothing runs.

## Nothing acts in either run

Both runs are copies, in a folder of their own:

1. `write_file` and `http_get` go to `std/whatif.lyn`, which writes and sends nothing, and says in the output what would have been
   written, so that a file is one more result to compare.
2. Both run with `LYN_SHADOW=1`. When the program has been checked and is about to run, `gc.S` gives the kernel a filter (seccomp)
   that says no (`EPERM`) to: `open` and `openat` to write, create, truncate or append; `creat`; erasing, renaming, linking, `mkdir`,
   `rmdir`, `truncate`, `chmod`, `chown`, times and extended attributes of files; `fork`, `vfork`, `execve`, and `clone` of anything
   that is not a thread of the same process; `socket`; `kill`, `tkill`, `pidfd_send_signal`; `ptrace` and writing into another
   process; `io_uring`; `bpf`; `mount` and the other calls of the administrator; `TIOCSTI`; and any call that is not of x86-64. A
   filter cannot be taken back; if the kernel does not take it, nothing runs. So `proc.run`, `ffi_call` and the std modules cannot
   act either.

The program reads its data as it is. The test checks that the data, the file that it would write, FILE itself and the folder are as they
were after it.

## What it does not do

It changes one value of the text, not the data that the program reads. A result that changes every time (the clock, chance) moves in
each run. A program started by FILE does not start.

Test: `tests/cmd/whatif_one.lyn`.
