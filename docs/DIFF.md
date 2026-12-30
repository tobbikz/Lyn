# Diff: two versions of one function (#946)

A text diff does not say whether the program behaves in another way. `lyn diff OLD NEW [N]` compares one function of two files on N generated inputs of its parameter types (`I`, `F`, `S`, `B`, lists, records). `--fn NAME` picks the function (`answer`, or the first that is not `main`).

It shows the smallest input found that gives a difference of result, error, effect or time. When none is found it says `no difference in N inputs`.

Effects run on a watched copy: `write_file`, `read_file`, `http_get`, `proc.run` and the other doors become recorders in `rec`. The driver also installs a seccomp filter from Lyn (`prctl` and a BPF program) so those calls cannot open, connect or start a program. The inputs of one comparison go into one compiled driver.

```bash
lyn diff old.lyn same.lyn 8
```

```text
no difference in 8 inputs
```

```bash
lyn diff old.lyn new.lyn 8
```

```text
result 1 1 2 and 3
```

Here `old.lyn` has `f/answer(n:I)>I{^n*2}` and `new.lyn` has `^n*3`. Input `1` is the smallest that differs.

Test: `tests/cmd/diff_one.lyn`.
