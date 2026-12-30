# What if: change one value and see what moves (#948)

`lyn whatif FILE NAME=VALUE [ARG..]` runs FILE as it is and with the value that `NAME:=` gives changed to VALUE, and shows before and
after for each result that moved: each line of what it prints, each file it would write, and how it ends.

```
m/prices
i/sys
f/tax(sub:I,rate:I)>I{^sub*rate/100}
f/main()>U/io,fs{
  sub:=0
  #sys.int(str_trim(read_file("/tmp/lync/old/s1114/wi2/data.txt"))){Some(v)>{sub=v} None>{sub=0}}
  rate:=21
  t:=tax(sub,rate)
  print(str_concat("subtotal ",str_int(sub)))
  print(str_concat("tax ",str_int(t)))
  print(str_concat("total ",str_int(sub+t)))
  w:=write_file("/tmp/lync/old/s1114/wi2/report.txt",str_concat("total ",str_int(sub+t)))
}
```

With `100` in the data file:

```
$ lyn whatif /tmp/lync/old/s1114/wi2/prices.lyn rate=25
/tmp/lync/old/s1114/wi2/prices.lyn:7: rate := 21  ->  25
moved: line 2 of the output: before tax 21 / after tax 25
moved: line 3 of the output: before total 121 / after total 125
moved: /tmp/lync/old/s1114/wi2/report.txt: before total 121 / after total 125
3 results moved, 2 did not, 0 unstable
neither run wrote, sent or started anything (confine); /tmp/lync/old/s1114/wi2/prices.lyn is as it was
```

- NAME is the name of a `NAME:=` in FILE. When more than one function gives it a value, it asks which one (`question: which one? n is
  given a value in a.n (line 3), main.n (line 7)`) and ends with 2: say `FN.NAME=VALUE`.
- VALUE is Lyn: `25`, `"Lima"`, `[1,2]`. When it does not fit there, `lyn --check` says why and nothing runs.
- `--ms N` is the time of each run (60000). A run that goes past it ends the command.

## Nothing acts in either run

Both runs are copies, in a folder of their own:

1. `write_file` and `http_get` go to `std/whatif.lyn`, which writes and sends nothing, and says in the output what would have been
   written, so that a file is one more result to compare.
2. The first statement of the copy's `main` is `confine.hold()` (`std/confine.lyn`). It builds an allow list of Linux x86-64 system
   calls and gives it to the kernel with `prctl`. A call that is not on the list gets `EPERM`. `open` and `openat` may only read.
   `clone` may only make a thread of this process. `ioctl` is refused, and so are `unlink`, `socket`, `tgkill`, `pidfd_send_signal`,
   `fchmodat2` and `file_setattr`, because they are not on the list. A descriptor inherited open to write on a file of the disk is
   opened again to read, or closed. A memfd stays. If the kernel does not take the filter, the copy ends with 125 and nothing of the
   program runs.

Each copy runs twice. A line, a file or an exit that already differs between those two runs is `unstable`, not `moved`. The program
reads its data as it is. The test checks that the data, the file that it would write, FILE itself and the folder are as they were after it.

## What it does not do

It changes one value of the text, not the data that the program reads. Linux x86-64 only: the numbers of the calls are those of
`/usr/include/asm/unistd_64.h`.

Test: `tests/cmd/whatif_one.lyn`.
