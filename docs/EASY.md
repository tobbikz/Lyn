# Easy syntax

Lyn reads two forms of the same language: this one, for people, and the compact one of [SYNTAX.md](SYNTAX.md). The owner approved the design on 2026-12-30 for [#1140](https://github.com/tobbikz/Lyn/issues/1140).

```sh
lyn app.lyn              # runs it, in either form
lyn --check app.lyn      # types and effects, in either form
lyn --aot app.lyn -o app # one binary, from either form
lyn easy old.lyn         # prints a compact file in the easy form
lyn compact app.lyn      # prints an easy file in the compact form
```

The easy syntax looks like C++ with less to write: braces, `//`, `if`, `while`, `return`, `switch`, `struct` and `enum`, and no semicolons, no required types and no required `main`.

## How it works

```mermaid
flowchart LR
  E["app.lyn, easy form"] --> T[translator]
  T --> C[compact form]
  C --> K["--check, lyn FILE, --aot"]
```

- A translator written in Lyn (`std/from_easy.lyn`, and `std/to_easy.lyn` for the way back) turns the easy form into the compact form. The checker, the code generator and the optimizer stay as they are. The compiler gets only the hook that calls the translator.
- The file on disk keeps the form its author wrote. Both forms use `.lyn`.
- A file is compact when its first line of code starts with `m/`, `i/`, `f/`, `.f/`, `r/` or `e/`. Any other file is easy. One file has one form.
- `lyn FILE`, `lyn --check FILE` and `lyn --aot FILE` take either form. A module in one form can import a module in the other.
- `lyn easy FILE` prints the easy form and `lyn compact FILE` prints the compact form.
- The two forms mean the same program. The translator adds nothing that the compact form cannot say.
- An error names the line of the file its author wrote. What the translator finds says the column too, in the words of the easy form; what `--check` finds after it says types by their compact names, such as `I`.
- `lyn --fmt` lays out a file in the easy form ([below](#layout)), and `lyn easy` writes with the same layout.

## A first program

```easy
print("Hello")
```

## The same program in both forms

```easy
struct User { name, age }

// Finds a user by age.
fn find(users, age) {
    for u in users {
        if u.age == age { return u }
    }
    return none
}

users = [User("Ana", 30)]
u = find(users, 30)
if u != none {
    print("Found {u.name}, age {u.age}")
} else {
    print("Nobody")
}
```

```lyn
m/users
r/User{name:S age:I}
// Finds a user by age.
f/find(users:L[User],age:I)>Option[User]{
  %u~users{
    ?u.age==age{^Some(u)}
  }
  ^None
}
f/main()>U/io{
  users:=[User{name:"Ana" age:30}]
  u:=find(users,30)
  #u{
    Some(u)>{print(str_join(["Found ",u.name,", age ",str_int(u.age)],""))}
    None>{print("Nobody")}
  }
}
```
```text
Found Ana, age 30
```

## More forms

```easy
enum Shape { Dot, Circle(int) }

fn area(s) ensures ret >= 0 {
    switch s {
        case Dot { return 0 }
        case Circle(r) { return 3 * r * r }
    }
}

fn half(n) {
    if n % 2 != 0 { return Err("odd") }
    return Ok(n / 2)
}

fn quarter(n) {
    h = try half(n)
    return half(h)
}

total = 0
for i in 0..3 { total += i }
xs = [1, 2]
xs += [3]
xs[0] = 9
m = {"a": 1}
twice = (x) => x * 2
if total > 5 { print("big") } else if total > 2 { print("some") } else { print("small") }
print(xs[0])
print(m["a"])
print(twice(area(Circle(2))))
switch quarter(8) {
    case Ok(v) { print(v) }
    case Err(e) { print(e) }
}
print(upper(sys.base("/tmp/home")))
```

```lyn
m/more
i/sys
e/Shape{Dot Circle(I)}
f/area(s:Shape)>I@post{ret>=0}{
  #s{Dot>{^0} Circle(r)>{^3*r*r}}
}
f/half(n:I)>Result[I,S]{?mod(n,2)!=0{^Err("odd")} ^Ok(n/2)}
f/quarter(n:I)>Result[I,S]{h:=half(n)? ^half(h)}
f/main()>U/io{
  total:=0
  %i~range(0,3){total=total+i}
  xs:=[1,2]
  xs=push(xs,3)
  xs=list_set(xs,0,9)
  m:=map_set(map_new(),"a",1)
  twice:=|x|x*2
  ?total>5{print("big")}:{?total>2{print("some")}:{print("small")}}
  print(get(xs,0))
  print(map_at(m,"a"))
  print(twice(area(Circle(2))))
  #quarter(8){Ok(v)>{print(v)} Err(e)>{print(e)}}
  print(str_upper(sys.base("/tmp/home")))
}
```
```text
some
9
1
24
2
HOME
```

JSON by name, a text as it is written, and `++n`:

```easy
m = """{"user": {"name": "Ana", "nick": null}, "tags": ["a", "b"]}"""
j = json_parse(m)
n = 1
++n
print(j["user"]["name"], n)
print(j["user"]["nick"] == none, map_get(j, "age") == none)
```

```lyn
m/fields
f/main()>U/io{
  m:="{\"user\": {\"name\": \"Ana\", \"nick\": null}, \"tags\": [\"a\", \"b\"]}"
  j:=json_parse(m)
  n:=1
  n=n+1
  print(str_join([map_at(map_at(j,"user"),"name"),str_int(n)]," "))
  print(str_join([json_stringify(map_at(map_at(j,"user"),"nick")==None),json_stringify(map_get(j,"age")==None)]," "))
}
```
```text
Ana 2
true true
```

## Layout

`lyn --fmt FILE` prints an easy file with one layout, `lyn --fmt FOLDER` writes it, and `lyn --fmt --check` names the files that would change and ends with 1. Only the space between the pieces changes. This file:

```text
import sys
struct P { x, y }
fn add(a, b) {
 return a+b
}
fn sign(n){ if n<0{return -1}else if n==0 {return 0}
  x=[1,2];return len(x) } // two things
print(add(1,2),P(3,4).y)
```

becomes:

```text
import sys

struct P { x, y }

fn add(a, b) {
    return a + b
}

fn sign(n) {
    if n < 0 { return -1 } else if n == 0 { return 0 }
    x = [1, 2]
    return len(x)
} // two things

print(add(1, 2), P(3, 4).y)
```

- Four spaces for each block, one statement in each line, and no `;`.
- A space on each side of a sign of two values, and after a comma. None inside `( )`, `[ ]` and the `{ }` of a map.
- A block that was in one line stays there when it has one statement and the line has up to 100 letters. The blocks of an `if` with its `else` are all so, or none is.
- An empty line on each side of a function, and between the imports, the types, the `global` values and the statements. Any other empty line stays, and two or more become one.
- The line breaks inside `( )`, `[ ]` and the `{ }` of a map stay. So do comments and texts.

A file with a mistake is not laid out: the mistake is said, and nothing is written.

## Types, effects and names

```easy
module said

fn twice(n) {
    return n * 2
}

fn greet(string name) uses io {
    print("hi " + name)
}

public int half(int n) pure {
    return n / 2
}

compact = "m/a\nf/main()>U/io\{print(1)}\n"
greet("Ana")
print(twice(4), half(4), contains(compact, "\{print"))
```

```lyn
m/said
f/twice(n:I)>I{
  ^n*2
}
f/greet(name:S)>U/io{
  print(str_concat("hi ",name))
}
.f/half(n:I)>I{
  ^n/2
}
f/main()>U/io{
  compact:="m/a\nf/main()>U/io{print(1)}\n"
  greet("Ana")
  print(str_join([str_int(twice(4))," ",str_int(half(4))," ",json_stringify(str_contains(compact,"{print"))],""))
}
```
```text
hi Ana
8 2 true
```

**Types.** A type may be left out when something in the program says it: `twice(4)` says that `n` is an `int`. It has to be there when nothing does, as in a `public fn` that this file does not call, or an empty list that nobody fills. `lyn easy` writes all of them: the compact file has them, and without one a function that nobody calls could not be read again.

**Effects.** They are found by themselves, so `uses` may be left out, as in `twice` and in the statements outside of functions. Write `uses io` when a function may have that effect and no other, and `pure` when it may have none: then `--check` refuses a change that brings one in. `lyn easy` writes `uses` only when the head of the compact file says an effect that the function does not need.

**`\{`.** In a text `{` begins a value. A text with a program in the compact form, as `compact` above, has `\{` for each `{` that is only a sign, or it is between `"""` and `"""`.

**Names.** These are the names to use in the easy form. The compact ones are the same functions and go on working:

| Use | The same |
|---|---|
| `len(s)` | `str_len(s)`, and `len` of a list or a map |
| `contains(s, t)` | `str_contains` |
| `split(s, ",")` `join(xs, ",")` | `str_split` `str_join` |
| `trim(s)` `upper(s)` `lower(s)` | `str_trim` `str_upper` `str_lower` |
| `replace(s, a, b)` | `str_replace` |
| `xs[0]` `m["a"]` | `get` `map_at` |
| `a + b` of two texts, `"{n}"` | `str_concat` `str_int` `str_float` |
| `str_find` `str_slice` `push` `keys` `map_or` `print` | they have only this name |

## The other commands

`lyn lint FILE` and `lyn fix FILE` take an easy file, and say its own lines. `lyn fix` adds to `uses` the effect that is missing. It does not touch a function that says `pure`.

## Every form

| Compact | Easy |
|---|---|
| `m/app` | `module app`, or the name of the file |
| `i/sys` | `import sys`, or found from `sys.base(...)` |
| `f/add(a:I,b:I)>I{^a+b}` | `fn add(a, b) { return a + b }` or `int add(int a, int b) { return a + b }` |
| `.f/add(...)` | `public fn add(...)` |
| `f/main()>U/io{...}` | statements outside of any function, or `fn main() { ... }` |
| `x:=1` then `x=2` | `x = 1` then `x = 2` |
| a second `x:=1` | `let x = 1` |
| `v/seen:I=0` | `global seen = 0` or `global int seen = 0`, outside of any function |
| `?a{...}:{?b{...}:{...}}` | `if a { ... } else if b { ... } else { ... }` |
| `@a{...}` | `while a { ... }` |
| `%x~xs{...}`, `%i~range(0,9){...}` | `for x in xs { ... }`, `for i in 0..9 { ... }` |
| `#e{Ok(v)>{...} _>{...}}` | `switch e { case Ok(v) { ... } default { ... } }` |
| `^x` | `return x` |
| `v:=f()?` | `v = try f()` |
| `r/P{x:I y:I}`, `P{x:1 y:2}` | `struct P { int x, int y }`, `P(1, 2)` or `P(x: 1, y: 2)` |
| `e/E{Dot Pt(I)}` | `enum E { Dot, Pt(int) }` |
| `\|x\|x*2`, `\|x\|{...}` | `(x) => x * 2`, `(x) => { ... }` or a `fn` inside a function |
| `@pre{a}@post{b}@fuel{9}` | `requires a ensures b fuel 9` before the `{` |
| `and`, `or`, `not` | `&&`, `\|\|`, `!`, and the words too |
| `bit_and(a,b)` `bit_or(a,b)` `bit_xor(a,b)` `bit_not(a)` | `a & b` `a \| b` `a ^ b` `~a`: they hold more than a comparison and less than a sum, so `a & 1 == 1` is `(a & 1) == 1` |
| `shl(a,n)` `shr(a,n)` `shr0(a,n)` `mod(a,b)` | `a << n` `a >> n` `a >>> n` `a % b`, and `a <<= n`, `a &= b` as `a += b` |
| `defer close(fd)` `defer{..}` | `defer close(fd)` `defer { .. }` |
| `json_read(s,L[I])` | `json_read(s, list<int>)` |
| `// note`, `/// doc` | the same |

| Compact type | Easy type |
|---|---|
| `I` `F` `S` `B` `U` | `int` `float` `string` `bool` `void` |
| `L[I]` `M[S,I]` `Fn` `Json` `Ten[F]` | `list<int>` `map<string, int>` `func` `json` `tensor<float>` |
| `Fn(I,S)>B` `Fn()>U` | `func<bool(int, string)>` `func<void()>` |
| `Option[I]` `Result[I,S]` | `Option<int>` `Result<int, string>` |
| `V[S,path]` `Inf[S]` `Tn[S]` | `Verified<string, path>` `Inferred<string>` `Tainted<string>` |

## Rules

- **Lines.** A line break ends a statement. `;` is needed only between two statements on one line. A line that ends with an operator or a comma, or is inside `(` or `[`, goes on.
- **Parentheses** around the condition of `if`, `while`, `for` and `switch` are optional. Braces are required.
- **Variables.** The first `x = ...` in a function makes `x`, and later ones change it. A variable made inside a block lives as it does in the compact form.
- **`global seen = 0`**, outside of any function, is a value that the module remembers from one call to the next. Any function of the file reads it and changes it with `seen += 1`, and no other file does. A variable with that name is an error. Inside `if last != none { ... }` a `global` is still an `Option`, as another function may have changed it: write `v = last` first.
- **`switch`** runs one case and needs no `break`. It covers every case or has `default`.
- **`"""`** begins a text that is as it is written, up to the next `"""`: `{`, `"` and `\` are themselves, and it may have several lines. A line break right after the first `"""` is not of the text. `{x}` is not replaced in it.
- **JSON.** `j["name"]` is the value of a field of `json_parse`, and `j["user"]["name"]` and `j["tags"][0]` go further in. When it is not there the program stops and names it (`E515`); `map_or(j, "name", "?")` and `map_get(j, "name")` are for what may be missing. `null` is there and is `none`. An object does not change: [JSON.md](JSON.md) reads it as a record, that does.
- **`++n` and `--n`** are `n++` and `n--`: a line of their own, and never a value inside another one.
- **`none`** is `None`. Where an `Option` is expected, a plain value becomes `Some(value)`. Inside `if u != none { ... }`, `u` is the value it holds.
- **Comments** stay where they are in both directions.

## What the translator fills in

- **Types.** It finds them from the values, the uses and the calls in the program. A function called with two different types is written once for each. `fn first<T>(list<T> xs)` says it by hand. When it cannot find a type, as in a `public fn` that nothing calls, it asks for that type and names the parameter.
- **Effects.** It adds `/io`, `/fs`, `/net` and the others as `lyn fix` does. `fn load() uses fs { ... }` allows only those named, and `fn calc() pure { ... }` allows none.
- **Imports.** `sys.base(...)` imports `sys` when `sys` is a module and no variable has that name.
- **`main`.** Statements outside of functions become `main`. A file has those or its own `main`, never both.

## Short forms

| Easy | Compact |
|---|---|
| `x += 1`, `x++`, `++x` | `x=x+1` |
| `xs[0]`, `xs[0] = 5` | `get(xs,0)`, `xs=list_set(xs,0,5)` |
| `xs += [4]` | `xs=push(xs,4)`, one `push` for each item |
| `m = {"a": 1}` | `m:=map_set(map_new(),"a",1)` |
| `m["a"]`, `m["a"] = 2` | `map_at(m,"a")`, `m=map_set(m,"a",2)` |
| `a % b` | `a-a/b*b` |
| `p.x = 5` | `p=P{x:5 y:p.y}`, the record made again |
| `"age {n}"`, `"age " + n` | the pieces joined, each made text |
| `print("total", n)` | one `print`, a space between the pieces |
| `upper(s)` `lower(s)` `split(s, ",")` `trim(s)` | `str_upper` `str_lower` `str_split` `str_trim` |

Every compact name still works. A function of the program with the same name as a short form wins. `\{` is a brace inside a text. In a text, a list or a map is written as JSON.

## Migrating a compact file by hand

This section is a translation recipe for reading a compact `.lyn` file and writing the same program in the easy form. The easy form means the same program; Lyn translates it to the compact form before checking and running it.

You can ask `lyn easy old.lyn` for a first draft and then clean it by hand, or write the easy file directly. The examples below start from the compact form because that is the form most of the repository is written in.

### A lambda, line by line

The compact program:

```text
m/a
i/q
f/main()>U/io{
  g:=|x|x+1
  print(g(1))
}
```

maps line by line as follows:

| Compact | Easy | What it means |
|---|---|---|
| `m/a` | `module a` | The module name. The `module` line may be omitted when the file is named `a.lyn`. |
| `i/q` | `import q` | Import `q.lyn` from `std/` or from the folder beside the file. `i/sys` is `import sys`, not `import q`. If `q.lyn` does not exist, Lyn says `there is no module q`. |
| `f/main()>U/io{` | statements at the top level, or `fn main() {` | `U` means no return value; `/io` allows the `io` effect. Effects are inferred in the easy form, or you can write `fn main() uses io {`. Choose either top-level statements or `fn main()`, never both. |
| `g:=|x|x+1` | `g = (x) => x + 1` | `:=` makes `g`; `|x|` is the head of a function and its body is `x+1`. A nested `fn g(x) { return x + 1 }` does the same. |
| `print(g(1))` | `print(g(1))` | Calling `g` with `1` and printing it is the same in both forms. |
| `}` | `}` or nothing | Close `fn main`, or remove it when you used top-level statements. |

The same program with `main` implicit:

```easy
module a

g = (x) => x + 1
print(g(1))
```

```lyn
m/a
f/main()>U/io{
  g:=|x|x+1
  print(g(1))
}
```
```text
2
```

With `fn main` explicit it is:

```text
module a

fn main() {
    g = (x) => x + 1
    print(g(1))
}
```

Both run and print `2`. `import q` is omitted from the runnable pair because `q.lyn` is not in this repository; if your file has `i/q`, keep `import q` in your easy file.

### Why the first attempt fails

- `import sys` is the translation of `i/sys`, not of `i/q`. Use the same module name that appears after `i/`.
- `m/a` becomes `module a`; `module app` is for `m/app` (or a file named `app.lyn`).
- `fn main() { g }` is incomplete. `g` by itself is not a statement. The lambda line must become `g = (x) => x + 1`, and the call `print(g(1))` must be inside the same block.
- A file cannot have both top-level statements and its own `fn main`.
- `>U/io` is not written that way in easy. `U` becomes no return type, and `/io` is either inferred or written as `fn main() uses io { ... }`.

### The six steps

#### 1. Headers, types and imports

Put the module, imports, structs and enums at the top:

| Compact | Easy |
|---|---|
| `m/a` | `module a` (optional in `a.lyn`) |
| `i/sys` | `import sys` |
| `i/q` | `import q` (`q.lyn` has to exist) |
| `r/User{name:S age:I}` | `struct User { string name, int age }` or, with the types left to the translator, `struct User { name, age }` |
| `e/Shape{Dot Circle(I)}` | `enum Shape { Dot, Circle(int) }` |
| `.f/hello()` | `public fn hello()` |
| `// note`, `/// doc` | unchanged |

The type names are in [Every form](#every-form) above: `I` is `int`, `S` is `string`, `B` is `bool`, `F` is `float`, `L[T]` is `list<T>`, `M[K,V]` is `map<K, V>`, `Option[T]` is `Option<T>` and `Result[T,E]` is `Result<T, E>`.

#### 2. Function signatures

| Compact | Easy |
|---|---|
| `f/add(a:I,b:I)>I{^a+b}` | `fn add(a, b) { return a + b }` |
| the same with types written out | `int add(int a, int b) { return a + b }` |
| `f/load(path:S)>S/io,fs{...}` | `fn load(path) uses io, fs { ... }` |
| `f/calc(x:I)>I@pre{x>0}@post{ret>0}@fuel{9}{^x+1}` | `fn calc(x) requires x > 0 ensures ret > 0 fuel 9 { return x + 1 }` (the guards go before `{`) |
| `f/main()>U/io{...}` | top-level statements or `fn main() { ... }` |
| `.f/name(...)` | `public fn name(...)` |

`uses` lists the effects a function may use; `pure` allows none. When `uses` is omitted, the translator fills in the effects that the body and its calls need. This is why an easy function can have no `uses` line even when the compact form has `/io,fs`, and why one easy function can show `uses io, fs` while another does not.

#### 3. Statements

| Compact | Easy |
|---|---|
| `x:=1`, then `x=2` | `x = 1`, then `x = 2` |
| `?c{a}` | `if c { a }` |
| `?c{a}:{b}` | `if c { a } else { b }` |
| `?c{a}:{?d{b}:{e}}` | `if c { a } else if d { b } else { e }` |
| `@c{...}` | `while c { ... }` |
| `%x~xs{...}` | `for x in xs { ... }` |
| `%i~range(0,9){...}` | `for i in 0..9 { ... }` (the end is excluded) |
| `#e{Ok(v)>{...} _>{...}}` | `switch e { case Ok(v) { ... } default { ... } }` |
| `^x` | `return x` |
| `^` | `return` |
| `v:=f()?` | `v = try f()` |
| `x=x+1` | `x += 1` (or `x++`) |

The first `x = ...` in a function makes the variable; a later `x = ...` changes it. Use `let x = ...` only when you need to make a second variable with the same name. Braces are required around `if`, `while`, `for` and `switch`; parentheses around their condition are optional. `switch` needs no `break`, and it must cover every case or have a `default`.

#### 4. Expressions and short forms

| Compact | Easy |
|---|---|
| `get(xs,0)` | `xs[0]` |
| `list_set(xs,0,5)` | `xs[0] = 5` |
| `push(xs,4)` | `xs += [4]` |
| `map_new()` plus `map_set` | `m = {"a": 1}` |
| `map_at(m,"a")` | `m["a"]` |
| `map_set(m,"a",2)` | `m["a"] = 2` |
| `a-a/b*b` | `a % b` |
| `box_get(b)`, `box_set(b,5)` | `b.value`, `b.value = 5` |
| `box_at(b,0)`, `box_put(b,0,5)`, `box_push(b,5)` | `b.value[0]`, `b.value[0] = 5`, `b.value += [5]` |
| `byte_at(b,0)`, `b=byte_put(b,0,7)` | `b[0]`, `b[0] = 7` |
| `bytes_cut(b,8,16)`, `bytes_join(a,b)` | `b[8..16]`, `a + b` |
| `^str_concat("hi",name)` | `return "hi" + name` or `return "hi {name}"` |
| `str_join([...],"")` | `"..."` with `{...}` pieces, or `+` |
| `str_len(s)`, `str_contains(s,t)` | `len(s)`, `contains(s, t)` |
| `str_upper`, `str_lower`, `str_split`, `str_trim`, `str_join`, `str_replace` | `upper`, `lower`, `split`, `trim`, `join`, `replace` |
| `str_find`, `str_slice`, `str_int`, `sys.there` | the same names |

Every compact name still works, so `str_contains(s, t)` and `contains(s, t)` mean the same thing. The short names above are aliases the easy form knows. `len` works on strings, lists, maps and bytes, and on `b.value` of a box. `str_find`, `str_slice`, `str_int`, `str_float`, `str_concat` and the `sys.*` calls keep their compact names unless the table above names a short form.

`g:=|x|x+1` becomes `g = (x) => x + 1`. A block body is `(x) => { return x + 1 }`, and a nested function is `fn g(x) { return x + 1 }`. A function inside another can read variables outside it, but it cannot change them; a list or map change gives that variable a new value and other variables keep the old one.

For maps and options:

- `m["a"]` is the value, as `xs[0]` is. When the key is not there the program stops and names it: `E515: the map has no a`. For a key that may be missing, `map_or(m, "a", 0)` gives another value and `map_get(m, "a")` gives `none`. `if map_get(m, "a") != none { ... }` asks whether it is there.
- `m["a"] += 1` starts from 0 when the key is not there, so that counting needs nothing before it.
- `m = map_del(m, "a")` takes the key out. Another variable that had that map keeps it.
- `none` is `None`. Where an `Option` is expected, a plain value becomes `Some(value)`. Inside `if u != none { ... }`, `u` is the value it holds.
- `try f()` runs `f()` and gives its value when it is `Ok`; when it is `Err`, it returns that error from the current function.

`bytes` is the type `Bytes` ([SYNTAX.md](SYNTAX.md#bytes)): any bytes, also those that are 0.

```easy
b = bytes([1, 2, 3, 4])
old = b
b[0] = 7
print(len(b), b[0], old[0])
print(b[1..3])
print(big_at(b, 0, 2), little_at(b, 0, 2))
d = bytes("hi") + bytes(1)
print(d, text_of(d) == none)
```

```lyn
m/some_bytes
f/main()>U/io{
  b:=bytes([1,2,3,4])
  old:=b
  b=byte_put(b,0,7)
  print(str_join([str_int(len(b)),str_int(byte_at(b,0)),str_int(byte_at(old,0))]," "))
  print(bytes_cut(b,1,3))
  print(str_join([str_int(big_at(b,0,2)),str_int(little_at(b,0,2))]," "))
  d:=bytes_join(bytes("hi"),bytes(1))
  print(str_join([json_stringify(d),json_stringify(text_of(d)==None)]," "))
}
```
```text
4 7 1
Bytes[2, 3]
1794 519
[104,105,0] true
```

`b[8..16]` is only for bytes: a part of a list is `list_slice(xs, a, b)`, and one of a text `str_slice(s, a, b)`.

Watch out for text: `print("total", n)` prints one space between the pieces, while compact `str_join(["total",str_int(n)],"")` puts no space. Use `print("total{n}")` or `print("total" + n)` when you need no space. In a text, write `\{` for a literal brace, and `{expr}` for an inserted value. JSON is easier between `"""` and `"""`.

#### 5. Check the small surprises

- `7 / 2` is `3`, and `-7 % 2` is `-1`, as in C++.
- `range(0, 9)` and `0..9` both stop before `9`.
- `and`, `or` and `not` are words like `&&`, `||` and `!`; both are accepted.
- Semicolons are not needed at the end of a line; they are needed only between two statements on one line.
- A line that ends in an operator or a comma continues on the next line, as does a line inside `(` or `[`.

#### 6. Check, run, compare

```sh
lyn --check app.lyn
lyn app.lyn
lyn compact app.lyn   # what the easy file becomes in the compact form
lyn easy old.lyn      # a first draft of an easy file from a compact one
```

`lyn --fmt`, `lyn lint` and `lyn fix` take easy files too ([Layout](#layout) and [The other commands](#the-other-commands)).

### A larger migration

This program uses a struct, a list, a `for` loop, a map, `try`, `switch` and `or_else`:

```easy
module migrate

struct Point { x, y }

fn describe(p) {
    return "({p.x}, {p.y})"
}

fn divide(a, b) {
    if b == 0 { return Err("zero") }
    return Ok(a / b)
}

fn check(a, b) {
    v = try divide(a, b)
    return Ok(v)
}

points = [Point(1, 2), Point(3, 4)]
total = 0
for p in points {
    total += p.x
}
m = {"total": total}
print(describe(points[0]))
print(m["total"])
switch check(6, 2) {
    case Ok(v) { print(v) }
    case Err(e) { print(e) }
}
switch check(6, 0) {
    case Ok(v) { print(v) }
    case Err(e) { print(e) }
}
```

Its compact form is:

```lyn
m/migrate
r/Point{x:I y:I}
f/describe(p:Point)>S{
  ^str_join(["(",str_int(p.x),", ",str_int(p.y),")"],"")
}
f/divide(a:I,b:I)>Result[I,S]{
  ?b==0{
    ^Err("zero")
  }
  ^Ok(a/b)
}
f/check(a:I,b:I)>Result[I,S]{
  v:=divide(a,b)?
  ^Ok(v)
}
f/main()>U/io{
  points:=[Point{x:1 y:2},Point{x:3 y:4}]
  total:=0
  %p~points{
    total=total+p.x
  }
  m:=map_set(map_new(),"total",total)
  print(describe(get(points,0)))
  print(map_at(m,"total"))
  #check(6,2){
    Ok(v)>{
      print(v)
    }
    Err(e)>{
      print(e)
    }
  }
  #check(6,0){
    Ok(v)>{
      print(v)
    }
    Err(e)>{
      print(e)
    }
  }
}
```
```text
(1, 2)
4
3
zero
```

## A box

`box(x)` is one value that all who have the box see. A function that gets it changes the same one, and a large list is not copied.

```easy
fn move(box<list<int>> board, i) {
    board.value[i] = 7
}
b = box([0, 0, 0])
c = b
move(c, 1)
b.value += [5]
print(b.value, len(b.value))
x = b.value
x[0] = 9
print(x, b.value)
print(b == c, b == box(b.value))
```

```lyn
m/boxes
f/move(board:Box[L[I]],i:I)>U{box_put(board,i,7)}
f/main()>U/io{
  b:=box([0,0,0])
  c:=b
  move(c,1)
  box_push(b,5)
  print(str_join([json_stringify(b.value),str_int(box_len(b))]," "))
  x:=b.value
  x=list_set(x,0,9)
  print(str_join([json_stringify(x),json_stringify(b.value)]," "))
  print(str_join([json_stringify(b==c),json_stringify(b==box(b.value))]," "))
}
```
```text
[0,7,0,5] 4
[9,7,0,5] [0,7,0,5]
true false
```

Only the box is shared: `x` above is a list as any other. Its type is `box<list<int>>`. It always has a value, and there is nothing to free. [SYNTAX.md](SYNTAX.md#a-box) has the rest, and what it saves.

## What stays as in Lyn

- `7 / 2` is `3`, and `-7 % 2` is `-1`, as in C++.
- A condition is `true` or `false`. 0, `""` and an empty list are not false, so that a mistake is not read as a question: write `n == 0`, `s != ""` or `len(xs) == 0`, as `--check` says.
- Changing a list or a map gives that variable a new value. Other variables keep the old one. A function inside another cannot change the variables outside it.
- There are no classes, inheritance or exceptions. There are no pointers with `&` and `*`: what several parts of a program change together goes in a [box](#a-box).

## Going back and forth

- Compact to easy writes the types that the file has. It writes the effects only of a function whose effects are not the ones it needs.
- A compact name that is a word of the easy form, such as `in` or `case`, is written between backticks: `` `in` ``.
- `[1, 2.5]` is a `list<float>`, so its first value is a decimal. A list with other types too keeps each value as it is written.
- A last expression that is the result of a function is written with `return`.

## Limits

- A module in the easy form that imports itself by way of others is an error, which says to write one of them in the compact form.
- Other commands that read the text of a program, such as `lyn doc`, `lyn shrink` and `lyn names`, look for the compact form. They do not say much of an easy file.
- A function inside another reads the variables outside of it, and cannot change them.

## Before the language settles

The owner wants no more structural changes to the language after a short list. These gaps are proposed for that list:

- [#1202](https://github.com/tobbikz/Lyn/issues/1202): remainder and bit operations, as built-in functions.
- [#780](https://github.com/tobbikz/Lyn/issues/780): change one field of a record.
- [#585](https://github.com/tobbikz/Lyn/issues/585): a type for bytes.
- One built-in that turns any value into the text `print` shows. Today `str_int` takes whole numbers and `str_float` takes decimals.

After the list, code that works keeps working, and fixes and library functions go on ([#954](https://github.com/tobbikz/Lyn/issues/954)).

## How it is checked

- `tests/dogfood/easy_syntax.lyn` runs the programs of this page in both forms, and each example of [SYNTAX.md](SYNTAX.md) after `lyn easy`: they print the same.
- `tests/dogfood/easy_forms.lyn` runs programs with every form, and the mistakes with their line and column.
- `tests/dogfood/easy_library.lyn` writes every kit of `std/` in the easy form and back, and compares the heads of its functions.
- `tests/dogfood/easy_builtins.lyn` compares the types that the translator knows of the built-in functions with those of `--check`.
