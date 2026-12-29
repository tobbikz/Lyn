# Syntax reference

Every form of Lyn with one tested example. `tests/dogfood/syntax_reference.lyn` runs every program on this page and compares its output with the text below it.

| Form | Syntax | Notes |
|---|---|---|
| module | `m/name` | One module per file; one top-level item per line. |
| import | `i/name` | Loads `name.lyn` beside the file, then `std/`, then `src/lang/`. |
| function / public function | `f/name(…)` · `.f/name(…)` | `.f/` can be called from another module. |
| return type | `>I` · `>S` · `>U` | `U I S F B Q`; `>` comes before effects. |
| effects | `/io` · `/io,fs` | Checked by `--check` and before `--aot`. |
| contracts | `@pre{e}@post{e}@fuel{N}` | `ret` is the value the function returns in `@post`. |
| bind / assign | `n:=0` · `n=1` | `:=` creates the variable; `=` changes it. |
| if / else | `?cond{t}:{f}` | |
| while | `@cond{…}` | `break` and `continue` leave or repeat the nearest loop. |
| for | `%x~xs{…}` | Goes over a list. |
| match | `#e{pat>{…}}` | `_` is the remaining cases. |
| return | `^expr` | |
| record | `r/Name{field:Type …}` | Make it as `Name{field:value …}`; read `value.field`. |
| enum | `e/Name{Case Other(Type)}` | Make a case as `Case` or `Other(value)`; open with `#`. |
| Option | `Option[T]` · `Some(v)` · `None` | Open with `#`, `?` or `or_else`. |
| Result | `Result[T,E]` · `Ok(v)` · `Err(e)` | Open with `#`, `?` or `or_else`. |
| closure | `\|x\|x+1` · `\|a,b\|{…}` | A value; call it as `g(value)`. |
| List / Map / Tensor | `L[I]` · `M[S,I]` · `Ten[F]` | `[1,2,3]`, `map_new()`/`map_set`/`map_get`, `tensor([...])`/`tensor_get`. |
| Epistemic | `V[T]` · `Inf[T]` · `Tn[T]` | Verified, Inferred, Tainted. A verifier returns `V[S,use]` (`use` is `path`, `sql`, `shell`, `program`, `html` or `url`). |

## Module and entry point `m/`

```lyn
m/hello
f/main()>U/io{print("hello from lyn")}
```
```text
hello from lyn
```

## Import `i/`

```lyn
m/imports
i/sys
f/main()>U/io{print(sys.base("/tmp/lyn/hello.lyn"))}
```
```text
hello.lyn
```

## Functions `f/` and `.f/`

```lyn
m/functions
f/double(n:I)>I{^n*2}
.f/triple(n:I)>I{^n*3}
f/main()>U/io{print(double(4)) print(triple(4))}
```
```text
8
12
```

## Return type `>`

```lyn
m/types
f/whole()>I{^7}
f/main()>U/io{print(whole())}
```
```text
7
```

## Effects `/io`

```lyn
m/effects
f/main()>U/io{print("io")}
```
```text
io
```

## Contracts and `ret`

```lyn
m/contracts
f/cap(n:I)>I@pre{n>=0}@post{ret<=100}{?n>100{^100} ^n}
f/main()>U/io{print(cap(150)) print(cap(50))}
```
```text
100
50
```

## Bind and assign `:=` and `=`

```lyn
m/bind
f/main()>U/io{n:=0 n=1 print(n)}
```
```text
1
```

## If and else `?`

```lyn
m/ifelse
f/main()>U/io{?1==1{print("yes")}:{print("no")}}
```
```text
yes
```

## While `@`

```lyn
m/whileloop
f/main()>U/io{n:=0 @n<3{n=n+1} print(n)}
```
```text
3
```

## For `%`

```lyn
m/forloop
f/main()>U/io{%x~[1,2,3]{print(x)}}
```
```text
1
2
3
```

## Match `#`

```lyn
m/matchcase
f/main()>U/io{
  n:=2
  #n{1>{print("one")} _>{print("other")}}
}
```
```text
other
```

## Return `^`

```lyn
m/returnval
f/answer()>I{^42}
f/main()>U/io{print(answer())}
```
```text
42
```

## Record `r/`

```lyn
m/records
r/Point{x:I y:I}
f/main()>U/io{
  p:=Point{x:2 y:3}
  print(p.x+p.y)
}
```
```text
5
```

## Enum `e/`

```lyn
m/enums
e/Shape{Dot Pt(I) Li(I,S)}
f/say(s:Shape)>S{
  #s{
    Dot>{^"dot"}
    Pt(n)>{^str_concat("point ",str_int(n))}
    Li(n,name)>{^str_join([name," ",str_int(n)],"")}
  }
}
f/main()>U/io{
  print(say(Dot))
  print(say(Pt(3)))
  print(say(Li(4,"side")))
}
```
```text
dot
point 3
side 4
```

## Option: `Some` and `None`

```lyn
m/options
f/find(n:I)>Option[I]{
  ?n==1{^Some(5)}
  ^None
}
f/main()>U/io{
  #find(1){Some(v)>{print(v)} None>{print("none")}}
  #find(2){Some(v)>{print(v)} None>{print("none")}}
}
```
```text
5
none
```

## Result: `Ok` and `Err`

```lyn
m/results
f/half(n:I)>Result[I,S]{
  ?n==0{^Err("zero")}
  ^Ok(n/2)
}
f/main()>U/io{
  #half(8){Ok(v)>{print(v)} Err(e)>{print(e)}}
  #half(0){Ok(v)>{print(v)} Err(e)>{print(e)}}
}
```
```text
4
zero
```

## Closure `|x|`

```lyn
m/closures
f/main()>U/io{
  double:=|x|x*2
  print(double(5))
  add:=|x,y|x+y
  print(add(2,3))
}
```
```text
10
5
```

## List, Map and Tensor

```lyn
m/collections
f/main()>U/io{
  xs:=[1,2,3]
  print(len(xs))
  m:=map_set(map_new(),"a",7)
  print(or_else(map_get(m,"a"),0))
  t:=tensor([1.0,2.0,3.0])
  print(tensor_get(t,1))
}
```
```text
3
7
2
```

## Epistemic types: `V`, `Inf` and `Tn`

```lyn
m/marks
f/name(s:Tn[S])>V[S,path]{
  ?str_contains(s,"/"){^"/tmp/none"}
  ^str_concat("/tmp/",s)
}
f/keep(x:Inf[S])>S{^x}
f/show(x:Tn[S])>U/io{print(x)}
f/main()>U/io{
  print(name(infer("report-7")))
  print(keep(infer("guess")))
  show(infer("outside"))
}
```
```text
/tmp/report-7
guess
outside
```
