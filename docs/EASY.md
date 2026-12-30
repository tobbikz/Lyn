# Easy syntax: design

**This is a design. Lyn does not read the easy syntax yet.** The owner approved it on 2026-12-30 for [#1140](https://github.com/tobbikz/Lyn/issues/1140). The compact form of [SYNTAX.md](SYNTAX.md) is the only one the compiler reads today.

The easy syntax looks like C++ with less to write: braces, `//`, `if`, `while`, `return`, `switch`, `struct` and `enum`, and no semicolons, no required types and no required `main`.

## How it works

```mermaid
flowchart LR
  E["app.lyn, easy form"] --> T[translator]
  T --> C[compact form]
  C --> K["--check, lyn FILE, --aot"]
```

- A translator written in Lyn turns the easy form into the compact form. The checker, the code generator and the optimizer stay as they are. The compiler gets only the hook that calls the translator.
- The file on disk keeps the form its author wrote. Both forms use `.lyn`.
- A file is compact when its first line of code starts with `m/`, `i/`, `f/`, `.f/`, `r/` or `e/`. Any other file is easy. One file has one form.
- `lyn FILE`, `lyn --check FILE` and `lyn --aot FILE` take either form. A module in one form can import a module in the other.
- `lyn easy FILE` prints the easy form and `lyn compact FILE` prints the compact form.
- The two forms mean the same program. The translator adds nothing that the compact form cannot say.
- An error names the line and column of the file its author wrote, and uses the words of that form.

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
print(or_else(m["a"], 0))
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
f/half(n:I)>Result[I,S]{?n-n/2*2!=0{^Err("odd")} ^Ok(n/2)}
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
  print(or_else(map_get(m,"a"),0))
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
| `// note`, `/// doc` | the same |

| Compact type | Easy type |
|---|---|
| `I` `F` `S` `B` `U` | `int` `float` `string` `bool` `void` |
| `L[I]` `M[S,I]` `Fn` `Json` `Ten[F]` | `list<int>` `map<string, int>` `func` `json` `tensor<float>` |
| `Option[I]` `Result[I,S]` | `Option<int>` `Result<int, string>` |
| `V[S,path]` `Inf[S]` `Tn[S]` | `Verified<string, path>` `Inferred<string>` `Tainted<string>` |

## Rules

- **Lines.** A line break ends a statement. `;` is needed only between two statements on one line. A line that ends with an operator or a comma, or is inside `(` or `[`, goes on.
- **Parentheses** around the condition of `if`, `while`, `for` and `switch` are optional. Braces are required.
- **Variables.** The first `x = ...` in a function makes `x`, and later ones change it. A variable made inside a block lives as it does in the compact form.
- **`switch`** runs one case and needs no `break`. It covers every case or has `default`.
- **`none`** is `None`. Where an `Option` is expected, a plain value becomes `Some(value)`. Inside `if u != none { ... }`, `u` is the value it holds.
- **Comments** stay where they are in both directions.

## What the translator fills in

- **Types.** It finds them from the values, the uses and the calls in the program. A function called with two different types is written once for each. When it cannot find a type, as in a `public fn` that nothing calls, it asks for that type and names the parameter.
- **Effects.** It adds `/io`, `/fs`, `/net` and the others as `lyn fix` does. `fn load() uses fs { ... }` allows only those named, and `fn calc() pure { ... }` allows none. `/ffi` is always written by hand.
- **Imports.** `sys.base(...)` imports `sys` when `sys` is a module and no variable has that name.
- **`main`.** Statements outside of functions become `main`. A file has those or its own `main`, never both.

## Short forms

| Easy | Compact |
|---|---|
| `x += 1`, `x++` | `x=x+1` |
| `xs[0]`, `xs[0] = 5` | `get(xs,0)`, `xs=list_set(xs,0,5)` |
| `xs += [4]` | `xs=push(xs,4)`, one `push` for each item |
| `m = {"a": 1}` | `m:=map_set(map_new(),"a",1)` |
| `m["a"]`, `m["a"] = 2` | `map_get(m,"a")`, `m=map_set(m,"a",2)` |
| `a % b` | the remainder of #1202 |
| `p.x = 5` | the field change of #780 |
| `"age {n}"`, `"age " + n` | the pieces joined, each made text |
| `print("total", n)` | one `print`, a space between the pieces |
| `upper(s)` `lower(s)` `split(s, ",")` `trim(s)` | `str_upper` `str_lower` `str_split` `str_trim` |

Every compact name still works. A function of the program with the same name as a short form wins. `\{` is a brace inside a text.

## What stays as in Lyn

- `7 / 2` is `3`, and `-7 % 2` is `-1`, as in C++.
- A condition is `true` or `false`.
- Changing a list or a map gives that variable a new value. Other variables keep the old one. A function inside another cannot change the variables outside it.
- There are no classes, inheritance, exceptions or pointers.

## Going back and forth

- Compact to easy writes the types and effects that the file has, so that easy to compact gives the same program again.
- A compact name that is a word of the easy form, such as `in` or `case`, is written between backticks: `` `in` ``.
- A last expression that is the result of a function is written with `return`.

## Before the language settles

The owner wants no more structural changes to the language after a short list. These gaps are proposed for that list:

- [#1202](https://github.com/tobbikz/Lyn/issues/1202): remainder and bit operations, as built-in functions.
- [#780](https://github.com/tobbikz/Lyn/issues/780): change one field of a record.
- [#585](https://github.com/tobbikz/Lyn/issues/585): a type for bytes.
- [#1119](https://github.com/tobbikz/Lyn/issues/1119): `"0"==0` is no longer true. This is the only one that breaks existing code.
- One built-in that turns any value into the text `print` shows. Today `str_int` takes whole numbers and `str_float` takes decimals.

Text interpolation ([#776](https://github.com/tobbikz/Lyn/issues/776)) is done by the translator. After the list, code that works keeps working, and fixes and library functions go on ([#954](https://github.com/tobbikz/Lyn/issues/954)).

## Order of work

1. The translator for programs with written types, both directions, and errors on the right line.
2. The short forms, `none`, and automatic effects and imports.
3. Types found by the translator.

## How it will be checked

- Each `.lyn` file of the repository goes to the easy form and back, and gives the same program.
- Each example of [SYNTAX.md](SYNTAX.md) prints the same in both forms.
- `tests/dogfood/easy_syntax.lyn` runs the compact programs of this page today.
