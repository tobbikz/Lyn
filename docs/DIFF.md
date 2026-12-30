# Diff: two versions of one function (#946)

A text diff does not say whether the program behaves in another way. `lyn diff OLD NEW [N]` compares one function of two files on N generated inputs of its parameter types (`I`, `F`, `S`, `B`, lists, `Option`, `Result`, records, including a record written on several lines). `--fn NAME` picks the function. Without it, the first function whose text changed.

Inputs mix `0`, `1`, `-1`, larger magnitudes, `I` limits, and literals taken from both functions. Arguments of a function of several parameters vary on their own. A found difference of an `I` is shrunk toward `0`. The printed line names the input, not the index in the list.

It tells apart a result, an error, an effect and time. Printed output is an effect. When none is found it says `no difference in N inputs`. Distinct inputs are counted: a repeated generated tuple is not run twice.

Effects run on a watched copy: `write_file`, `read_file`, `print`, `proc.run` and the other doors become recorders in `rec`. The driver installs `confine.watch`, the same allow list as `confine.hold`: only x86-64, no x32, open only to read, clone only of a thread, write only to fds 1, 2 and 3, and a call that is not on the list gets EPERM. `hold` ends the process with 125 when the kernel refuses the filter, so a filter that is not in stops the run. Each input runs the old side and the new side in its own process, so an error on one side still runs the other. One compiled driver is reused.

A module beside the file is copied with the function. A type that is not generated is refused. Two functions with different return types are refused.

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
result 1 gave 2 and 3
```

Here `old.lyn` has `f/answer(n:I)>I{^n*2}` and `new.lyn` has `^n*3`. Input `1` is the first generated value that differs; shrinking `1` finds that `0` does not.

An error on one side and a value on the other printed:

```text
error 0 lyn: E514: division by zero (in fn fn.answer) at ./fn.lyn:3 and 0
```

Here `old.lyn` has `f/answer(n:I)>I{^10/n}` and `new.lyn` returns `0` when `n` is `0`. The line names the error and the value the other side gave. It does not print the driver.

Test: `tests/cmd/diff_one.lyn`.
