# Debate: two ways of computing the same (#983)

One way to compute a result can be wrong. `std/debate.lyn` lets two functions of a program compute it in different ways; when they do not agree, the
program stops (exit 1) and shows both.

```lyn
i/debate
f/main()>U/io{
  n:=1000
  x:=debate.decimal("telescope",by_loop(n),1.0-1.0/to_float(n+1),0.000000001)
  print(str_float(x))
}
```

| Function | Agrees when |
|---|---|
| `debate.whole(what,a,b)` | `a` and `b` are the same whole number |
| `debate.decimal(what,a,b,margin)` | `a` and `b` are at most `margin` apart. A NaN never agrees, and a margin below 0 stops too |
| `debate.text(what,a,b)` | the texts are the same |

It gives back the first answer. When they do not agree, it writes to the errors:

```
lyn: debate telescope: they do not agree
  first  0.9990009990009997
  second 0.999
  margin 1e-09
```

## The margin is written in the code

The margin for decimals is the fourth part of `debate.decimal`, written in the code as a number: `0.000000001`, not a variable that something else
fills. So who reads the program sees how much two answers may differ, and a change of the margin is a change of the code that a review sees.

`lyn debate FILE...` lists each `debate.decimal` with its file, line and margin, and ends with 1 where the margin is not a number written there:

```
good.lyn:14 margin 0.000000001 "telescope"
loose.lyn:5 the margin is not written in the code: m
```

It reads the call even when it is cut over several lines. A margin that is a name, `m`, is not written in the code. A margin that is the number `0` is.

## Agreement is not proof

Both can be wrong in the same way. Two functions that agree may share the same input that was already wrong, the same misunderstanding of what
to compute, the same rounding of decimals, or the same copy of one formula written twice. A debate finds the cases where two ways differ; it says
nothing when both make the same mistake. Choose two ways that are truly different: a loop and a formula, two algorithms, two sources.

#724 compares the optimizer with the simple path of the language. This is for two functions of a program.
