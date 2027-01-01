# One function for many types

`f/id[T](x:T)>T` takes a value of any type `T` and gives one of the same type. `r/Box[T]{v:T}` is a record with a `T` inside.

```lyn
r/Box[T]{v:T}
f/first[T](xs:L[T],other:T)>T{
  ?len(xs)==0{^other}
  ^get(xs,0)
}
f/box[T](x:T)>Box[T]{^Box{v:x}}
f/main()>U/io{
  print(first([1,2],0)+1)
  print(str_concat(first(["a"],""),"!"))
  print(box(3).v*2)
}
```
```text
2
a!
6
```

Nobody writes what `T` is in a call: its values say it, and `--check` keeps it from there on.

| Program | `--check` says |
|---|---|
| `s:=id(3)` and then `str_len(s)` | `E319`: it takes `S`, and here it gets `I` |
| `b:=Box{v:3}` and then `str_len(b.v)` | `E319` too |
| `f/one(b:Box[I])>I`, and `one(Box{v:"a"})` | `E310`: it takes `Box[I]`, and here it gets `Box[S]` |
| `b:=Box{v:1}` and then `b=Box{v:"a"}` | `E325`: `b` is `Box[I]` |
| `first(["a"],2)` | `E310`: the same `T` is `S` in one place and `I` in another |

## What each form does today

| Form | What is known of its type |
|---|---|
| `L[T]`, `Option[T]`, `Result[T,E]` | what they have, also when a list is written there |
| `M[K,V]` | what its values are. The names are always `S` |
| `f/id[T](x:T)>T`, `f/two[A,B](a:A,b:B)>P[A,B]` | `T` in each call. Up to 8 of them |
| `r/Box[T]{v:T}`, also with others inside: `r/N[T]{v:T next:Option[N[T]]}` | `T` in each value |
| a closure, `\|x\|x+1` | its body is looked at again with the types of each call. What `list_map(xs,f)` gives is a list of what `f` gives |
| `Fn(A)>B`, as in `f/map2[A,B](xs:L[A],f:Fn(A)>B)>L[B]` | `A` and `B` in each call. `Fn` alone does not say what it takes nor what it gives ([SYNTAX.md](SYNTAX.md)) |

- Inside of `f/id[T]` a `T` is of no type: what is done with it is looked at when the program runs.
- `T` can be any name that begins with a capital letter. Inside of that function or record it is that one, also `U` or `S`.
- A value from `json_parse` says nothing of `T`, and what comes out is looked at when the program runs.
- `json_read` does not read a record with `[T]`, and the easy form does not have them.
- There is no way to say that a `T` has to have something, as `<`.

## What it costs

A `T` is not looked at while the program runs. `lyn tests/dogfood/generics.lyn show` calls each function 30,000,000 times, and the same one written for `I`:

```text
id of T: 0 ms
id of I: 0 ms
first of T: 636 ms
first of I: 602 ms
1,000 of T: 5 ms
```

A small function is written in the place of its call when that is in a loop. In a function that has a closure too that is only done for those of numbers alone, and then `id` of `T` is a call like any other, 20 ns.

`tests/dogfood/generics.lyn` checks this page.
