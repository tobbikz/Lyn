# What if: change one value and see what moves (#948)

`lyn whatif FILE NAME=VALUE [ARG..]` runs FILE as it is and with the value that `NAME:=` gives changed to VALUE, and shows before and
after for each result that moved: each line of what it prints, each file it would write, and how it ends.

```
m/prices
i/sys
f/tax(sub:I,rate:I)>I{^sub*rate/100}
f/main()>U/io,fs{
  sub:=0
  #sys.int(str_trim(read_file("data.txt"))){Some(v)>{sub=v} None>{sub=0}}
  rate:=21
  t:=tax(sub,rate)
  print(str_concat("subtotal ",str_int(sub)))
  print(str_concat("tax ",str_int(t)))
  print(str_concat("total ",str_int(sub+t)))
  w:=write_file("report.txt",str_concat("total ",str_int(sub+t)))
}
```

With `100` in the data file:

```
$ lyn whatif prices.lyn rate=25
/tmp/lyn_docs1114/wi/prices.lyn:7: rate := 21  ->  25
moved: line 2 of the output: before tax 21 / after tax 25
moved: line 3 of the output: before total 121 / after total 125
moved: report.txt: before total 121 / after total 125
3 results moved, 2 did not, 0 unstable
neither run wrote, sent or started anything (confine); /tmp/lyn_docs1114/wi/prices.lyn is as it was
```

- NAME is the name of a `NAME:=` in FILE. `xn:=5` is not `n`. `n := 1` is accepted. When more than one function gives it a value, it asks which one (`question: which one? n is given a value in a.n (line 3), main.n (line 7)`) and ends with 2: say `FN.NAME=VALUE`.
- VALUE is Lyn: `25`, `"Lima"`, `[1,2]`. When it does not fit there, `lyn --check` says why and nothing runs.
- `--ms N` is the time of each run (60000), and only before FILE. A run that goes past it ends the command.
- A `../` path is taken with `sys.full`. A local `confine.lyn` or `whatif.lyn` beside FILE is refused. If `confine.hold()` was not inserted in `main`, nothing runs. A baseline run that fails is said, and the command ends with 1.

## Nothing acts in either run

Both runs are copies, in a folder of their own:

1. `write_file`, `read_file` and `http_get` go to `std/whatif.lyn`. A write is not done: it is said in the output, and a later read of that path sees the simulated content, or the line says that a later read does not see this write. `s_write_file` gives the path back.
2. The first statement of the copy's `main` is `confine.hold()` (`std/confine.lyn`), also when `main` has `@pre{..}`. The std copies of `confine.lyn` and `whatif.lyn` are placed in the box and compared with std. The filter is an allow list of Linux x86-64 system calls, given to the kernel with seccomp and TSYNC. A call that is not on the list gets `EPERM`. `open` and `openat` may only read. `clone` may only make a thread of this process. `write` and `writev` may only go to descriptors 1, 2 and 3. Descriptors from 3 up are closed first; 3 is a memfd of this process. `prlimit64` is only of pid 0. `fcntl` and `prctl` take only harmless commands. 221 is not on the list. `ioctl` is refused, and so are `unlink`, `socket`, `tgkill`, `pidfd_send_signal`, `fchmodat2` and `file_setattr`. If the kernel does not take the filter, the copy ends with 125.

Each copy runs twice. A line, a file or an exit that already differs between those two runs is `unstable`, not `moved`. A long written file that moved also says the byte where the two texts differ. The program reads its data as it is. The test checks that the data, the file that it would write, FILE itself and the folder are as they were after it.

## What it does not do

It changes one value of the text, not the data that the program reads. Linux x86-64 only: the numbers of the calls are those of
`/usr/include/asm/unistd_64.h`.

Test: `tests/cmd/whatif_one.lyn`.
