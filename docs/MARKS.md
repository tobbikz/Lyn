# Marks: Tn, Inf and V

What comes from outside is marked. A verifier is the only way it gets to a place that hurts. `--check` reads the marks. A program that runs is not slower.

```mermaid
flowchart LR
  Out["Tn: a file, the network, another program"] --> Mark[the mark follows the value]
  Guess["Inf: a guess, or what a model says"] --> Mark
  Mark --> Ask{a path, SQL, a command, a program, HTML, or an address?}
  Ask -->|no| Ok[the program goes on]
  Ask -->|yes| Ver["a function whose head says V"]
  Ver -->|good| Use[that one use]
  Ver -->|refused| Err[E340, E341, E342, or E343]
```

## The three marks

| Mark | What it is |
|---|---|
| `Tn` | A file, the network, the standard input, another program, a database |
| `Inf` | What a model answers, or a guess: `infer`, `assume` |
| `V[S,path]` | A text a verifier let through, for one use |

`args` and `env_get` are not marked. Who starts the program already has those permissions.

## The rules

1. Nobody writes the mark. It is of the type. The text does not get `Tn|` in front.
2. The mark follows the value through a join, a cut, a list, a map, a record, and a call. What is made of a `Tn` is `Tn`. When `--check` cannot know, the value counts as marked.
3. Only these places ask: a path, SQL, a command, the name of a program, HTML, an address. The error says what was wanted, where the value came from, and where it got to.
4. A function is a verifier when its head says so: `f/file_name(s:Tn[S])>V[S,path]`. `verify_gate`, `verified`, and `epi_unwrap` do not give `V`.
5. One verification is for one use. `V[S,path]` is not good for SQL. Joining or cutting a `V` loses it.
6. Values that go apart need no verifier: the values of `sql_ask` and `pg_ask`, and the arguments of a program started without a shell.
7. A verifier says no with `assert` or `@pre`, or it gives another value that is good. One that looks at nothing is `E342`.
8. This does not promise that a verifier is well written. It promises that nobody goes around it.

```
f/file_name(s:Tn[S])>V[S,path]{
  assert(s!="" and str_contains(s,"/")==false)
  ^str_concat("/srv/files/",s)
}
```

`write_file(p.body,"x")` is `E340` when `p.body` came from outside. `write_file(file_name(p.body),"x")` is good for a path. The same `V[S,path]` given to `sh_eval` is `E341`.

Ready verifiers are in [VERIFY.md](VERIFY.md), with `schema` for JSON and `toolcall` for the calls that a model asks for. What the network gives is in [NETWORK.md](NETWORK.md).

## How the marks behave

Each row below is a program in `tests/dogfood/marks_spec.lyn`, under the same name. `lyn tests/dogfood/marks_spec.lyn` runs `--check` on all of them. In the source, a value has one bit for each of the six uses. All six set is `Tn` or `Inf`, and a `V` has the bit of its use cleared (`src/front/x86_64/marks.S:34` `M_ALL`).

### Create

| Case | What happens | `--check` says |
|---|---|---|
| C1 | `taint(x)` gives `Tn`. The error says "brings from outside" | `E340`: taint brings from outside |
| C2 | A file, the network, another program and a database give `Tn` by themselves | `E340`: read_file brings from outside |
| C3 | A text read from memory with `ffi_str` is `Tn` | `E340`: ffi_str brings from outside |
| C4 | `infer(x)` gives `Inf`. The error says "guesses" | `E340`: infer guesses |
| C5 | `assume(x)` gives `Inf` too | `E340`: assume guesses |
| C6 | A head that says `>Tn[S]` or `>Inf[S]` marks what the function gives, also a text written in the program | `E340`: give, that is not verified |
| C7 | A parameter `x:Tn[S]` or `x:Inf[S]` is marked inside the function, whatever the caller gives | `E340`: x, that is not verified |
| C8 | Only a function whose head says `>V[T,use]` makes a `V` | `check ok` |
| C9 | `args` and `env_get` are not marked | `check ok` |
| C10 | `taint` and `infer` mark a whole list, map or record | `E340` |
| C11 | A number can be marked too | `E340` |
| C12 | `verify_gate` and `verified` are gone: `E330` | `E330` |

