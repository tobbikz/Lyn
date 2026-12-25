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
