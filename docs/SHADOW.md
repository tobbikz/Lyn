# Shadow run: the new version beside the old one (#998)

`lyn shadow OLD NEW [ARG..]` runs both versions with the same arguments and input. Only the old one acts: what this command prints
and how it ends are the old one's. The new one runs beside it, without effects and with a time limit, and what differs is kept.

```bash
lyn shadow old.lyn new.lyn                      # the differences go to new.shadow
lyn shadow -t 500 -i input.txt -o diffs.txt -k "Luis Ortega" old.lyn new.lyn
```

| Option | What it is |
|---|---|
| `-t MS` | time limit of the new one; by default twice what the old one took, and one second more |
| `-i FILE` | the input of both (by default nothing) |
| `-o FILE` | where the differences are added (by default NEW with `.shadow` in place of `.lyn`) |
| `-k WORD` | one more word to hide, such as a name; it can be given more times |

A run of `old.lyn` that prints `total 15` and of `new.lyn` that prints `total 16` and calls `write_file("out2.txt","x")` printed:

```
$ lyn shadow old.lyn new.lyn
total 15
$ cat new.shadow
run at 1798646358777 ms: old.lyn acted (13 ms); new.lyn in the shadow (16 ms)
  line 1: old total 15 / new total 16
  the new one wanted, and did not: write_file out2.txt (1 bytes) (main:4)
```

The line `lyn shadow: ..` goes to the errors, not to the output: the output is the old one's.

## The new one has no effects

Two things keep it from acting:

1. Its copy calls `std/shadow.lyn` in place of `write_file`, `http_get`, `sys.create`, `sys.unlink`, `sys.mkdir`, `sys.rename`,
   `proc.run`, `proc.start` and `web.fetch`. Those calls do nothing, say what was asked (`the new one wanted, and did not`), and
   give what they give when they cannot act, so the program goes on and its output can be compared.
2. The first thing of its `main` is `shadow.hold()`. That builds a seccomp allow list in Lyn and installs it with `prctl`. Only
   reading, printing to stdout and stderr, and the calls the runtime needs stay allowed. Opening a file to write, creating,
   erasing, renaming, a new process, a socket, `ioctl`, `tgkill`, `rt_sigqueueinfo`, `pidfd_*`, `fchmodat2`, `file_setattr`, and
   every call that is not on the list, are refused. Inherited descriptors past stderr are closed first. `clone3` and `openat2` say
   "there is no such call", so that the C library uses `clone` and `openat`, which are looked at. A filter cannot be taken back.
   If the kernel does not take the filter, nothing of the new one runs.

So what a std module or `ffi_call` would do is stopped too: `sys.create` is recorded as wanted, `socket` gives -1, `unlink` gives
-1, `ioctl` gives -1. The test (`tests/cmd/shadow_one.lyn`) tries each of them and checks that no file was made or erased.

## If it fails or is slow, the old one does not notice

The new one is started first, then the old one runs. The old one's output is shown as soon as it ends, and `lyn shadow` ends with
the old one's exit without waiting for a slow new one: a child keeps the new one, with its time limit, and writes the differences
when it ends or is stopped. When it fails, the differences say `the new one failed: ..` with its error; when it does not end,
`the new one was stopped after N ms`. The output and the exit of `lyn shadow` are the old one's in each case.

## Personal data are hidden in the differences

Each line kept goes through `hide`: e-mail addresses become `[e-mail]`; numbers of 8 digits or more, also with spaces or `-` between
them (phones, cards, accounts, documents), become `[number]`; IPv4 addresses become `[ip]`; long tokens and keys (`sk-..`, `AKIA..`,
and words of 20 letters or more) become `[token]`; the folder and the name of the user become `[home]` and `[user]`; and each word
given with `-k` becomes `[hidden]`. Names of people are not recognized by themselves: give them with `-k`. A number of fewer than 8
digits, such as an amount, is shown, because it is what is compared.

## What it does not do

Programs that the new one would start are not run at all. The new one reads files as the old one does. What the kernel refused
with -1 is shown in the output of the new one; the calls swapped to `std/shadow.lyn` are listed as wanted.

Test: `tests/cmd/shadow_one.lyn`.
