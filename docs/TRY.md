# lyn try: write Lyn in fewer calls

`lyn try` answers in one call what used to take a file and a run for each question. It is `tools/cmd/try.lyn`, what it knows is in `std/know.lyn`, and `tests/cmd/try_one.lyn` runs it.

| Command | What it does |
|---|---|
| `lyn try` | One card: syntax, types, common functions and the usual traps |
| `lyn try 'CODE' 'CODE'` | Runs each piece as a program of its own and prints its value |
| `lyn try -` | The same from the standard input. A line `---` parts two pieces |
| `lyn try -s WORDS` | Finds built-ins, recipes and public functions of `std/` and of this folder. `-n N` says how many |
| `lyn try -e E340` | What an error means and how to mend it. `-e` alone lists all |
| `lyn try -f FILE...` | Missing imports and effects, the error that comes after them, lint, and the test when the file is one. The file is not changed |
| `lyn try -w FILE 'CODE'` | Runs the piece with the functions and types of `FILE`, private ones too |
| `lyn try -a` | Runs every example that `-s` shows |

`-c` only checks, `-p` prints the whole program, `-o FILE` saves it, `-t MS` is the time limit of a piece (10000), and `-j` gives one line of JSON for each answer. It ends with 0 when all went well, 1 when something failed and 2 for wrong use.

A piece needs no `m/`, `i/`, `main`, effects or `print`. Lines that begin with `f/`, `r/`, `e/` or `i/` go on top and the rest into `main`. A module that is called and not imported is imported. A piece that fails does not stop the next.

```bash
lyn try 'str_packed("a",0)/8' 'num.int_or("42",0)' 'list_sort(["b","a"])' 'append([1],2)'
```

```text
[1] str_packed("a",0)/8
  97
[2] num.int_or("42",0)
  42
[3] list_sort(["b","a"])
  FAIL 1: lyn: E303: list_sort takes 2 arguments, not 1 at line 1
  hint: list_sort(xs:L[S],how:I)>L[S]  texts only. 0 by bytes, 1 by the number they start with   e.g. list_sort(["10","9"],1)  => [9, 10]
[4] append([1],2)
  FAIL 1: lyn: E300: there is no function `append` at line 1
  hint: use push(xs:L,x)>L  the list with x at its end: xs=push(xs,x)   e.g. push([1],2)  => [1, 2]
```

`lyn try -n 1 -s remainder` printed:

```text
recipe remainder: there is no %. a-a/b*b is the remainder
    17-17/5*5
    => 2
```

`lyn try -j '1+1'` printed `{"n":1,"in":"1+1","code":0,"out":"2","hint":[]}`.

## For an agent

1. `lyn try` once, before the first line.
2. `lyn try -s WORD` for each function that is not known, by what it does or by its name in another language.
3. Every doubt about behavior in one `lyn try -` call.
4. `lyn try -f FILE` after writing the file.

The built-ins listed are the common ones. The others are in [BUILTINS.md](BUILTINS.md).

## Add what it knows

The tables are in `std/know.lyn`, written by hand in Lyn: `builtins()`, `recipes()`, `errors()`, `aliases()` and `card()`. A row of the first two
is a name or signature, words to find it by, what it does, an example, and what the example prints. After a change:

```bash
lyn try -a
```

```text
122 examples, 0 wrong
```

`tests/cmd/try_know.lyn` counts the rows of each table.
