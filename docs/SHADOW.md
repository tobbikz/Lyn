# Shadow run: the new version beside the old one (#998)

`lyn shadow OLD NEW [ARG..]` runs both versions with the same arguments and input. Only the old one acts: what this command prints
and how it ends are the old one's. The old one runs in the foreground. Only the new one is detached. The new one runs beside it,
without effects and with a time limit, and what differs is kept.

```bash
lyn shadow old.lyn new.lyn                      # the differences go to new.shadow
lyn shadow -t 500 -i input.txt -o diffs.txt -k "Luis Ortega" old.lyn new.lyn
```

| Option | What it is |
|---|---|
| `-t MS` | time limit of the new one; by default twice what the old one took, and one second more. `0` and a text that is no number are refused |
| `-i FILE` | a file whose bytes are the input of both (by default nothing). A large input is read from that file |
| `-o FILE` | where the differences are added (by default NEW with `.shadow` in place of `.lyn`) |
| `-k WORD` | one more word to hide, such as a name; it can be given more times |

A run of `old.lyn` that prints `total 15` and of `new.lyn` that prints `total 16` and calls `write_file("out2.txt","x")` printed:

```
$ lyn shadow old.lyn new.lyn
total 15
$ cat new.shadow
run at 1798654052744 ms: old.lyn acted (2 ms); new.lyn in the shadow (19 ms)
  line 1: old total 15 / new total 16
  the new one wanted, and did not: write_file out2.txt (1 bytes) (main:4)
```

The line `lyn shadow: ..` goes to the errors, not to the output: the output is the old one's. The errors of the old one stay on
the errors.

## The new one has no effects

Two things keep it from acting:

1. Its copy calls `std/shadow.lyn` (as `lyn_shadow`) in place of `write_file`, `http_get`, `sys.create`, `sys.unlink`, `sys.mkdir`,
   `sys.rename`, `proc.run`, `proc.start` and `web.fetch`. Those calls do nothing, say what was asked (`the new one wanted, and did
   not`), and give what they give when they cannot act, so the program goes on and its output can be compared. `write_file` gives
   the path; `web.fetch` gives `Err`.
2. The first thing of its `main` is `lyn_shadow.hold()`, after `@pre`, `@post` and `@fuel` when those are there. That builds a
   seccomp allow list in Lyn and installs it with TSYNC when the kernel takes it, else with `prctl`. Only reading, printing to
   stdout and stderr, and the calls the runtime needs stay allowed. `prlimit64` is allowed only of pid 0. `fcntl` is allowed only
   for commands 0 to 5 and `F_DUPFD_CLOEXEC` (1030). `F_SETOWN` (8), `F_SETSIG` (10) and `F_SETLEASE` (1024) are refused.
   Descriptors from 3 on are closed with `close_range`. Opening a file to write, creating, erasing,
   renaming, a new process, a socket, `ioctl`, `tgkill`, and every call that is not on the list, are refused. `clone3` and
   `openat2` say "there is no such call", so that the C library uses `clone` and `openat`, which are looked at. A filter cannot be
   taken back. If the kernel does not take the filter, nothing of the new one runs. If `hold()` was not inserted, the new one is
   not run.

A user module named `shadow` is kept: the kit is copied as `lyn_shadow.lyn`. A path with `../` is resolved with `sys.full`. An
argument with a tab or a line end is refused.

So what a std module or `ffi_call` would do is stopped too: `sys.create` is recorded as wanted, `socket` gives -1, `unlink` gives
-1, `ioctl` gives -1. The test (`tests/cmd/shadow_one.lyn`) tries each of them and checks that no file was made or erased.

## If it fails or is slow, the old one does not notice

The old one runs in the foreground, with its input from a file, and its errors on the errors. Only the new one is detached. The old
one's output is shown as soon as it ends, and `lyn shadow` ends with the old one's exit without waiting for a slow new one: a child
keeps the new one, with its time limit, and writes the differences when it ends or is stopped. When it fails, the differences say
`the new one failed: ..` with its error; when it does not end, `the new one was stopped after N ms`. When the new one is missing
or cannot start, the differences say `the new one was not run`, and the old one still acts. The output and the exit of
`lyn shadow` are the old one's in each case. Collected output is cut at 1 MiB. The differences are added under a lock.

## Personal data are hidden in the differences

Each line kept goes through `hide`: e-mail addresses, also with letters past ASCII, become `[e-mail]`; IPv4 and IPv6 addresses
become `[ip]`; phones and numbers of 8 digits or more, also with spaces or `-` between them, become `[number]`; `key=value` and
JSON fields whose names look sensitive (`password`, `token`, `secret`, ..) become `[hidden]`. A key is sensitive when it is a listed name, when a piece split on `_`, `-` or `.` is a listed name, and when the name ends with a longer listed secret such as `password`, `passwd`, `token` or `secret`. A short piece such as `key` is not treated as a suffix of an unrelated word: `monkey=1` stays visible. A sensitive `key=value` is hidden
wherever it sits on the line, also after an e-mail or another word. Long tokens and keys (`sk-..`,
`AKIA..`, and words of 20 letters or more) become `[token]`; `/home/NAME` and `/Users/NAME` of any user become `[home]`; the name
of the user becomes `[user]`; and each word given with `-k` becomes `[hidden]`. Names of people are not recognized by themselves:
give them with `-k`. A number of fewer than 8 digits, such as an amount, is shown, because it is what is compared.

## What it does not do

Programs that the new one would start are not run at all. The new one reads files as the old one does. What the kernel refused
with -1 is shown in the output of the new one; the calls swapped to `std/shadow.lyn` are listed as wanted.

Test: `tests/cmd/shadow_one.lyn`.
