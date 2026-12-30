# Report: a failure, ready to send by a person (#957)

Who finds an error does not know what to send. `lyn report PROGRAM` prints the version, the system, the error and a small program that gives the same error. It never sends anything.

```bash
lyn report boom.lyn
lyn report --save out.txt boom.lyn
```

The person sees everything before a file is saved. `--save` asks. `--yes` is not an option: it would skip that look.

The program is scrubbed first. Each secret is replaced with a stand-in of the same shape: a path stays a path, a mail stays a mail, a token keeps its length. Absolute paths, mails, token shapes and `KEY=value` secrets are taken out too. An ordinary word is kept, even when some value of the environment is that word. The scrubbed program is run again. The errors are compared after the same scrubbing. When the scrubbed program gives another error, the program is left out and the report says why. The unscrubbed program is never put in the report.

The small program is made by `lyn report` itself: unused functions, then chunks of lines, then single lines, with a budget of attempts and of time. Local modules stay beside the copy. Temporary folders are removed.

`lyn report boom.lyn` printed:

```
lyn report
version lyn 1.10.0-wave5-kits
system Linux 6.18.68-1-cachyos-lts
error lyn: E311: unbound missing_957 (in fn boom.main) at boom.lyn:3
program
m/boom
f/main()>U/io{print(missing_957)}

nothing was sent
```

Test: `tests/cmd/report_one.lyn`.