### Combine

| Case | What happens | `--check` says |
|---|---|---|
| J1 | Joining a clean text and a marked one gives a marked one | `E340` |
| J2 | The text between the parts of `str_join` counts | `E340` |
| J3 | `Tn` and `Inf` together are marked. The error names the origin that `--check` met first, here `t` | `E340`: taint brings from outside |
| J4 | `str_replace` carries the marks of the text and of the new part | `E340` |
| J5 | What `str_replace` looks for carries no mark | `check ok` |
| J6 | A variable that may hold one value or another has the marks of both | `E340` |
| J7 | A new value given on every path drops the old marks | `check ok` |
| J8 | `V[S,path]` or a clean text is still good for a path | `check ok` |
| J9 | `V[S,path]` or `V[S,sql]` is good for neither | `E340` |
| J10 | Two `V[S,path]` together are good for a path | `check ok` |
| J11 | A condition carries no mark to what it chooses | `check ok` |
| J12 | A comparison gives a clean `B` | `check ok` |
| J13 | `len`, `str_len` and `str_find` give clean numbers | `check ok` |
| J14 | Arithmetic keeps the mark of a number | `E340` |

### Convert

| Case | What happens | `--check` says |
|---|---|---|
| V1 | `V[S,path]` at a command is `E341` | `E341` |
| V2 | Joining a `V` to anything makes it `Tn` again | `E340` |
| V3 | Cutting, trimming, changing case, replacing and splitting a `V` make it `Tn` again | `E340` |
| V4 | `json_parse` and `json_stringify` of a `V` give `Tn` | `E340` |
| V5 | `taint` of a `V` gives `Tn` | `E340` |
| V6 | A verifier with `s:Tn[S]` gives only its own use, also for a `V` | `E341` |
| V7 | A verifier with `s:S` or `s:V[S,path]` that gives `V[S,sql]` adds that use: the result is good for both | `check ok` |
| V8 | A verifier with `s:S` that gets a clean text gives a clean text, good for every use | `check ok` |
| V9 | A verifier that gives back only texts written in the program gives a clean text, good for every use | `check ok` |
| V10 | `str_int` and `str_float` give digits without a mark | `check ok` |
| V11 | Those digits right after a `-` in SQL are `E340` | `E340`: comes right after a - |
| V12 | Digits read back as a value are marked again | `E340` |
| V13 | `json_stringify` of a marked number is marked | `E340` |
| V14 | `to_int` and `to_float` keep the mark | `E340` |
| V15 | `json_parse` keeps the mark in all that it reads | `E340` |
| V16 | `>Result[V[S,path],S]` and `>Option[V[S,path]]` make the value inside a `V` | `check ok` |
| V17 | The `Err` of that verifier stays marked | `E340` |
| V18 | A verifier that only gives its value back, or joins it, is `E342` | `E342` |
| V19 | `V[S]` without a use, or with an unknown one, is `E343` | `E343` |

### Lists

| Case | What happens | `--check` says |
|---|---|---|
| L1 | An item keeps its mark | `E340` |
| L2 | The first item is kept apart from the others | `check ok` |
| L3 | All the items after the first share their marks | `E340` |
| L4 | A position that is not written in the program gets the marks of all | `E340` |
| L5 | The position itself carries no mark | `check ok` |
| L6 | `push` keeps the first item apart | `check ok` |
| L7 | After `list_set`, `list_rev`, `list_sort`, `list_slice` or `list_filter` all items share their marks | `E340` |
| L8 | The variable of a loop has the marks of all items | `E340` |
| L9 | `list_map` gives what its function gives | `check ok` |
| L10 | A `V` in a list stays a `V` | `check ok` |
| L11 | Up to four levels one inside of the other keep their parts apart | `check ok` |
| L12 | Deeper than four levels, all is one value with all the marks | `E340` |
| L13 | `>V[L[S],path]` makes every item a `V` | `check ok` |
| L14 | A parameter `L[V[S,path]]` asks for verified items | `E340` |

### Maps

