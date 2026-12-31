# What is done when a block ends

`defer` says what has to be done when its block ends, however it ends: a file is closed, memory is freed.

```lyn
m/firstline
f/first(n:I)>Result[I,S]/io{
  print(str_concat("open ",str_int(n)))
  defer print("close")
  v:=half(n)?
  print("half")
  ^Ok(v)
}
f/half(n:I)>Result[I,S]{
  ?n-n/2*2==1{^Err("odd")}
  ^Ok(n/2)
}
f/main()>U/io{
  #first(4){Ok(v)>{print(v)} Err(e)>{print(e)}}
  #first(5){Ok(v)>{print(v)} Err(e)>{print(e)}}
}
```
```text
open 4
half
close
2
open 5
close
odd
```

With a file it is `fd:=sys.open(path)` and then `defer sys.close(fd)`. A block does several things: `defer{ .. }`. In the easy form it is written the same way.

## When

| The block ends | |
|---|---|
| at its last statement | yes |
| with `^` | yes. What is given is worked out before |
| with `?`, that hands an `Err` or a `None` up | yes |
| with `break` or `continue` of a loop outside of it | yes |
| because its task was cancelled | yes: what it waits for gives an `Err`, and it ends as any other function ([TASKS.md](TASKS.md)) |
| because the program ends, with `exit` or with an error `Exxx` | no: the system closes its files and takes its memory |

- The last `defer` goes first, so what was opened with the help of something else is closed before it.
- It is of its block and not of its function: in a loop it is done in each round, and in a `?c{ .. }` when that ends.
- What comes before a `defer` can go out without it: nothing was open yet.
- It sees the variables as they are when it is done, and not as they were when it was written.

## What does not go there

`--check` says `E336` for these:

- A `^`, a `?`, or a `break` or a `continue` of a loop outside, in what the `defer` has. It has to end by itself. A `Result` that it gives has to be looked at, as any other: `E332`.
- A `?` after `and` or `or`, or in the condition of a `@`, when a `defer` came before: `x:=f()?` in a line of its own.
- More than 64 `defer` one after another.

A function that gives something says it with `^` when it has a `defer`. Without it, its last value is not what it gives, and `--check` says `E313`.

## How it is made

It is done while the text is read (`src/front/x86_64/defer.S`): what the `defer` has is put in each place where the block can end. Nothing is kept while the program runs, and there is no cost but that of what is done. `tests/dogfood/defers.lyn` checks this page.
