# Types with cases, the match, Option and Result

Each program of this page is run by a test (`tests/dogfood/verify_page.lyn`), and the text after it is what it says.

## `e/Name{..}` and `#x{..}`

`e/Shape{Dot Pt(I) Li(I,S)}` is a type whose values are one of its cases: `Dot`, that carries nothing, a `Pt` with a number, or a `Li` with a number and a text.
`#x{..}` is the match: it looks at which one `x` is, does what that arm says, and gives a name to what the case carries.

```lyn
m/shapes
e/Shape{Dot Pt(I) Li(I,S)}

f/say(s:Shape)>S{
  #s{
    Dot>{^"a dot"}
    Pt(n)>{^str_concat("a point at ",str_int(n))}
    Li(n,name)>{^str_join([name,str_int(n)]," ")}
  }
}
f/main()>U/io{
  %s~[Dot,Pt(3),Li(4,"side")]{print(say(s))}
  #Pt(3){Pt(3)>{print("three")} _>{print("another one")}}
}
```
```text
a dot
a point at 3
side 4
three
```

The arms are looked at from the first one on, and the first that is so is the one that is done. A name inside of a case (`n`) takes what is there, a value that is written (`3`) has to be
that value, and `_` is all that is left. A match over numbers and texts is written the same way: `#n{1>{..} 2>{..} _>{..}}`.

A match says all the cases of the type, or has `_`. So who adds a case to a type is told each place that has to know of it:

```lyn
m/missing
e/Shape{Dot Pt(I)}
f/main()>U/io{
  s:=Pt(3)
  #s{Dot>{print(0)}}
}
```
```text
lyn: E327: this match of Shape has no case for `Pt`: say it, or `_` for all that is left (in fn missing.main) at missing.lyn:5
```

## `Option` and `Result`

Two types with cases that are there already. `Option[I]` is `Some` of an `I`, or `None`: there may be nothing. `Result[I,S]` is `Ok` of an `I`, or `Err` of an `S`: it went well, or here is why it
did not. A function says it in its head, and what it gives has to be that. What is inside is not used until somebody opens it, in one of three ways: a match, `?` or `or_else`.

```lyn
m/prices
i/sys

f/price(what:S)>Result[I,S]{
  ?what=="pen"{^Ok(3)}
  ?what=="book"{^Ok(20)}
  ^Err(str_concat("no price for ",what))
}
/// x? gives what the Ok has; with an Err this function ends there, and gives that Err
f/both(a:S,b:S)>Result[I,S]{
  ^Ok(price(a)?+price(b)?)
}
f/show(r:Result[I,S])>U/io{
  #r{
    Ok(n)>{print(n)}
    Err(why)>{print(why)}
  }
}
f/main()>U/io{
  show(both("pen","book"))
  show(both("pen","car"))
  print(or_else(price("car"),0))
  #sys.int("12a"){Some(n)>{print(n)} None>{print("that is no number")}}
}
```
```text
23
no price for car
0
that is no number
```

- **`x?`** hands up what is wrong, so the head of the function where it is has to say so. In `main` it is `E329`, as nobody is there to get it.
- **`or_else(x,other)`** gives what is in `Some` or `Ok`, or `other`, that has the same type. `other` is only worked out when it is needed.
- **A `Result` alone in a line** is `E332`: nobody would know that it went wrong. `#save(){Err(e)>{print(e)} _>{}}` looks at it.
- **One that is not open** does not count, has no fields, and is no condition: `price("pen")+1` is `E320`.

```lyn
m/closed
f/price(what:S)>Result[I,S]{^Ok(3)}
f/main()>U/io{print(price("pen")+1)}
```
```text
lyn: E320: `+` is for numbers, and here it gets Result[I,S]: open it first, with a match, `?` or or_else (in fn closed.main) at closed.lyn:3
```

## `or_else` and a json

Nobody knows what is in a json before it runs. There, `null` and a text that is no json are `None`, and `or_else` gives `other` for them. A value that is there (`5`, `"a"`) is no option, and
`or_else` gives that value as it is.

```lyn
m/config
f/main()>U/io{
  c:=json_parse("{\"port\":8080,\"name\":null}")
  print(or_else(map_or(c,"port",None),80))
  print(or_else(map_or(c,"name",None),"nobody"))
  print(or_else(map_or(c,"host",None),"localhost"))
  print(or_else(json_parse("this is no json"),"nothing"))
}
```
```text
8080
nobody
localhost
nothing
```

## A verifier that says no with `None`

`Option[V[S,path]]` and `Result[V[S,path],S]` in a head make a verifier ([VERIFY.md](VERIFY.md)): what `Some` or `Ok` has is good for a path. Who asks has to look at the no, as there is no text to go on with.

```lyn
m/report
f/report(name:Tn[S])>Option[V[S,path]]{
  ?str_contains(name,"/"){^None}
  ^Some(str_concat("/tmp/",name))
}
f/main()>U/io{
  %name~["may","../etc/passwd"]{
    #report(taint(name)){
      Some(p)>{print(p)}
      None>{print("that is no name of a report")}
    }
  }
}
```
```text
/tmp/may
that is no name of a report
```

## What is there today, and where

What a case may carry is any type, and more than one of them: a list, a record, an `Option`, the same type again. A pattern looks inside of what is carried, and a
match that forgets `Up(None)` is told so too:

```lyn
m/carried
r/P{x:I y:I}
e/T{Leaf Num(I) Many(L[I]) At(P) Two(S,F) Up(Option[I]) Next(T)}
f/say(t:T)>S{
  #t{
    Leaf>{^"leaf"}
    Num(3)>{^"three"}
    Num(n)>{^str_int(n)}
    Many(xs)>{^str_concat("a list of ",str_int(len(xs)))}
    At(p)>{^str_concat("at ",str_int(p.x))}
    Two(a,_)>{^a}
    Up(Some(n))>{^str_concat("up ",str_int(n))}
    Up(None)>{^"up to nothing"}
    Next(u)>{^str_concat("then ",say(u))}
  }
}
f/main()>U/io{
  %t~[Leaf,Num(3),Num(4),Many([1,2]),At(P{x:7 y:8}),Two("a",1.5),Up(Some(9)),Up(None),Next(Next(Leaf))]{print(say(t))}
}
```
```text
leaf
three
4
a list of 2
at 7
a
up 9
up to nothing
then then leaf
```

| What | Place | What is there |
|---|---|---|
| `e/Name{..}` is read: its name and its cases | `src/front/x86_64/fe_surface.S:4026` | `rk_enum_head:` |
| what each case carries is kept, for the checker | `src/front/x86_64/fe_surface.S:4263` | `rk_case_end:` |
| a pattern is read: a case, with patterns inside | `src/front/x86_64/fe_surface.S:1686` | `surf_pat_ctor:` |
| a case that this type does not have, `E328` | `src/front/x86_64/fe_surface.S:11876` | `rk_arm:` |
| all the cases are there, or `_`, `E327` | `src/front/x86_64/fe_surface.S:12103` | `rk_cases:` |
| the program runs: does this value look like this pattern? | `src/host/x86_64/jit.S:11247` | `nat_match:` |
| tests of `Ok`/`Err`, `Some`/`None` and an `e/` with data | `tests/dogfood/results.lyn:11` | `e/Shape{Dot Pt(I) Li(I,S)}` |
| tests of a case that is not covered | `tests/dogfood/check_each_rule.lyn:58` | `e/Sh{Dot Pt(I)}` |

`tests/dogfood/match_places.lyn` looks at these lines: one that moved is said with its new number.