| Case | What happens | `--check` says |
|---|---|---|
| M1 | A value keeps its mark in a map | `E340` |
| M2 | All that a map holds shares its marks | `E340` |
| M3 | Names and values share them: `keys` gives the marks of the values too | `E340` |
| M4 | And a value read gives the marks of the names | `E340` |
| M5 | The name that is looked up carries no mark | `check ok` |
| M6 | The other value of `map_or` counts | `E340` |
| M7 | `map_get` gives an `Option` with the marks of the map | `E340` |
| M8 | A `V` in a map stays a `V` | `check ok` |
| M9 | `V[M[S,S],path]` and `Tn[M[S,S]]` speak of the whole map | `E340` |

### Records, enums, Option and Result

| Case | What happens | `--check` says |
|---|---|---|
| R1 | A field keeps its mark | `E340` |
| R2 | Each field is apart from the others | `check ok` |
| R3 | A pattern keeps the fields apart too | `check ok` |
| R4 | A record in a list keeps its fields apart | `check ok` |
| R5 | A record in a map loses that: all its fields share | `E340` |
| R6 | A `V` in a field stays a `V` | `check ok` |
| R7 | `>V[P,path]` makes every field a `V` | `check ok` |
| R8 | `json_stringify` of a record has the marks of all fields | `E340` |
| R9 | All the cases of an enum share their marks | `E340` |
| R10 | `Ok` and `Err` are kept apart | `check ok` |
| R11 | `Some` keeps the mark of what it holds | `E340` |

### Calls

| Case | What happens | `--check` says |
|---|---|---|
| F1 | A parameter `x:S` takes the marks of what is given, and the result carries them | `E340` |
| F2 | Each set of marks that a function gets is followed apart | `check ok` |
| F3 | A `V` that goes through a function stays a `V` | `check ok` |
| F4 | A generic function carries marks as any other | `E340` |
| F5 | Recursion carries them | `E340` |
| F6 | A method carries them | `E340` |
| F7 | A closure carries the marks of what it takes from around it | `E340` |
| F8 | And of what it writes there | `E340` |
| F9 | A function given as a value is followed | `check ok` |
| F10 | What an unknown function gives counts as marked | `E340`: a function that nobody knows |
| F11 | A parameter `x:V[S,path]` asks as a path does | `E340`: take takes a path |
| F12 | A function that nobody calls takes a parameter `x:S` as clean | `check ok` |
| F13 | And a parameter `x:Tn[S]` as marked | `E340`: x, that is not verified |
| F14 | `x:Tn[S]` takes an `Inf`, and `x:Inf[S]` takes a `Tn` | `E340` |

A function is followed apart for up to 300 sets of marks. After that the parts of its lists and records count as one, and after 600 all that ever got to it counts together (`src/front/x86_64/marks.S:113` `MOST`).

### Where it is in the source

| What | File, line and name |
|---|---|
| The design, in the words of the code | `src/front/x86_64/marks.S:1` `#833` |
| The table of built-ins: what each one gives and what it asks for | `src/front/x86_64/marks.S:6390` `mk_names` |
| A built-in that is not in that table gives `Tn` | `src/front/x86_64/marks.S:2632` `'s'` |
| `Tn` and `Inf` are born | `src/front/x86_64/marks.S:5016` `.Lml_s` and `src/front/x86_64/marks.S:5014` `.Lml_b` |
| `Tn` or `Inf` in a head | `src/front/x86_64/marks.S:3831` `mk_tn` |
| A `V` is made: the bit of its use is cleared | `src/front/x86_64/marks.S:3025` `mk_head` and `src/front/x86_64/marks.S:3095` `mk_good` |
| A parameter that asks for a `V` | `src/front/x86_64/marks.S:3108` `mk_demand` |
| Two sets of marks together | `src/front/x86_64/marks.S:442` `mk_or` and `src/front/x86_64/marks.S:648` `mk_j` |
| Something made of other values | `src/front/x86_64/marks.S:4588` `mk_made` |
| Digits, and digits read back | `src/front/x86_64/marks.S:5035` `.Lml_z` and `src/front/x86_64/marks.S:4642` `mk_back` |
| Lists | `src/front/x86_64/marks.S:5355` `.Lml_g` and `src/front/x86_64/marks.S:5387` `.Lml_p` |
| Maps | `src/front/x86_64/marks.S:5557` `.Lml_q` and `src/front/x86_64/marks.S:5577` `.Lml_o` |
| Fields of a record | `src/front/x86_64/marks.S:4177` `mk_fld` |
| Calls and closures | `src/front/x86_64/marks.S:3639` `mk_call` and `src/front/x86_64/marks.S:4052` `mk_app` |
| A place that asks | `src/front/x86_64/marks.S:5714` `mk_hurt` |
| Programs started from a list | `src/front/x86_64/marks.S:1329` `mk_starts` and `src/front/x86_64/marks.S:6343` `mk_progs` |
| The six uses | `src/front/x86_64/marks.S:6364` `mk_uses` |
| The texts of `E340` to `E343` | `src/front/x86_64/marks.S:6373` `mk_bad` |
| `verify_gate`, `verified` and the other names that are gone | `src/host/x86_64/text.S:1393` `nm_n5` and `src/host/x86_64/spine.S:1301` `h_nomark` |
| `hf.admit` | `src/lang/hf.lyn:6` `admit` |
| The answer of a model is `Inf` | `std/ai.lyn:26` `infer` |

