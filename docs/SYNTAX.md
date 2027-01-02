# Syntax reference

Every form of Lyn with one tested example. `tests/dogfood/syntax_reference.lyn` runs every program on this page and compares its output with the text below it.

**One surface.** Soft keywords take `/` (`m/`, `f/`, `.f/`); one top-level item per line. Humans and agents write the same `.lyn`. [EASY.md](EASY.md) is an easier form, which Lyn turns into this one.

| Form | Syntax | Notes |
|---|---|---|
| module | `m/name` | One module per file; one top-level item per line. |
| import | `i/name` | Loads `name.lyn` beside the file, then `std/`, then `src/lang/`. |
| function / public function | `f/name(…)` · `.f/name(…)` | `.f/` can be called from another module. |
| return type | `>I` · `>S` · `>U` | `U I S F B Q`; `>` comes before effects. |
| effects | `/io` · `/io,fs` | Checked by `--check` and before `--aot`. |
| contracts | `@pre{e}@post{e}@fuel{N}` | `ret` is the value the function returns in `@post`. A failed `@pre` or `@post` ends with `E503`. A function that uses more steps than `@fuel{N}` ends with `E504`. `@fuel` counts steps of that call, not of the functions it calls. |
| bind / assign | `n:=0` · `n=1` | `:=` creates the variable; `=` changes it. |
| if / else | `?cond{t}:{f}` | |
| while | `@cond{…}` | `break` and `continue` leave or repeat the nearest loop. |
| for | `%x~xs{…}` | Goes over a list. |
| match | `#e{pat>{…}}` | `_` is the remaining cases. |
| return | `^expr` | |
| cleanup | `defer close(fd)` · `defer{…}` | Done when its block ends: at its end, with `^`, `?`, `break` or `continue` ([DEFER.md](DEFER.md)). |
| record | `r/Name{field:Type …}` | Make it as `Name{field:value …}`; read `value.field`. |
| enum | `e/Name{Case Other(Type)}` | Make a case as `Case` or `Other(value)`; open with `#`. |
| Option | `Option[T]` · `Some(v)` · `None` | Open with `#`, `?` or `or_else`. |
| Result | `Result[T,E]` · `Ok(v)` · `Err(e)` | Open with `#`, `?` or `or_else`. |
| any type | `f/id[T](x:T)>T` · `r/Box[T]{v:T}` | `--check` keeps what `T` is in each call and in each value ([GENERICS.md](GENERICS.md)). |
| JSON | `json_read(text,Note)` | `Result[Note,S]`: a value of that type, or what is wrong and where ([JSON.md](JSON.md)). |
| closure | `\|x\|x+1` · `\|a,b\|{…}` | A value; call it as `g(value)`. Its type is `Fn(I,S)>B`: what it takes, and what it gives ([below](#what-a-function-takes-and-gives-fnib)). |
| List / Map / Tensor | `L[I]` · `M[S,I]` · `Ten[F]` | `[1,2,3]`, `get(xs, i)`, `get_or(xs, i, other)`, `map_new()`/`map_set`/`map_at`/`map_get`/`map_or`/`map_del`/`keys`, `tensor([...])`/`tensor_get`. `get_or(xs, i, other)` gives `other` when `i` is not in the list. `map_set` gives a map; the map that was passed in stays as it was. `keys(m)` walks the names. |
| Bytes | `Bytes` | `bytes(16)`, `bytes("hi")`, `bytes([1,2])`, `byte_at(b,i)`, `byte_put(b,i,x)`, `bytes_cut(b,from,to)`, `bytes_join(a,b)`, `len(b)` ([below](#bytes)). |
| Box | `Box[T]` | `box(x)`, `b.value`, `box_set(b,x)`, `box_put(b,i,x)`, `box_push(b,x)`, `box_at(b,i)`: one value that all who have the box see ([below](#a-box)). |
| Epistemic | `V[T]` · `Inf[T]` · `Tn[T]` | Verified, Inferred, Tainted. A verifier returns `V[S,use]` (`use` is `path`, `sql`, `shell`, `program`, `html` or `url`). |
| module value | `v/name:I=0` | It stays from one call to the next. Only its module uses it, with `/state` ([below](#what-a-module-remembers-v)). |
| debug print | `dbg(x)` | Writes the file, the line, the expression and the value to standard error, and gives `x`. Needs `/io`. |

## Reading a file

A line that begins with `//` is a comment, and so is `//` after a statement. One top-level item is one line: `m/`, `i/`, `f/`, `r/`, `e/`. Inside `{` `}` a line break is only space. `lyn --fmt` changes spaces and indent, and keeps comments and the line breaks between items. It drops empty lines at the end of the file and ends the last line with a line break. `lyn --fmt --compact` drops every empty line. A file in the easy form has its own layout ([EASY.md](EASY.md#layout)).

`:=` makes a name. A second `:=` of the same name in the same function is allowed, and the name then means the new value.

| Done first | Form | Order |
|---|---|---|
| 1 | a call, a field, `[]` | before the operators |
| 2 | `*` `/` | from the left: `8/2/2` is `2` |
| 3 | `+` `-` | from the left |
| 4 | a comparison, such as `<` | before `and` |
| 5 | `and` | stops early |
| 6 | `or` | stops early |

`and` and `or` stop early: the right side is not read when the left side already decides.

## What Lyn does not have here

A function or a record cannot declare its own type name with a bound. #717 is that gap. There is no interface form: #781. Tasks are functions of a kit, and not a form (#782): [TASKS.md](TASKS.md). There is no macro form, and no issue asks for one. A record field has no private mark: `.f/` is the public function, and a field is read as `value.field`. A host call is a built-in, listed in `docs/BUILTINS.md`, not a form of its own.

A file the reader cannot finish is not a program. This one ends inside a call:

```text
lyn: line 3: `)` has to be here, for the `(` of line 2, and there is the end of the file in parse.lyn
```

The file was `m/bad` and a `main` whose `print(1` was not closed. `lyn --check` ended with exit 1.

## Comments

```lyn
m/comments
// a comment on its own line
f/main()>U/io{
  print(1) // after a statement
}
```
```text
1
```

## A line break inside a call

```lyn
m/breaks
f/main()>U/io{
  print(
    1+
    2)
}
```
```text
3
```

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

```lyn
m/pane
.f/pane(p:I)>S{#p{0>"Explorer"1>"Structure"_>"Pane"}}
f/main()>U/io{print(pane(0)) print(pane(1)) print(pane(2))}
```
```text
Explorer
Structure
Pane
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

`/io`, `/fs` and `/net` go up: who calls a function with one of them has it too. `/ffi` and `/state` are of the function that does it, and who calls that one does not say them.

## What a module remembers `v/`

`v/name:I=0` is a value that stays from one call to the next. It has its type and its first value, in one line.

```lyn
m/remembers
v/seen:I=0
v/names:M[S,I]=map_new()
.f/number(name:S)>I/state{
  #map_get(names,name){Some(n)>{^n} None>{}}
  seen=seen+1
  names=map_set(names,name,seen)
  ^seen
}
f/main()>U/io{
  print([number("Ana"),number("Bob"),number("Ana"),number("Zoë")])
}
```
```text
[1, 2, 1, 3]
```

- Only the functions of that module read it and change it. To other modules it does not exist: they call a function.
- Who reads it or changes it says `/state`, or `--check` refuses it: `E311: seen needs / state`.
- The name is of the whole file. A parameter, a variable or a function with the same name is refused (`E315`).
- The first value is worked out once, the first time that somebody reads it. It cannot read another `v/`.
- It always has the type that it says: `seen="a"` is refused, and so is a value of JSON of another type, when it runs.
- What comes from outside and is kept there is from outside when it is read ([MARKS.md](MARKS.md)).
- A program has up to 4,096 of them. Each process has its own. What a child changes is not seen by its father.
- To change a key that a large map has already copies the map. A key that is new does not.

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

```lyn
m/control
f/main()>U/io{n:=0@n<3{n=(n+1)}?n==3{print("looped")}:{print("fail")}}
```
```text
looped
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

## Precedence

```lyn
m/precedence
f/main()>U/io{
  print(1+2*3)
  print((1+2)*3)
  print(8/2/2)
  print(2*3+4)
  print(1<2 and 3<4)
}
```
```text
7
9
2
10
true
```

## Bits, and what is left of a division

These are functions of `I`, and each one is one instruction or a few. In the [easy form](EASY.md) they are written with the signs of C++.

| Function | Easy form | |
|---|---|---|
| `bit_and(a,b)` `bit_or(a,b)` `bit_xor(a,b)` | `a & b` `a \| b` `a ^ b` | |
| `bit_not(a)` | `~a` | |
| `shl(a,n)` | `a << n` | What goes out at the left is lost, and that is no error. |
| `shr(a,n)` | `a >> n` | The sign stays. |
| `shr0(a,n)` | `a >>> n` | 0 comes in. |
| `mod(a,b)` | `a % b` | It has the sign of `a`. |

`n` goes from 0 to 63: another number is `E517`. `mod` by 0 is `E514`.

```lyn
m/bits
f/main()>U/io{
  c:=bit_or(shl(255,16),128)
  print(c)
  print(bit_and(shr(c,16),255))
  print(bit_xor(12,10))
  print(bit_not(0))
  print(shr(0-16,2))
  print(shr0(0-16,60))
  print(mod(0-7,2))
}
```
```text
16711808
255
6
-1
-4
15
-1
```

## `and` and `or` stop early

```lyn
m/early
f/left()>B/io{print("L") ^true}
f/right()>B/io{print("R") ^true}
f/main()>U/io{
  print(left() or right())
  print(right() and false)
}
```
```text
L
true
R
false
```

## A name written twice

```lyn
m/shadow
f/main()>U/io{
  n:=1
  n:=2
  print(n)
}
```
```text
2
```

## `break` and `continue` in a nested loop

```lyn
m/nested
f/main()>U/io{
  i:=0
  @i<3{
    i=i+1
    j:=0
    @j<3{
      j=j+1
      ?j==2{continue}
      ?i==3{break}
      print(i*10+j)
    }
  }
}
```
```text
11
13
21
23
```

## `?` on a Result and on an Option

```lyn
m/question
f/half(n:I)>Result[I,S]{?n==0{^Err("zero")} ^Ok(n/2)}
f/twice(n:I)>Result[I,S]{h:=half(n)? ^Ok(h+h)}
f/find(n:I)>Option[I]{?n==1{^Some(5)} ^None}
f/add(n:I)>Option[I]{v:=find(n)? ^Some(v+1)}
f/main()>U/io{
  #twice(8){Ok(v)>{print(v)} Err(e)>{print(e)}}
  #twice(0){Ok(v)>{print(v)} Err(e)>{print(e)}}
  #add(1){Some(v)>{print(v)} None>{print("none")}}
  #add(2){Some(v)>{print(v)} None>{print("none")}}
}
```
```text
8
zero
6
none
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

## What a function takes and gives: `Fn(I)>B`

A parameter, a field or a result that is a function says its types as the head of a function does. `Fn()>I` takes nothing, and `Fn(S)>U` gives nothing.

```lyn
m/gives
f/twice(g:Fn(I)>I,x:I)>I{^g(g(x))}
f/add(n:I)>Fn(I)>I{^|x|x+n}
f/map2[A,B](xs:L[A],f:Fn(A)>B)>L[B]{
  out:=[]
  %x~xs{out=push(out,f(x))}
  ^out
}
f/main()>U/io{
  print(twice(|a|a*3,2))
  print(twice(add(10),1))
  print(str_join(map2([1,2],|a|str_int(a)),"-"))
}
```
```text
18
21
1-2
```

`--check` looks at who calls it and at who gives it:

```text
lyn: E310: `twice` takes Fn(I)>I as `g`, and here it gets Fn(S)>S (in fn wrong.main) at wrong.lyn:5
lyn: E310: `twice` takes Fn(I)>I as `g`, and here it gets a function that takes 2 (in fn wrong.main) at wrong.lyn:6
lyn: 2 mistakes
```

- `Fn` alone is a function of nobody knows what. What is wrong with it is seen when it runs, as with a value of `json_parse`. A number or a text in its place is refused.
- A function that takes `F` is not a `Fn(I)>..`, and one that gives an `I` is not a `Fn(..)>F`: write `1.0`.
- It may be in a list, an Option, a map, an enum or a record: `L[Fn(I)>I]`, `r/Button{name:S act:Fn(S)>U}`. A function in a field gets a name first: `act:=b.act`, and then `act("a")`.
- The effects are not in the type: who makes a closure, or gives a function as a value, says them in its head.
- `list_map` and `list_filter` look at the function with what the list has, and what `list_map` gives is a list of what its function gives.
- While it runs nothing of this is looked at, so it costs nothing.

`tests/dogfood/fn_types.lyn` has 40 programs that are refused and 14 that are right.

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

A map is read in three ways, by what is wanted when the key is not there:

| Call | The key is there | The key is not there |
|---|---|---|
| `map_at(m,k)` | the value | the program stops with `E515` and names the key |
| `map_or(m,k,other)` | the value | `other` |
| `map_get(m,k)` | `Some(value)` | `None` |

`map_at`, `map_or` and `map_get` read JSON and records too, so a field of a field is `map_at(map_at(j,"user"),"name")`. The `null` of JSON is there and is `None`: `map_get` gives `Some(None)` for it. An object of JSON does not change. `map_del(m,k)` gives the map without that key, in the order the others had, and the same map when the key is not there. The map that was passed in keeps it.

```lyn
m/without
f/main()>U/io{
  m:=map_set(map_set(map_set(map_new(),"Ana",30),"Zoë",41),"Bob",25)
  n:=map_del(m,"Zoë")
  print(m)
  print(n)
  print(map_del(n,"Zoë"))
  print([map_at(m,"Zoë"),map_or(n,"Zoë",0)])
  print(map_get(n,"Zoë"))
}
```
```text
{Ana:30,Zoë:41,Bob:25}
{Ana:30,Bob:25}
{Ana:30,Bob:25}
[41, 0]
None
```

`map_del` of a key that is not the last one copies the names and the values that stay, so taking many keys out of a large map one by one costs as many copies. To leave out many, build the map that stays.

```lyn
m/fields
f/main()>U/io{
  m:="{\"user\": {\"name\": \"Ana\", \"nick\": null}, \"tags\": [\"a\", \"b\"]}"
  j:=json_parse(m)
  n:=1
  n=n+1
  print([map_at(map_at(j,"user"),"name"),get(map_at(j,"tags"),1),n])
  print([map_at(map_at(j,"user"),"nick")==None,map_get(j,"age")==None,map_or(j,"age",0)])
}
```
```text
[Ana, b, 2]
[true, true, 0]
```

## Bytes

A text ends at its first byte 0. `Bytes` is as many bytes as it says, and any of them may be 0: a picture, a packed file, what a protocol sends.

```lyn
m/picture
f/main()>U/io{
  b:=bytes([137,80,78,71,0,0,2,128])
  old:=b
  b=byte_put(b,0,7)
  print([len(b),byte_at(b,0),byte_at(old,0)])
  print([big_at(b,4,4),little_at(b,4,4)])
  print(bytes_cut(b,1,4))
  print(text_of(bytes_cut(b,1,4)))
  print(text_of(b))
  s:=0
  %x~bytes_join(bytes("AB"),bytes(2)){s=s+x}
  print(s)
}
```
```text
[8, 7, 137]
[640, 2147614720]
Bytes[80, 78, 71]
Some(PNG)
None
131
```

| Call | What it gives |
|---|---|
| `bytes(x)` | `x` bytes that are 0 when `x` is a number, or the bytes of a text, or those that a list of numbers says |
| `byte_at(b,i)` | the byte at `i`, a number from 0 to 255 |
| `byte_put(b,i,x)` | the same bytes with `x` at `i` |
| `bytes_cut(b,from,to)` | the bytes from `from` up to `to`, without that one |
| `bytes_join(a,b)` | those of `a` and then those of `b` |
| `big_at(b,i,n)` `little_at(b,i,n)` | the number of `n` bytes (1 to 8) at `i`, with its largest part first, or its smallest |
| `big_put(b,i,n,x)` `little_put(b,i,n,x)` | the same bytes with the number `x` in those `n` |
| `text_of(b)` | `Some(text)`, or `None` when a byte is 0 or they are not UTF-8 |
| `read_bytes(path)` `write_bytes(path,b)` | the whole file (`/fs`) |
| `net.read_bytes(h,n)` `net.write_bytes(fd,b)` | the same by the network ([NETWORK.md](NETWORK.md)) |

- A place that is not there is `E515`, and a number that does not fit is `E517`. Nothing outside of the bytes is read or written.
- It is a value, as a list is: who had `b` before a change still has the same bytes. `b=byte_put(b,i,x)` does not copy the others.
- `big_at` of 1 to 7 bytes is never less than 0. With 8 bytes it is the `I` with those bits.
- `==` compares what two of them have. `%x~b{…}` goes over the numbers. `json_stringify(b)` writes a list of numbers.
- What `read_bytes` and `net.read_bytes` give comes from outside, and so does all that is made of it ([MARKS.md](MARKS.md)).

## A box

A value of Lyn does not change when another variable gets another one. A box is the exception that a program asks for: one value that all who have the box see. What a function does to it stays, and a large list that goes to a function is not copied to change it.

```lyn
m/boxes
f/move(board:Box[L[I]],i:I)>U{box_put(board,i,7)}
f/main()>U/io{
  b:=box([0,0,0])
  c:=b
  move(c,1)
  print(b.value)
  x:=b.value
  box_push(b,5)
  print([x,b.value])
  print([b==c,b==box([0,7,0,5]),b.value==[0,7,0,5]])
}
```
```text
[0, 7, 0]
[[0, 7, 0], [0, 7, 0, 5]]
[true, false, true]
```

| Call | What it does |
|---|---|
| `box(x)` | a new box with `x` in it: `Box[T]`, where `T` is the type of `x` |
| `b.value` or `box_get(b)` | what is in it, as any other value: who has it does not see the changes that come after |
| `box_set(b,x)` | the box has `x` from now on, of the same type |
| `box_at(b,i)` | one thing of its list or of its `Bytes`, or of its map by its name |
| `box_put(b,i,x)` | the same, to change it where it is. A name that its map has not is new |
| `box_push(b,x)` | its list gets one more |
| `box_len(b)` | how many things it has |
| `box_find(b,k)` `box_or(b,k,other)` | `map_get` and `map_or` of its map |

- There is no address, nothing to give back, and no box without a value. It lives while somebody has it, also after the function that made it.
- A place that is not in the list is `E515`, when it is read and when it is changed.
- `==` asks if it is the same box. `b.value==c.value` compares what they have.
- A record may have a box, and a box a record. `box_put` changes the list of a box where it is, and one that is in a record of the box is copied: put the box in the record, `Game{board:box([..]) moves:0}`.
- `b.value` gives all of a list, and the next change copies it once. To look at one thing use `box_at`. To read all of a list, `xs:=b.value` first: then it takes what a list takes, and `box_at` in a loop takes 4 to 8 times that.
- Tasks of one process share it. Another process, as in `task.map`, has a copy.
- `--check` does not tell one box from another when it looks where a value comes from: a text from outside that goes to one box may be in any ([MARKS.md](MARKS.md)).

What it saves: `lyn tests/dogfood/box.lyn show`, where a function changes one number of a list. Times in ms, on a computer with 2 cores:

| Numbers | Changes | The list goes and comes back | Its box | A record with the list | The record with boxes |
|---|---|---|---|---|---|
| 3 | 2,000,000 | 147 | 39 | 225 | 60 |
| 100 | 200,000 | 125 | 3 | 140 | 11 |
| 10,000 | 20,000 | 1334 | 1 | 1175 | 0 |
| 100,000 | 2,000 | 1504 | 1 | 2703 | 1 |

## Epistemic types: `V`, `Inf` and `Tn`

```lyn
m/marks
f/name(s:Tn[S])>Result[V[S,path],S]{
  ?str_contains(s,"/"){^Err("a path has no slash here")}
  ^Ok(str_concat("/tmp/",s))
}
f/keep(x:Inf[S])>S{^x}
f/show(x:Tn[S])>U/io{print(x)}
f/main()>U/io{
  #name(infer("report-7")){Ok(p)>{print(p)} Err(e)>{print(e)}}
  #name(infer("a/b")){Ok(p)>{print(p)} Err(e)>{print(e)}}
  print(keep(infer("guess")))
  show(infer("outside"))
}
```
```text
/tmp/report-7
a path has no slash here
guess
outside
```

A refused text is an `Err`. It is not a path. [MARKS.md](MARKS.md) says how the marks are made and how they move.

## When a contract fails

A failed `@pre` or `@post` ends with `E503`. A function over its `@fuel` ends with `E504`. These runs ended with exit 1:

```text
lyn: E503: precondition failed in cap (in fn pre.cap) at /tmp/syn1189/pre.lyn:2
  called from pre.main at /tmp/syn1189/pre.lyn:3
lyn: E503: postcondition failed in cap (in fn post.cap) at /tmp/syn1189/post.lyn:2
  called from post.main at /tmp/syn1189/post.lyn:3
lyn: E504: fuel exhausted (in fn fuel.spin) at /tmp/syn1189/fuel.lyn:2
  called from fuel.main at /tmp/syn1189/fuel.lyn:3
```

The calls were `cap(-1)` with `@pre{n>=0}`, `cap(4)` with `@post{ret<=3}`, and `spin(20)` with `@fuel{3}`.

`map_set` leaves the map it was given. `map_get` of the old map printed `Some(0)`, of the new map `Some(1)`, and `map_or` of a missing key printed `9`.
