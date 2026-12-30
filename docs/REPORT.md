# Report: a failure, ready to send by a person (#957)

Who finds an error does not know what to send. `lyn report PROGRAM` prints the version, the system, the error and a small program that gives the same error. It never sends anything.

```bash
lyn report boom.lyn
lyn report --save out.txt --yes boom.lyn
```

The person sees everything before a file is saved. Without `--yes`, `--save` asks. Paths, names, keys and values of the environment are taken out. The small program is made with `lyn shrink --error`, and it is run again: it has to give the same error.

`lyn report boom.lyn` printed:

```
lyn report
version lyn 1.10.0-wave5-kits
system Linux 6.18.68-1-cachyos-lts
error lyn: E311: unbound missing_957 (in fn boom.main) at [taken]:3
program
m/boom
f/main()>U/io{print(missing_957)}
nothing was sent
```

Test: `tests/cmd/report_one.lyn`.