`verify_gate` once took the letters `Tn|` off a text. Today it ends with `E330` and says to write a verifier. What each old name does when a program runs is in [BUILTINS.md](BUILTINS.md), and `tests/dogfood/marks_today.lyn` runs them.

### Gaps

Where the code does less, or something else, than the names `V[T]`, `Inf[T]` and `Tn[T]` suggest. These rows are tested too, so the table changes when the code does.

| Case | What happens | `--check` says |
|---|---|---|
| G1 | `Tn` and `Inf` are one thing for `--check`: the same six bits. Only the words of the error differ | `E340` |
| G2 | A mark on the field of a record does nothing. `Q{a:t}` with `a:V[S,path]` is accepted; the value stays marked | `check ok` |
| G3 | `>L[V[S,path]]` does not make a verifier. Write `>V[L[S],path]` | `E340` |
| G4 | A mark inside `M[..]` does nothing. Write it around the map: `V[M[S,S],path]` | `check ok` |
| G5 | Any call but a join counts as looking: `^str_trim(s)` and `^id(s)` pass as verifiers | `check ok` |
| G6 | A built-in that the table does not name gives `Tn`, also `oracle_add`, `py_math_isqrt` and `py_json_dumps_int`, which work out a number here | `E340` |
| G7 | What `html_write` gives back has no mark, also when its path was a `V[S,path]` | `check ok` |

A `V` without a use, as in `V[T]`, is `E343` (case V19). When a program runs there is no mark left to ask about.

## What `--check` also sees

- A shell in a list (`sh`, `bash`, and the others in `marks.S`): what comes after `-c` is a command, and takes `V[S,shell]`. So is the input of a shell or an interpreter that reads its commands from there. `python3 -c`, `node --eval`, `awk`, `sed`, `ssh host COMMAND` and `find -exec` are followed too, and what `sqlite3` and `psql -c` read asks for `V[S,sql]`.
- `http_get`, `web.fetch`, and `web.save` take `V[S,url]`.
- `sys.below(dir,way)` is the verifier for a file name under `dir`. It does not look at links.
- Digits of a number are not a path. In SQL, right after a `-`, they can start a comment, and that is refused.

## Known ways around the marks

`--check` accepts each of these.

| Case | What happens | `--check` says |
|---|---|---|
| A1 | A file written with marked text and then run by `sh` | `check ok` |
| A2 | A marked name of a script given to `sh` or `python3` | `check ok` |
| A3 | A command taken by a program that the table does not name, as `tar --to-command`, `git -c` or `vim -c` | `check ok` |
| A4 | A program whose name is not written: what follows `-c` or `-e`, and its input, count as a command, and what follows `--eval` does not | `check ok` |
| A5 | An option of `ssh -o` that is all marked text | `check ok` |
| A6 | A text copied letter by letter through conditions | `check ok` |
| A7 | `file_exists` and `sys.look` take a marked path | `check ok` |
