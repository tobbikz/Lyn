# Vote: a value that several sources agree on (#964)

One source can be wrong. `std/vote.lyn` takes a value only when N sources, each with its own name, agree; decimals agree within a margin. When
they do not, `Err` says what each one said.

```lyn
m/good
i/vote
f/shop(n:S)>Inf[F]{
  ?n=="c"{^infer(10.004)}
  ^infer(10.0)
}
f/main()>U/io{
  a:=shop("a")
  b:=shop("b")
  c:=shop("c")
  #vote.decimal("price",3,0.001,["a","b","c"],[a,b,c]){Ok(v)>{print(str_float(v))} Err(e)>{print(e)}}
}
```

```
price: 2 of 3 agree within 0.001, and it needs 3: a=10, b=10, c=10.004
```

| Function | Agree when |
|---|---|
| `vote.whole(what,need,names,values)` | `need` of the whole numbers are the same |
| `vote.decimal(what,need,margin,names,values)` | `need` of them are at most `margin` apart; a NaN never agrees, a margin below 0 is `Err` |
| `vote.text(what,need,names,values)` | `need` of the texts are the same |

`need` is 2 or more. The same name twice is `Err` when it runs: `n: the same source twice: a`.

## Written in the code

`lyn vote FILE...` reads each vote and ends with 1 when one of these is wrong (`wrong.lyn` is in `tests/cmd/vote_one.lyn`):

```
good.lyn:11: vote.decimal "price": 3 sources, margin 0.001
wrong.lyn:10: vote.decimal "p": how many sources is not a number written here: n
wrong.lyn:10: vote.decimal "p": the margin is not a decimal written here: m
wrong.lyn:10: vote.decimal "p": the same source twice: b is a
wrong.lyn:10: vote.decimal "p": the same source twice: a
wrong.lyn:11: vote.decimal "q": the same source twice: x and y are the same call, to_float(len("ab"))
wrong.lyn:11: vote.decimal "q": the same name twice: "s"
sources that agree can all be wrong: a vote says they agree, not that they are right (docs/VOTE.md)
```

The same source counted twice is refused where Lyn can know it: the same name (when it runs, and in the text when the names are written), the
same name among the values, a name that was given another one (`b:=a`), and two names given the same call. Two sources that are different
programs reading the same server are not seen.

## The value stays as it was marked

What came `Inf` (a guess, an AI) is `Inf` after the vote: agreeing does not make it good for a path, a URL or SQL. A verifier of the program
can ask for the vote, and then it is good for that one use (`docs/MARKS.md`):

```lyn
f/agreed(names:L[S],xs:L[Inf[S]])>Result[V[S,path],S]{
  #vote.text("name",2,names,xs){
    Ok(v)>{^Ok(str_concat("/tmp/",v))}
    Err(e)>{^Err(e)}
  }
}
```

There is no `V` for "verified by vote" with no use: the uses are path, sql, shell, program, html and url, and a new one is a change of the
language.

## Sources that agree can all be wrong

Sources that agree can all be wrong: they may copy each other, read the same wrong data, or be asked the same wrong question. A vote says that
they agree, not that they are right.

Test: `tests/cmd/vote_one.lyn`.
