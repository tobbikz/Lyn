# Shadow run: the new version next to the old one (#998)

`lyn shadow OLD NEW [ARG..]` runs both versions with the same arguments and input. Only the old one acts: what this command prints
and how it ends are the old one's. The new one runs after it, without effects and with a time limit, and what differs is kept.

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

```
$ lyn shadow old.lyn new.lyn
client ana@example.com, phone 612 345 678
total 15
lyn shadow: 2 lines kept in new.shadow
$ cat new.shadow
run at 1798414068950 ms: old.lyn acted (2 ms); new.lyn in the shadow (6 ms)
  line 2: old total 15 / new total 16
  the new one wanted, and did not: write_file /tmp/shx/out2.txt (1 bytes) (main:7)
```

The line `lyn shadow: ..` goes to the errors, not to the output: the output is the old one's.

## The new one has no effects

Two things keep it from acting:

1. Its copy calls `std/shadow.lyn` in place of `write_file` and `http_get`. Those calls do nothing, say what was asked (`the new one
   wanted, and did not`), and give what they give when all goes well, so the program goes on and its output can be compared.
2. It runs with `LYN_SHADOW=1`. When the program has been checked and is about to run, `gc.S` gives the kernel a filter (seccomp) that
   says no (`EPERM`) to: `open` and `openat` to write, create, truncate or append; `creat`; erasing, renaming, linking, `mkdir`,
   `rmdir`, `truncate`, `chmod`, `chown`, times and extended attributes of files; `fork`, `vfork`, `execve`, and `clone` of anything
   that is not a thread of the same process; `socket`; `kill`, `tkill`, `pidfd_send_signal`; `ptrace` and writing into another
   process; `io_uring`; `bpf`; `mount` and the other calls of the administrator; `TIOCSTI`; and any call that is not of x86-64.
   `clone3` and `openat2` say "there is no such call", so that the C library uses `clone` and `openat`, which are looked at. A
   filter cannot be taken back, and the processes it would start cannot start. If the kernel does not take the filter, nothing runs.

So what a std module or `ffi_call` would do is stopped too: `sys.create` gives -1, `proc.run` starts nothing, `socket` gives -1.
The test (`tests/cmd/shadow_one.lyn`) tries each of them and checks that no file was made or erased.

What the kernel stops is not in the list of what it wanted: the program sees a failure, and the differences show what it then said.

## If it fails or is slow, the old one does not notice

The old one runs first and is shown first, as it is. The new one runs after it, in another process, with its time limit: when it
fails, the differences say `the new one failed: ..` with its error; when it does not end, `the new one was stopped after N ms`. The
output and the exit of `lyn shadow` are the old one's in each case. This command ends after the new one, so the whole takes at most
the time limit more.

## Personal data are hidden in the differences

Each line kept goes through `hide`: e-mail addresses become `[e-mail]`; numbers of 8 digits or more, also with spaces or `-` between
them (phones, cards, accounts, documents), become `[number]`; the folder and the name of the user become `[home]` and `[user]`; and
each word given with `-k` becomes `[hidden]`. Names of people are not recognized by themselves: give them with `-k`. A number of
fewer than 8 digits, such as an amount, is shown, because it is what is compared.

## What it does not do

The new one runs after the old one, not at the same time, and with what the old one left on the disk. Programs that it starts are
not run at all. The new one reads files as the old one does.

Test: `tests/cmd/shadow_one.lyn`.
