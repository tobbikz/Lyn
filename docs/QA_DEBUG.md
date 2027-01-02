# Build, test, search, debug

```bash
lyn build                        # for this system, by itself (--windows, --linux: for the other one): std/x86.lyn assembles and links; src/lyn.txt says what goes in. It prints `built OUT` and then the size of that binary in bytes
lyn build -g                     # the same with the names of its functions (.symtab), so gdb and perf see them; some 50 of each 100 larger
lyn install                      # to ~/.local, whole: lib/lyn and bin/lyn. Another place: lyn install /opt/lyn
lyn qa                           # every test under $LYN_ROOT/tests, in parallel. Then it prints the peak memory of the suite, and each public function that no test of those paths calls. A failed test also prints its own peak. tests/dogfood/docs_examples.lyn runs the ```lyn programs of README.md and docs/
lyn examples [--speed] [ROOT]    # each ```lyn program of README.md and docs/ against the output after it; a miss names the file and the line; a speed number with no command is listed and does not fail qa. --speed checks those numbers with lyn bench (docs/EXAMPLES.md)
lyn diff OLD NEW [N]             # each function whose text changed, on N generated inputs: smallest difference of result, error, effect or time (docs/DIFF.md)
lyn audit [--json] FILE          # FFI uses, verification points, run-time contracts, effects of main, and dependency permissions (docs/AUDIT.md)
lyn debate FILE...               # each debate.decimal and its margin written in the code (std/debate.lyn, docs/DEBATE.md)
lyn vaccine PROGRAM OUT [ARG...] # a failure becomes a test that passes once it is fixed. tests/ only with --yes (docs/VACCINE.md)
lyn qa --sabotage SEED [PATH...] # the same tests with one failure each: file, disk, network, clock, memory. The same seed repeats them (docs/SABOTAGE.md)
lyn reach FILE [FN.NAME|LINE]    # each value, call and place that a value from outside reaches, and where it was verified (docs/REACH.md)
lyn pocket [FILE]                # file and peak memory, two devices, later or no (docs/POCKET.md)
lyn words FILE FN "SENTENCE"     # a test from a rule in words: a case that passes and one that fails first; a question when unclear (docs/WORDS.md)
lyn contract OLD NEW PROGRAM...  # a used column removed or changed fails, with its programs; --data CONTRACT DATA: rows that break it (docs/CONTRACT.md)
lyn shrink FILE [TEST...]        # effects that the tests did not use, by function; the heads that --check takes with --yes (docs/SHRINK.md)
lyn forget PROGRAM SOURCE VALUE  # copies and totals computed from SOURCE, and what it cannot see; erases and computes again with --yes (docs/FORGET.md)
lyn capsule [--date D] PATH..    # every /// @capsule note, with date and reason (docs/CAPSULE.md)
lyn bait [--dry] VALUE PROGRAM   # where a false value left a watched run (docs/BAIT.md)
lyn conf PROGRAM                 # the configuration files of the records of PROGRAM (docs/CONF.md)
lyn review OLD NEW               # what a change means, with a link on each line (docs/REVIEW.md)
lyn save FILE VERSION TEXT       # save only if VERSION is still the one on the file; --file, --stdin, --version (docs/SAVE.md)
lyn retire [--days N] [--runs DIR] PATH..  # functions that nothing calls, and those not seen in recorded runs; never erases (docs/RETIRE.md)
lyn names [--yes] FILE [TEST..]  # repeated pieces, and one function for them when it can write it (docs/NAMES.md)
lyn witness FILE [FN]            # the author, the hash, and the tests that approved a function; --key FILE checks a signature (docs/WITNESS.md)
lyn shadow OLD NEW [ARG..]       # the new version beside the old one; only the old one acts (docs/SHADOW.md)
lyn keys approve|use|show ...    # two approvals for a dangerous operation, one of a person (docs/TWO_KEYS.md)
lyn vote FILE...                 # each vote.* (std/vote.lyn): sources and margin written, the same source twice (docs/VOTE.md)
lyn --fmt FILE                   # the formatted text of one file
lyn --fmt FOLDER                 # writes each .lyn file in that folder. Hidden names and target are skipped
lyn --fmt --check FILE|FOLDER    # which .lyn files lyn --fmt would change; writes nothing. 2 when a path could not be checked
lyn doctor [FILE|A B]            # what Lyn sees of this computer; hashes of variables, never the values (docs/DOCTOR.md)
lyn handoff [--skip-tests]       # what changed, which tests pass, assumptions, next; facts from commands (docs/HANDOFF.md)
lyn rehearse FILE                # effects of a watched copy, in order, without doing them (docs/REHEARSE.md)
lyn learn [N] [--es] [--hint]    # repair a broken program; progress only when it passes (docs/LEARN.md)
lyn memory list STORE            # what an agent remembers: mark, source, expiry (docs/REMEMBER.md)
lyn undo back JOURNAL            # put back what a failed action did, and say what stayed (docs/UNDO.md)
lyn guest FILE                   # code of others: only the effects granted, with limits (docs/GUEST.md)
lyn whatif FILE NAME=VALUE       # run with one value changed; copies are confined (docs/WHATIF.md)
lyn assume PATH..                # each assume(..): reason, place, and where its value goes (docs/ASSUME.md)
lyn replica save PROGRAM OUT     # one file with the program, its data, Lyn and the result (docs/REPLICA.md)
lyn cost FILE                    # known, guessed and unknown, before the run (docs/COST.md)
lyn map FILE                     # a skyline from a real lyn prof run; options only before FILE (docs/MAP.md)
lyn face CODE                    # the user text and the repair text, one code (docs/FACE.md)
lyn face --run [--log FILE] FILE # both faces of a real error; --log keeps repair out of the user text
lyn plan PLAN DOCUMENT           # fill slots of a trusted plan; the document does not choose a step (docs/PLAN.md)
lyn plan --check FILE            # lyn --check, then refuse an impure reader and plan.fill in main
lyn update SOURCE SHA256 [PREFIX] # update an installed Lyn from a seed release; sha256 of the raw bytes
lyn uninstall [PREFIX]           # remove a Lyn install; other files in the prefix stay
lyn prop [--seed N] FILE         # a property from that seed; a failure shrinks and prints the command that repeats it
lyn prove FILE                   # proved, failed, or checked at run time for a range, an index, @pre or @post
lyn fuzz [-s SEED] [N]           # our programs damaged by chance: an error is fine, a signal and a --check that does not end are not
lyn qa -k 553 -t 5 -j 2 tests    # filter by path text, seconds per run, jobs
lyn qa --changed std/font.lyn    # tests a change of that file can break: lyn affected, then those tests
lyn qa --mostly 5/4 PATH         # each test 5 times; say how many were right; at least 4
lyn qa --failed --slowest --repeat 2 --json   # last failures, the ten slowest, each test N times, JSON. N>1: a test that changes is unstable, never passed
`lyn qa` keeps a pass under `target/qa-seen` and reuses it when the test, the other `.lyn` files beside it, the binary, `std`, `src`, `tools`, `docs`, `examples`, `README.md`, `CONTRIBUTING.md`, `AGENTS.md`, `LICENSE`, `PATH` and each `LYN_NAME=VALUE` of the environment are the same. `--json`, `--repeat` and `--mostly` run again. A test that prints `qa-note:` runs again, so the note is still said. On `main` at `14c19f1`, before the kept pass, `lyn qa` took 69922 ms and 86795 ms, and 81525 ms after one extra line in `tests/language/twos.lyn`. `lyn --check` of a one-line example, seven alternating runs, median 12548 us on `main` and 12008 us here. After the kept pass, `lyn qa` took 93318 ms, then 83 ms with 423 reused, and 463 ms with 328 reused after one extra line in `tests/language/twos.lyn`. That folder has 95 tests, and the other 328 stayed reused. A change of `README.md` runs `tests/dogfood/docs_examples.lyn` again.
lyn report [--save FILE] PROGRAM # version, system, error and a small program with the same error. Nothing is sent (docs/REPORT.md)
lyn api [--save] FILE            # save the public heads as FILE.api; lyn --check compares them when that file is there (docs/API.md)
lyn mutate std/font.lyn          # change one operator or condition; name each change no test caught
lyn affected std/font.lyn        # the tests a change of that file can break
lyn grep [-ivwnclqhrEFo] [-m N] [-A N] [-B N] [-C N] PATTERN [PATH...]   # -A -B -C and -- between groups as GNU grep
lyn code app.lyn NAME            # the bytes of the machine code of one function, with its Lyn lines; NAME or module.name
lyn try CODE...                  # try many pieces at once; -s WORDS finds, -e E### explains, -f FILE checks a file whole (docs/TRY.md)
lyn explain CODE                 # cause, a bad example and a good one of that error. lyn explain --list names every code
lyn --check --json FILE          # the mistakes of --check as JSON: code, file, line, column, message and a suggested fix. The same as lyn --json --check FILE
lyn doc str                      # docs from /// of a module; lyn doc --find TEXT searches a signature; lyn doc NAME also names public functions with no /// line
lyn debug app.lyn                # stop at the first statement
lyn debug app.lyn 42 util_fn     # stop at line 42 and on entry to util_fn; after -- the arguments of the program
```

It takes half a second and needs a Lyn that runs, of any version since 2026-12-22; the README says how to get the first one. The same sources give the same bytes.

## How a program runs

| Command | What happens |
|---|---|
| `lyn FILE [ARG...]`, `lyn --eval FILE` | each function becomes x86-64 machine code inside the process at its first call (`src/host/x86_64/jit.S`). No file on disk |
| `lyn --aot FILE -o OUT`, `lyn --alone FILE OUT` | one file with this binary and the program, its machine code included. It takes its own arguments and does not need `lyn`: what `http_get`, `html_eval`, `css_eval` and `std/gui.lyn` start is inside too, when it is used (`html_eval` 0.2 MB, `http_get` 10). `E331` is a program that was asked to be Lyn, and is not |

There is no interpreter. What cannot become machine code is an error, and there is one: `E518`, a function with more than 2000 variables or without room for its code. It names the function. `lyn debug`, `lyn prof` and `lyn cover` run the same machine code; while they do, the
functions of only numbers use the usual form, so that every value can be seen.

A function of a module goes before one of the language with the same name, any of them, `print` too, but only in that module: the others go on with the one of the language,
and call it as `module.name`. Inside of `f/str_len`, `str_len` is itself; the one of the language is reached by a function of another module.

A module is its file. `i/sys` in a file of the program is the `sys.lyn` beside it; when there is none, the one of `std`, and then the one of `src/lang`. A module of ours always gets
ours, also when the program has one with the same name: then its functions are `std/sys.why` in messages and in `prof`, and `sys.why` is the one of the program. Two modules of
the program with one name, `app/a.lyn` and `./a.lyn`, are `E326`.

A function sees its parameters, its own variables and those of its module, not the ones of who called it: a name that is not there is `E311`.

## What `lyn --check` finds

After the types, `--check` runs `tools/aftercheck.lyn`. The compiler keeps a saved `aftercheck` beside itself, and builds it again when `aftercheck.lyn`, `std/sys.lyn`, `std/proc.lyn` or the compiler is newer. A file that imports a module and uses no name from it fails, and the message names the import. A loop whose body can never run fails, and the message names the loop. A line that gives a value and nobody looks at it is a warning, and `--check` still ends well. A failing `assert` prints the value, and a comparison also prints the expression and both values. `--aot` prints the same.

```text
lyn: /tmp/lync/old/s1095/unused.lyn: this file imports `csv` and uses no name from it
lyn: /tmp/lync/old/s1095/loop.lyn:3: this loop never runs: @ 1 == 0
lyn: warning: nobody looks at what this gives (in /tmp/lync/old/s1095/drop2.lyn:3)
lyn: assert failed: 1==2: 1 and 2 (in fn a.main) at /tmp/lync/old/s1095/as.lyn:2
lyn: the quote is not closed
```

It says all the mistakes in one run, up to 20, each one once, and ends with 1; the last line is how many when there are several. The first one is what `lyn FILE` ends with. After a
mistake what that statement gives is of nobody knows what type, so nothing is said that only comes from it. A function, a type or a variable that nobody has is said once in each function that uses it, at
the first place. When something cannot be read (`line 7, column 3: ..`) it goes on at the next line that begins with `f/`, `.f/`, `r/`, `e/` or `i/`, and types are not looked at; after a letter that
Lyn does not have, or a text that is not closed, nothing more of that file is read. Where a text from outside gets to (`E340`) is looked at when there is no other mistake.

`E300` a function that does not exist · `E303` a wrong number of arguments, built-ins too · `E304` `break` or `continue` outside of a loop ·
`E311` an effect (`/io`, `/fs`, `/net`) that a called function has and this one does not declare, or a name that nothing gives a value to.
When it is an effect, the next line says how to write it everywhere at once. `lyn fix FILE` asks `--check` again and again, and each time writes the
effect it asks for in the head of that function, until `--check` passes: so every caller that needs it gets it, up to `main`, and only those (a call
that is only written in a comment or a text is none). `-n` says what it would write and writes nothing:

```text
$ lyn --check app.lyn
lyn: E311: load needs / fs (in fn app.conf) at app.lyn:3
  lyn fix FILE writes it in every function that needs it, up to main (lyn fix -n FILE: only says which)
$ lyn fix -n app.lyn
app.lyn:3  app.conf  / fs
app.lyn:4  app.main  / fs
2 effects; -n: nothing was written
$ lyn fix app.lyn
app.lyn:3  app.conf  / fs
app.lyn:4  app.main  / fs
2 effects written in 1 file
```

It works on a copy of FILE and the `.lyn` files beside it, and writes back only when `--check` passes at the end. When `--check` stops at a mistake
that is not an effect, or the function is not in FILE nor beside it (std), nothing is written, it says why, and it exits 1.
`E305` a field, or a method, that a record does not have, or of what is no record (a number, a list, a `Result` that nobody opened) · `E306` a record made without one of its fields · `E307` a field given twice ·
`E308` a type or a record that nobody declares, or of a module that this one does not import. `Option` has one type, `Option[I]`, and `Result` two, `Result[I,S]`: what `Ok` carries and what `Err` does ·
`E309` a field that gets a value of another type than the one it declares ·
`E310` a list or a map whose things are of another type than the function says that it takes, or gives (`L[S]` where there is `L[I]`), and another
record than the one that it takes, although it has the same fields.
`E313` a function that says that it gives something, and has a way through it that ends without it: what counts is a `^`, or what is last, also in each case of a
`?` or a `#` that is last. A loop gives nothing, unless it is `@true` without a `break`; a `#` needs a case for everything (`_`, or each one of an enum).
`E314` a function that is not `.f/`, used from another module · `E315` two functions, types, parameters or fields with the same name.
`E319` a function of the language that gets something that it does not take: `str_len(5)`, `abs(2.5)`. When it is not known before (json), the program ends with the
same `E319` where it runs. A loop over what is no list, and a call of what is no function, are `E319` too.
`E320` `+`, `-`, `*` or `/` of what is no number · `E321` a condition (`?`, `@`, `&&`, `||`) that is not a `B`, `<` or `>` of other things than two numbers or two texts,
and `==` of two types: a list and a map, `L[I]` and `L[S]`, two records with other names, a `B` and a text, a number and a text (`"0"==0`, #1119), or of functions. An `I` and an `F` are compared. Where nobody knows the types before, as in json, a number and a text are equal when they are written the same: give it a type with `json_read` first.
`==` and `!=` look inside: two lists are equal when they have equal things in the same order, two maps when they have the same names with equal values, in any order, two records of one
type when each field is equal, and two values of an enum when they are the same one and carry equal things. Inside, an `I` and an `F` are compared as numbers, and anything else only
with its own type: `[1]==["1"]` from json is false. An object of json is as a map. `None`, that is what `null` and a text that is no json
give, is only equal to `None`: `null==""` and `null==0` are false. It is no number and no B: in a sum (`E320`), an order or a condition (`E321`), as an argument (`E319`), or given by a function that says a number (`E312`) it ends the program there. When a function is found in there, it is `E321`.
What is no number (`inf-inf`, `0.0/0.0`) is as IEEE 754 says: `==` `<` `<=` `>` `>=` with it are false, also with itself and inside of a list, and `!=` is true: `x!=x` asks for it. `str_float` says `nan`, `inf` and `-inf`; json has none of them, and `json_stringify` gives `null`.
In json, where nobody knows before, `E320` and the `E321` of `<` and `>` end the program where they run.
A closure has no types that are written: what it does is looked at for each call of its name, so `h:=|x|x+1` takes `h(1)` and `h(1.5)`, and `h("a")` is `E319`; `h(1,2)` is `E303`.
Only where `--check` sees which one it is, a variable of the same function: of one that is a parameter, or in a field, it says nothing.
`E322` an effect that there is not: `io`, `fs`, `net`, `ffi`, `xc` and `tui` are asked for by what is called; `bio`, `medic`, `climate`, `robotics`, `finance` and `law` are only said.
Lyn uses no library of C. `ffi_call` is the door to its own assembly and to the system, with the names that C gives to those functions (`open`, `memcpy`).
Behind it a program can do anything, so the function that calls them (`ffi_call`, `ffi_callf`, `ffi_int`) says it: `f/pid()>I/io,ffi{..}`. Who calls that one
does not say `/ffi`: to look for it in a program is to find each place that has to be read. What is in a closure, and a function that is taken as a value (`g:=save`), count
for the function where they are written.
What gets a connection says `/net`: `net.dial`, `net.listen`, `net.accept`, `dns.find`, `web.fetch`, `web.save`, `tls.open` and `http_get`, and who calls them. To read and write on one
that is there already does not. Processes, the clock, random numbers and the environment have no effect of their own: a process is `/io`, as it can write what it wants, and
`now_ms`, `random_int` and `env_get` ask for nothing.
`E323` a number that is written and does not fit in an `I`: the last ones are `9223372036854775807` and `-9223372036854775808`.
A text that Lyn cannot read is `lyn: line 3, column 5: ...`, with what is there, what had to be there and, when it is known, how Lyn writes it. Only the first one is
said. The column counts letters; it is not said for the end of the file.

Reserved words, that cannot be the name of anything: `fn` `module` `import` `record` `enum` `let` `if` `else` `while` `match` `for` `return` `Unit` `Int` `Str` `Bool`
`Float` `List`. `and` `or` `not` `break` `continue` mean something only where they stand: anywhere else they are names.
`next` is no word of Lyn: it is a name, as any other. The next round of a loop is `continue`, and `next` that nobody gave a value to says so.

`E311: unbound x` also when nothing before that line gives `x` a value, as in `ok:=ok()`. When only a block before it does (`?a{x:=1} print(x)`) `--check` says a
warning, and ends well: whether it has one is known when it runs. When that block is a condition that is written and never true (`?1==0{x:=1} print(x)`), it is `E311`, with the file and the line. `lyn --check` of that program printed `lyn: E311: unbound nv (in fn t.main) at` the file. Not in closures, that may run later.
`E324` there is too much inside of something else: 20,000 `(` or `[` one inside of the other, or operations in one expression, or some 1,250 `{`; and `==`, `canon_eq`, `json_parse` and `json_stringify` of what goes deeper than 20,000. `json_ok` says `false` of it.
`E325` a variable that gets another type than the one that it was made with: `x:=1` and then `x="s"`, and `y:=0` and then `y=2.5` (write `y:=0.0`). `x:="s"` makes it again: in a block too
it is the same variable, and only a closure has its own. A list that is written has things of one type: `x:=[1,"a"]` is `E325` too, `[1,2.5]` is not. One with several types goes to what is
declared as `L`: a parameter, a field or what a function gives, `f/pair()>L{^[1,"a"]}`, or to a function of the language that takes anything, as `json_stringify`. `[]`, `map_new()`,
an option and what nobody knows (json) can get what comes. `lyn --safe-check` says the same, and more: there each variable gets its value once in its block (`E570`), whatever its type is, because it follows who has
each value (`E571`, `E572`).
A whole number that is written where an `F` is declared is that `F`: `1`, `-3`, `2*3-1`, as an argument, in a field, in a list and as what a function gives, and
so it is beside an `F` in `+ - * /` and comparisons: `2*x+1`. Anything else of type `I` is refused there (`E309`, `E310`, `E318`; a comparison knows both): `to_float(n)`.
`to_int` and `to_float` take an `I` or an `F`. `to_int` of an `F` goes toward zero; of NaN, or of one beyond the `I` range (as `1.0/0.0` or `2^63`), it stops with `E513: integer overflow: to_int of an F that is NaN or out of the I range`, as `+` does when it overflows: `-2^63` itself is an `I`. A text is not a number for them: `sys.int_or(s, otherwise)` and `sys.float_or(s, otherwise)` give the number in the text, or the one given when the text is not one. They read it as `sys.int` and `sys.float` do: `int_or(" 7", 0)` is 0, and so is one that does not fit in an `I`.
`1/2*x` is refused too, because `1/2` is 0: `1.0/2`. `E317` is a written number that no `F` is, over 2^53. What nobody knows before it runs is not said:
an `I` that gets to an `F` then (json, a function in a variable, a list with both) is made that `F` when it gets there.
`E327` a match that has no case for something that can come: `Err`, `None`, one of the enum, or one inside of another as in `Some(Err(e))`. `_>{}` is for all that is left ·
`E328` a case that the type does not have: `Dot` in a match of a `P`, `Some` in one of a `Result`, or a name in lower case alone, that takes nothing ·
`E329` `?` and `or_else` open an `Option` or a `Result` and nothing else; and `?` hands up what is wrong, so the function where it is, or the closure, has to say in its head an
`Option`, or a `Result` with the same type of `Err`. In `main` nobody is there to get it: a match says what to do. When nobody knows before it runs, the program ends with the same `E329` ·
`E332` a `Result` that a line gives and nobody looks at. A `Result` or an `Option` does not count, does not compare with what it carries and is no condition: `E320` and `E321` say to open it first ·
`E333` `json_stringify` of a `Result`: who reads it could not tell an `Ok` from an `Err`. An `Option` goes as what it has, or `null` ·
`E334` `or_else(x,other)` gives what `x` carries, or `other`, and both are of one type. `other` is only worked out when there is nothing in `x`; a value that is none of the two (json) is given as it is, and `null` gives `other`. [MATCH.md](MATCH.md) shows all of it.
`E335` `json_read(text,Note)`: the second one is the name of a type, and that type has only what JSON can say. [JSON.md](JSON.md) has them ·
`E336` what a `defer` has does not end by itself, or a `?` that comes after a `defer` is not worked out once. [DEFER.md](DEFER.md) shows it ·
`E330` a name that is kept for something that is not made yet: nobody gets an answer from it. [BUILTINS.md](BUILTINS.md) has all of them.
`E340` a text that comes from outside (a file, the network, another program, a data base, or a guess) gets to the path of a file, a question of SQL, a command (what comes after `sh -c` in a list too), the name of a
program or HTML: the message says where it came from and by which functions it went. `E341` it was verified, but for something else. `E342` a function says that it verifies, and it looks at
nothing. `E343` a use that there is not, or a `V` that says none (`V[S]`): `path`, `sql`, `shell`, `program`, `html` and `url`. Also `lyn FILE` ends with them. [MARKS.md](MARKS.md) has all of it.
Each of these messages has a program that shows it in `tests/dogfood/check_each_rule.lyn`, that fails when one has none.
It compiles the whole file, also a module without `main`. `--aot` looks at all of it before it builds: what `--check` refuses is not built. `--check` never runs the program, and neither do `--safe-check`, that also follows who has each value in `main`,
and `lyn --hot-patch BASE PATCH`, that says if BASE stands with the functions of PATCH in the place of its own, those of the same module and name. A function of the patch keeps the type that it gives, as it is written, also inside (`L[I]` is not `L[S]`):
else it ends with `--hot-patch: `g` gives I in the base, and S in the patch` before anything runs. An effect and a mark are not that check. A patch that adds `/io` printed `hot-patch ok: 2 functions change, 0 are new`. A patch that changes a parameter from `S` to `Tn[S]` printed the same. A patch that changes the type the function gives, from `S` to `Tn[S]`, was refused, because the written type changed.
While it runs, `E515` is `get` or `list_set` outside of a list: one does not give 0 any more, and the other does not leave the list as it was. To put one more at the end is `push`. Of what is no list, `null` and a text too, it is `E319`. `get_or(xs, i, other)` gives the element, or `other` when `i` is not in the list.
When the list and the index are both written, `--check` says `E515` too, and names the index and the length. `lyn --check` of `get([1,2,3],9)` printed `lyn: E515: get: there is no element 9, the list has 3 (in fn t.main)` with the file and the line. `get([1,2,3],1)` printed `proved get` and `check ok`. An index that can be inside still passes. A local index that is known and outside the list is `failed` at check time.
When the divisor is written and is 0, `--check` says `E514: division by zero`. `lyn --check` of `print(1/0)` printed `lyn: E514: division by zero (in fn t.main)` with the file and the line. A divisor that is not known before the run still stops with `E514` when it is zero. `8/2` printed `check ok`.
`E319` and `E303` are of what runs too: each function of the language says what it wanted, in which argument, and what it got. `E517` is a value of the right type that
cannot be: `quota_set(-1)`, a question of `sql_ask` with more marks than values. `E519`, that a program that was started did not start or ended badly.
Where the kind of record is not known before (json, what a closure gets, a list of different things), `E305` ends the run, also when it is no record at all.

## Words

`and`, `or` and `not` work on booleans and stop as soon as they know; `break` and `continue` are for the nearest loop; `%x~xs{...}` goes over a list.
A last call to itself becomes a loop, so a deep case ends with the answer. A call that is not the last step stays a call.
A count made only from constants is done before the run. One that does not fit fails `--check` with `E513` and the line. A count that uses a value from outside stays until the run.
They are words only where they can be one, so a variable named `not` still works.

In a text of a program `\n` `\t` `\r` `\"` and `\\` are one letter, and `\x1b` is the byte with those two digits, in hexadecimal (not 00, a text ends there). There are
no others: any other `\` stays, so `"\033"` is four letters and `"\d"` two.

`str_len`, `str_slice` and `str_find` count bytes. `txt_len`, `txt_slice` and `txt_list` count letters: `str_len("ñandú")` is 7, `txt_len("ñandú")` is 5.

## Tests are `.lyn` files

Expectations are `//` comments; each test runs once:

| Comment | Meaning |
|---|---|
| `// expect: TEXT` | output, one per line; exit 0 |
| `// expect-err: TEXT` | output contains TEXT; exit is not 0 |
| `// expect-out: a\|b` | exit is not 0; line N starts with part N |
| `// env: K=V` | environment for the run |
| `// args: --flag` | run once as `lyn --flag FILE` |
| `// limit: 90` | it may take so many seconds (the others, 10, or `-t`). On a loaded Windows a start of a program takes some 200 ms: a test that starts more than 30 needs it |

Code that uses files, the clock or the network is tested in a world of the test: [FAKE.md](FAKE.md).

A failed test prints `lyn qa` of that file, so that one test can be run again. A test with a line `// seed: N` or `// env: LYN_SEED=N` prints `LYN_SEED=N` in that command. `lyn qa /tmp/show1096_1000/plain.lyn` of a failing test printed:

```text
FAIL /tmp/show1096_1000/plain.lyn [run] exit 0, got:
1
  lyn qa /tmp/show1096_1000/plain.lyn
  peak 10.5 MB
qa: 0 passed, 1 failed (1 runs) in 1 ms, 1 jobs
qa: peak 10.5 MB
```

A test with `// seed: 7` printed `  LYN_SEED=7 lyn qa /tmp/show1096_1000/seeded.lyn`.

After the tests, and after `--repeat` when that run did not ask for `--json`, `lyn qa` names each public function of the paths it ran, and of `std/`, `src/lang` and `tools` when the run is the whole suite, that no test of those paths calls. The line is `qa: no test calls MODULE.NAME`. The function stays. `--json` prints one object and does not add those lines. `tests/dogfood/qa_uncalled.lyn` writes a called function and one that no test calls.

`lyn explain E311` printed:

```text
cause: a name has no value, or the function does not declare an effect that a call needs
bad:
m/a
f/main()>U/io{
  print(y)
}

good:
m/a
f/main()>U/io{
  y:=1 print(y)
}
```

`lyn --check --json` of a file whose line 3 is `  print(y)` printed `[{"code":"E311","file":"/tmp/lync/old/s1097_bad.lyn","line":3,"column":9,"message":"E311: unbound y (in fn a.main) at /tmp/lync/old/s1097_bad.lyn:3","fix":"A missing effect (lyn fix FILE writes them) or a name without a value (make it with x:=..)"}]` and ended with 1.

`dbg(1+2)` in `/tmp/lync/old/s1097_dbg2.lyn` wrote `/tmp/lync/old/s1097_dbg2.lyn:3: 1+2 = 3` to standard error, and the program printed `3`.

`lyn qa` ends with 0 when all passed, 1 when some failed, 2 when it could not begin, and 3 when none failed and some could not be checked. That last one is
only on Windows, where something from outside may take away a file that a test has just made, or not let it start (#961): `COULD NOT BE CHECKED` says which
one, and the last line how many. They are neither passed nor failed. A test that makes a program uses `std/qamade.lyn`, so that all of them say it in the same way.

A test that needs a program that is not here, as `sqlite3`, does not fail for it: it passes, and says in a `qa-note: ` what was not looked at. `lyn examples` does the same with a program
of a page. A part that needs a server is asked for: `LYN_TEST_PG`, `LYN_TEST_DB`.

A line of a test that begins with `qa-note: ` is not looked at: when the test passes, `lyn qa` says it after its last line. `check_each_rule.lyn` says so how many
messages the checker has and how many have no program that shows them. That test fails with more than 0, so a new rule comes with its program.

`tests/language` has the language, `tests/dogfood` what programs of ours found, `tests/cmd` the commands. Benchmarks: `lyn bench`. Each row is the usual time and the time with `LYN_MEMO=0`. `lyn bench 1 --dir tests/bench` printed `fib            2 ms     1 ms`. The museum of past wrong results is `docs/MUSEUM.md`. `tests/dogfood/museum.lyn` reads the programs and the test paths from that page and fails if a named test is gone.
`lyn --fmt` of a file prints the formatted text. `lyn --fmt` of a folder writes each `.lyn` file in that folder. A file that is already formatted keeps its bytes. A file that cannot be formatted ends with an error that names it. Hidden names and `target` are skipped.
`lyn bench --save` keeps every run of each program in `target/bench-base.txt` (`--base FILE` another one, `--dir DIR` other programs). `lyn bench --compare`
says for each one `slower`, `faster` or `noise`, and ends with 1 when one is slower. A change is when all the runs of now are on one side of all the
saved ones and the medians differ by more than 5 of each 100: with 5 and 5 runs that happens by chance 2 times in 252, less than 1 in 100 (the last case
of Mann-Whitney). Anything else is noise, so one slow run of a busy machine is not a change.
A time counts only when the work was done (#1201). A program that does not end with 0 is `WRONG`, and so is one that does not print what it printed when it
was saved: `lyn bench` ends with 1 whatever the times say, and `--save` writes nothing. A base of before has no outputs and is refused. To save with an older
Lyn, run this command with it: `OLD/target/debug/lyn tools/cmd/bench.lyn --save --base FILE`.
`lyn lint FILE` reads words, not lines, one function at a time: a name made with `:=` that nothing reads (`x=1` gives, `p.x` is another x; a name that
begins with `_` is never said), what comes after `^` or `exit(` before the `}` of its block, and a call alone in its line whose result is known and is not
`U` (a function of the file, of a module of `i/`, or `str_len`, `push` and the others that only give). Where it does not know, it says nothing.
`lyn guide` and `lyn guide TOPIC` print one card that is inside the binary (`src/host/x86_64/guide.S`): no network, no checkout, no file is read. Each
`Example:` of a card runs in `tests/cmd/guide.lyn` and has to print its `Prints:`.

## Errors

`lyn: E514: division by zero (in fn util.half) at util.lyn:3`, then one `called from`
line per active call.

Debugger commands: `s` step, `n` next, `c` continue, `b LINE|FN`, `l` locals,
`p EXPR` prints any expression, `p NAME KEY` one key of a map, `t` calls, `q` quit. An empty line repeats the last one. A key that is not in the map says so and names the key. A session of `d.lyn` with `m` holding `{"k":7}` printed `m = {"k":7}`, then `7` for `p m k`, then `no key \`z\` in \`m\`` for `p m z`.

An expression of `p` has what is there where the program is stopped: its variables, the functions of that module and those that it imports (#559). It is made and called as any
function, so what it prints or writes, it does; the variables of the program stay as they were. A mistake in it is said and the program goes on. It is written in the compact
form, also when the program is easy: `get(xs,0)` and not `xs[0]`. `b LINE EXPR` stops there only when the expression gives `true`. A session of `a.lyn`:

```text
(lyn) b 7 n*2==4&&len(xs)==3
  breakpoint at 7
(lyn) c
a.deep at a.lyn:7
  |   ?n==0{^10/n}
(lyn) p get(xs,0)+n*2
  get(xs,0)+n*2 = 5
(lyn) p list_map(xs,|x|x*n)
  list_map(xs,|x|x*n) = [2,4,6]
(lyn) p 1/0
lyn: E514: division by zero
(lyn) p p.x
  p.x = 2
```
`b LINE COND` stops on that line only when `COND` is true, in a loop only on the turns where it is. `COND` is any expression. `NAME OP VALUE` costs the least: any local of that
call, `==` `!=` `<` `<=` `>` `>=` for a number, `==` `!=` for a text (`"ab"`) or a yes/no (`true`, `false`). A condition that is not yes or no
(an unknown name, a number against `true`, `<` on texts) is refused: it says so, and stops there so that the stop is not lost.
`set NAME VALUE` changes a local of the call to a value of the same type, and the run goes on with it in the same machine code. VALUE is a number,
a text (`"ab"`), `true` or `false`, or for a list, a Float, a record, `Some`/`None`, a map or a Ten the JSON that `p` prints: `set xs [4,5]`, `set f 3`
(a Float 3.0), `set p {"y":"b","x":7}` (the names of the record, in any order), `set o null`, `set m {"b":9}`, `set t [5,6,7,8.5]` (as many numbers, so the
shape stays). Each thing is checked against the old value: what a list holds against its first thing, a map against its first value. A value of another
type is refused, and the old value stays: `n stays: the value is of another type`, also `set n 2.5` for a whole number. An empty list or map, and `None`,
do not say the type of what they hold, so a new value for them is refused (`e stays: it is empty or None here, ...`); `[]`, `{}` and `null` are taken.

In the debugger `m` prints time, memory, disk and collector totals, and `w` prints what
each step cost. They include the network: bytes in and out and connections, also those of the process that does TLS.

## Measure

```bash
lyn prof app.lyn [ARGS]   # totals, then functions and lines by CPU time
lyn prof --only NAME app.lyn   # that function, and not the others. A name that is not in the run ends with an error that names it
lyn profcmp a.lyn [b.lyn] # bytes allocated by each function in two runs, and where they differ
lyn cover [-a] app.lyn    # the lines that ran, and the ways of each branch that were taken
lyn stat [-n 5] app.lyn   # in the process, build, and the built file: wall, cpu, peak memory, disk, faults, network, and the size of that built file in bytes
lyn stat app             # a program already made with --aot: the same columns, and the size of that file
lyn answer [-t S] [-i FILE|-] A B [ARG...]   # runs both with the same arguments and input, and says the first different answer
lyn ways [-t S] FILE|FOLDER...               # runs each program in every way that Lyn has, and says where the answer is not the same
```

Each row of `lyn stat` has a `network` row under it: KB in, KB out (three decimals: 12 bytes are `0.012 KB`) and connections. A connection counts
when it came: `connect` gives 0, or one that `net.dial` starts without waiting is then `0` in `getsockopt(SO_ERROR)`. One that is refused does not count.
`lyn prof` and the debugger count the same way. Under the `file` row, `lyn stat` prints the size of that file in bytes. `lyn stat -n 1 tests/bench/ack.lyn` printed:

```
            wall ms   best ms    cpu ms   peak MB   read KB  write KB   faults  switches   (median of 1)
  run          1.38      1.38      1.24      16.8       0.0       0.0      120         1
  run     network 0.000 KB in   0.000 KB out   0 connections
  build        5.63      5.63      4.30      16.8       0.0       0.0     1624        31
  build   network 0.000 KB in   0.000 KB out   0 connections
  file         1.85      1.85      1.60      16.8       0.0       0.0       71         9
  file    network 0.000 KB in   0.000 KB out   0 connections
  size   634336 bytes
```

The size is the size of that built file on disk. A name that is not there ends with `lyn stat: there is no NAME`.

`lyn answer A B one two` prints `inputs: one two, and the same empty standard input for both`, runs `lyn A one two` and `lyn B one two`,
and then `no difference` (exit 0), or each answer that is not the same (exit 1): `output differs at line 2: two | TWO`, `errors differs at line 1: ...`,
`exit differs: 3 | 4`. In the errors, the path of each program is `PROGRAM`, so that the same error in two files is the same answer.
A file that is not there is exit 2. `-i FILE` gives both the same standard input (`-i -` that of `lyn answer`): `inputs: one, and the same standard input
(6 bytes) for both`. Each has 30 s (`-t S`, `-t 0` no limit); one that does not end is stopped, and that is its answer: `B.lyn did not end in 1 s`.
When neither ends: `neither ended in 1 s: there is no answer to compare`, exit 2. The outputs go to files and are compared byte by byte, and only
when they differ read a line at a time: 78 MB a side take 21 MB, as 20 do. A 0 byte in a line is shown `\0`; when the only difference is a 0 against
the text `\0`, the answer is `output differs at byte 2`.

`lyn ways examples` runs each program five times: twice as always, with `LYN_OPT=0`, with `LYN_MEMO=0`, and as the file that `--aot` makes. It compares what each
one writes, its errors and how it ends (#560). With the Lyn of before #560 it printed:

```
examples/conf.lyn: --aot: output differs at line 1: web 8080 | (nothing)
examples/date.lyn: --aot: output differs at line 3: 2026-12-26 15:00:00 | (nothing)
examples/debug_print.lyn: --aot: errors differs at line 1: debug_print.lyn:6: 1 + 2 = 3 | debug_print.lyn:6: ? = 3
examples/schema.lyn: --aot: output differs at line 2: [$: "name" is missing] | (nothing)
```

and now `ways: 53 the same in every way, 0 different, 1 that --check refuses, 0 not the same twice, 0 that start themselves`. Exit 1 when one differs. Three things are not
compared: the list of calls under an error, since a call written in the place of another one is not in it; how many calls there were before the recursion limit; and the folder
of the program, that a file of `--aot` does not know. A program that does not answer the same twice (a clock, chance, a number of a process) is counted apart. So is one that starts
`/proc/self/exe`: in a file of `--aot` that is the program itself, that would start another one, without an end. The programs really run: what they write in files, they write.

`lyn qa` keeps the failures of each run in `$LYN_ROOT/target/qa-failed`, one real path a line, with `\` written `\\` and a new line `\n`
(`LYN_QA_STATE=FILE` for another file). `--failed` runs only those, by any way to them: after `lyn qa tests`, `lyn qa --failed /abs/tests` finds them.
When none were kept it says `qa: no failures were kept from the last run` and passes.
`--json` of `good.lyn` that prints `ok` and `bad.lyn` that prints `no` printed `{"passed":1,"failed":1,"runs":2,"ms":1,"jobs":2,"failures":["/tmp/show1096_1000/bad.lyn"],"again":["lyn qa /tmp/show1096_1000/bad.lyn"],"why":["[run] exit 0, got:\u000ano"]}`.
`again` is the command that runs only that file, and `why` is what each failure gave, both in the order of `failures`. `"` and `\` are written `\"` and `\\`, and a byte below 32 `\u00XX`.
`--repeat N` with N of 1, or with no `--repeat`, runs each test once and stops a test at its first failure. When N is more than 1, `lyn qa` hands over to `tools/cmd/unstable.lyn`: each round is `lyn qa --json` over the same paths, so jobs, `-k` and `--changed` stay qa's own. `--failed` reads the kept failures once, so the set does not change from round to round. `qa: no tests found` is the same as `lyn qa`. A test that changes is unstable and never passed. A failure is not tried again until it passes. For each unstable test, at most 8, it runs each condition several times: order (alone, and after the real preceding tests of that run), load (alone, and beside other work), time (timeouts, or a clear gap of duration) and system (another TMPDIR, folder and TZ). It names a cause only when the failure counts clearly differ, and it prints those counts. When nothing correlates it says `not found`. Probe runs do not write the kept failures; those are saved at the end. `--slowest` prints the ten slowest tests with their time, and does not replace the kept failures. `--json` keeps qa's object and adds `unstable` and `differ`.

`LYN_OPT=0 lyn FILE` runs a program without the optimizer (`opt.S`, `recs.S`, and lists and texts that only one variable has): the code of `jit.S` as
`lyn debug` has it, and only the output of the program. It is to compare both, and to go on when the optimizer is wrong; loops take several times as long. It says
how code is made: a file of `--aot` and the image of a command have theirs already.

`lyn debug` and `lyn prof` use the code of `jit.S`, a line at a time, not that of the optimizer (`opt.S`): `lyn stat` measures what really runs.

Two equal text literals share one copy (`tests/language/same_literal.lyn`). A text the program builds later is a different copy. In the `--aot` file of a program that writes `same-lit-1019-measure-copy` 20 times, main keeps 60 copies of those letters and this tree keeps 21: the 20 lines of the source that `--aot` stores, and one interned copy. `lyn stat` of `large.lyn` (400 of those concatenations) printed run peak 14.9 MB on main and 14.8 MB here, file peak 10.7 MB on both.

`lyn prof` samples CPU time about every millisecond; calls and allocated bytes are exact. The column `allocated` is the bytes each function
allocated: values, texts, what grows where it is, and `ffi_mem`. The table shows 15 functions; `LYN_PROF_ALLOC=1 lyn prof app.lyn` also writes a line
`lyn-prof-alloc<TAB>BYTES<TAB>module.function` for each function that ran, always in the same order.

`lyn prof examples/print.lyn` on the binary built from this tree printed the program's lines and then:

```text
hello from lyn
hello Lyn
sum: 5
interpolation: one and 2
literal braces: {x}
true 42 [1,2,3]
  time    0.54 ms wall   0.00 ms cpu in program   0.54 ms cpu in system   (100% cpu)
  memory  14.7 MB now   14.6 MB peak
  values  0.00 MB allocated   0.00 MB live at last collection   0 collections, 0.00 ms
  disk    0.0 KB read   0.0 KB written
  files   0.1 KB read in 2 calls   0.1 KB written in 6 calls   (pipes and terminal included)
  network 0.000 KB in   0.000 KB out   0 connections
  system  16 page faults (0 from disk)   0 waits   0 preemptions

    self   total      calls   allocated  function
    0.0%    0.0%          1      0.8 KB  print.main
```

The times are of that one run. The output has allocations. It has no column for fuel used, and none for a contract that failed.

`lyn fix FILE` writes a missing effect. It does not rewrite a changed signature. `lyn fix` of a file whose `main` calls `add(1)` when `add` takes two arguments printed `--check stops at a mistake that is not an effect` and left the file as it was.

`lyn profcmp` compares those lines of two runs: two programs, two reports saved with `LYN_PROF_ALLOC=1 lyn prof app.lyn > before.txt 2>&1`, or one of each.
With one program it runs it twice. CPU time is sampled, so it is not compared. Exit 0 when they are the same, 1 when they differ, 2 when a run fails:

```text
$ lyn profcmp app1.lyn app2.lyn
         first        second    difference  function
         59840        121792        +61952  app.rows
             0             0             0  app.main
differ in 1 of 2 functions
```

`lyn cover FILE [ARGS]` runs the program (what it prints comes first), then says for FILE and the `.lyn` files beside it (`-a`: every file, std too)
the lines that ran and the ways of each branch that were taken. A line counts when a statement begins on it (`}` and the head of a function do not).
The ways: `?` and `@` true and false, `%` its body and its end (the things ran out: a `break` is not that end), `#` each arm. They are marked where the
program goes, so the two ways of `?x<0{^0-1}:{^1}` on one line are apart; two branches on one line are `3(1)` and `3(2)`. Exit 1 when the program did
not end well (the coverage is said all the same):

```text
$ lyn cover cov.lyn
1
1
cov.lyn  lines 2 of 2 (100%)  branches 3 of 4 (75%)
  ways not taken: 3 true
```
`disk` is what reached the device; `files` also counts cached reads, pipes and the terminal.

## Memory

Programs collect garbage (`src/host/x86_64/gc.S`), after 256 KB to 4 MB of it, or as much as what lives. [MEMORY.md](MEMORY.md) has a loop that allocated 244.44 MB and stayed at a peak of 20.7 MB. `LYN_GC_STRESS=1 lyn qa`
collects on every allocation at the start of each program, less often after that, and poisons freed cells: run it after touching `jit.S`, `opt.S` or kits.
[MEMORY.md](MEMORY.md) says how often, and what `=all` and `=N` do. What the collector never has to look at goes in the section `.bss.zz`.
`LYN_MEM_LIMIT=BYTES` ends with `E508: out of memory` when the heap would grow past them: a computer with less memory, for `lyn sabotage`.
`LYN_MEMO=0` turns off the memory of answers of the functions that call themselves: to measure without it.

The names of a map are looked for by a hash that goes with two numbers that each process takes from the system when it starts: names that come from outside
cannot be chosen to make it slow (`tests/dogfood/map_names.lyn`). The order is the one in which they came. A big object of `json_parse` has the same index,
that is made when somebody asks for its names a few times. Of two with the same name the last one counts, for `map_or` and for `j.name`.

## Scripts in Lyn, not Python

No `.py` is used to work on Lyn, inside the repo or outside the repo (rule 2 of [CONTRIBUTING.md](../CONTRIBUTING.md)). A probe, a generator or a
measure in `/tmp` is a `.lyn` file. `lyn rigor` refuses a body that names such a script:

```text
FAIL line 2: /tmp/lync/tp/know.py is a script of another language. Probes, generators and scripts are written in .lyn, also outside the repo (rule 2 of CONTRIBUTING.md)
```

Only a line that begins with `Rival:`, for the same program in another language that Lyn is measured against, may name one.
`tests/dogfood/no_python.lyn` printed `no python: 0 wrong`.

`src/host/x86_64/text.S` adds what scripts need: `str_find`, `str_count`, `str_replace`,
`str_split`, `str_join`, `str_trim`, `str_lower`, `str_upper`, `args`, `exit`,
`file_exists`, `list_dir`, and `proc_run(argv, stdin)`, which starts a program without a
shell and returns the text `CODE|STDOUT`.

```bash
lyn script.lyn one two                              # args() is ["one","two"]
lyn tools/patch.lyn FILE OLD_FILE NEW_FILE [COUNT]  # exact, counted replacement
```

`push(list, value)` adds to the end of a list. `l = list_set(l, i, v)` writes in its place, when nobody else has that list; if not it copies it once. `json_read(text,Note)` gives a record or what is wrong ([JSON.md](JSON.md)). `json_parse` reads all of JSON: escapes, nested
objects, arrays, decimals, `true`, `null`. `map_or(m, key, other)` reads a map, record or JSON
object with a default. `keys(m)` gives its names in order. `json_ok(text)` says whether all of a
text is JSON, as RFC 8259 writes it: not `007`, `1.`, `[1,]`, `"\x"` nor a text with an end of line in it. `json_parse` of what is no JSON, or has something after it
(`12abc`), is an empty value; it goes on taking `007` as 7, `1.` as 1, and any letter after a `\` in a text. Numbers keep every digit; a whole
number longer than 64 bits becomes a decimal one.

`sql_ask("select * from t where name = ? and n > ?", [name, 5])` asks sqlite3, and `pg_ask("... name = $1", [name])` PostgreSQL, with the values apart: each one
goes in the place of its mark, and nothing in it is read as SQL. A value is `I`, `F`, `B`, `S` or `None`, that is NULL (`json_parse("null")` gives it too); anything
else, and a number of values that is not the one of the marks, is an error. sqlite3 has no `B`: it gets 1 or 0. It may be several statements, and the marks go
on from one to the next. PostgreSQL gets `int8`, `float8`, `bool` and `text`: write `$1::date` when it has to be another thing. `sql_eval` and `pg_eval` are for a question that the program wrote whole.
A database that stays, and one that is written, is `std/db.lyn` ([DB.md](DB.md)).

`std/proc.lyn` runs other programs without a shell: `proc.run(argv, env, input, ms)` gives how it
ended and what it wrote, `run_quiet` leaves its errors out, `run_to` writes to a file, `run_here`
shares this terminal, `start` keeps pipes open and `leave` lets it go on alone.

`std/net.lyn` opens TCP connections with a time limit and reads lines or exact pieces from them;
`std/http.lyn` asks one HTTP question on such a connection. `std/web.lyn` does both for an
address, `https://` too: `web.fetch("GET", url, [], "", 20000)` gives the status and the body.
`web.save(url, path, 60000)` brings a file: it follows redirections and uses the proxy of the system. All of them give a `Result`: `Ok` with it, or `Err` with the
reason ([which](../std/README.md)).
What they read is `Tn` ([NETWORK.md](NETWORK.md)).

`wrapping_add`, `wrapping_sub` and `wrapping_mul` wrap at 64 bits. A normal `+`, `-` or `*` of the same values stops with `E513`.

`std/yaml.lyn` reads YAML 1.2 and gives JSON text, or `Err` with the line and column. With the yaml-test-suite: 263 documents give
the same JSON, the 94 that are wrong are errors, 16 are refused (all for a tag that is not of the core schema), 0 give another value and 0 wrong
ones are taken. 30 000 changed documents against libfyaml, PyYAML and ruamel: each of the 57 where they differ is a fault of libfyaml
that the other two or the standard show (tabs between parts, a last line of spaces, %YAML 1.3), none of the reader. `std/xml.lyn` checks that an
XML 1.0 document is well formed, with its DTD inside, and gives nodes. With the test suite of the W3C: the 877 that are not well formed
are errors, 696 give what expat gives and 233 the canonical form they have to, 0 differ; 62 000 changed documents against expat, 0
taken that it refuses and 0 with other nodes. Both stop at 2,048 levels one inside the other, and a text of Lyn ends at its
first NUL byte. A text of 1024 bytes or more keeps its length in 16 places of its own, which shorter texts never take, so a slice of
it does not count it again; `tests/dogfood/length_cache.lyn` checks that and the lengths. The XML reader takes 23 ms for 100 KB and
649 ms for 4 MB (on main a217768: 22 ms and 8153 ms).
`std/schema.lyn` checks JSON against a JSON Schema and gives what fits as `V` for one use. `std/toolcall.lyn` runs a tool call of a model only when the tool is allowed and its arguments fit ([VERIFY.md](VERIFY.md)).
`std/retry.lyn`, `std/rate.lyn` and `std/cache.lyn` try again, limit a rate, and keep a value until it ends.
`std/jwt.lyn` makes and checks an HS256 token, and `jwt.token` reads random bytes. That cryptography has had no outside review.

`std/hash.lyn` has SHA-256, 384 and 512, SHA-1, MD5, HMAC, PBKDF2 and base64; `std/scram.lyn` signs in
with SCRAM. `std/tls.lyn` is a TLS client, 1.3 and 1.2 (ChaCha20-Poly1305 or
AES-GCM of 128 or 256 bits, with X25519, P-256 or P-384), over
`std/big.lyn` (keys and signatures) and `std/x509.lyn` (certificates). The slow steps are ours, in
`src/host/x86_64/crypt.S`. **It has had no outside review.** It is only the client side.
A second connection to the same server goes on from the first one (TLS 1.3, `psk_dhe_ke`): new keys, and no certificates nor signatures; from 17 to 5 ms with a
local server. A ticket is used once and for an hour at most, only by who asks with the same name, mode and files, and it is in memory that the connections of the
process share, so that memory has a secret that could open a new connection, never the ones there were. Sessions of 1.2 are not resumed, and none on Windows, where connections
share no memory.
Revoked certificates are refused when there is a list of them (PEM `X509 CRL`), in the file `ca` or in the one
that `SSL_CRL_FILE` names; then each authority of the chain must have one, signed and in date. They are refused too when the server brings an answer of its
authority that says so (OCSP stapling), and when the certificate says that it always brings one and there is no good one. Without any of that a revoked certificate
is accepted until it expires, as `curl` and `psql` do. Nobody goes to the network for lists, nor for OCSP.

`std/pqc.lyn` has the ciphers that a quantum computer would not break: ML-KEM-1024 (`kem_keys`, `kem_lock`, `kem_open`), ML-DSA-87
(`dsa_keys`, `dsa_sign`, `dsa_ok`) and SLH-DSA-SHA2-128s (`slh_keys`, `slh_sign`, `slh_ok`), and SHA-3. It gives the same bytes as OpenSSL
3.6.5; it has had no outside review either. `http_get` uses `tools/fetch.lyn`. Neither `openssl` nor `curl` is started any more.

`std/pattern.lyn` looks for patterns: `p := pattern.make("er+or|fail(ed)?", "")`, `pattern.find(p, s, 0)` gives where,
`pattern.has(p, s)`, `pattern.swap(p, s, "new")`. No pattern can make it wait for ever.

`std/pack.lyn` opens tar (also gzip, bzip2, zstd and xz), zip and `.deb`: `pack.open("a.tgz", "folder", [], 0)` gives `""` or what is
wrong. No name can leave the folder. `lyn unpack` does it from a terminal. `mem_unpack` and `mem_msgpack` are the same for memory.
`std/deflate.lyn` makes gzip and DEFLATE as zlib does at level 6 (LZ77 with lazy matches, then the smallest of Huffman blocks of its own, the fixed
ones or stored): `deflate.gzip(at, n)` and `deflate.raw(at, n)` give `[memory, bytes]`, `deflate.gzip_text(s)` the same for a text. `deflate.state()` is
the memory it works in (some 750 KB); `deflate.gzip_in(st, at, n)` reuses it, for many small ones. Against `gzip -6`: 0.3% bigger, about twice the time. GNU
`gunzip`, zlib and `pack.bytes` open all it makes (`tests/dogfood/gzip_round.lyn`).

`std/unicode.lyn` is Unicode 16.0, from `std/unicode_data.lyn` (made by `lyn tools/unicode.lyn gen DIR` from the Unicode Character Database): `u :=
unicode.tables()` once (some 3 ms), then `category(u, cp)`, `ccc(u, cp)`, the full case of SpecialCasing (`upper`, `lower` with final `Σ`, `title` by word,
`fold`) and the four normal forms `nfc`, `nfd`, `nfkc`, `nfkd`. A byte that is not UTF-8 comes out as U+FFFD. `lyn tools/unicode.lyn check DIR` tries every
code point and all of `NormalizationTest.txt`: 0 wrong; `tests/dogfood/unicode.lyn` tries a part of it. Case that depends on the language (Turkish,
Lithuanian) is not done: none of the four forms needs it. `str_upper` stays ASCII and accented Latin.

Maps of the language keep the order in which names came: `keys(m)` gives them so. `std/omap.lyn` is a map ordered by its names (first, last, after, before,
between, in O(log n)); `std/set.lyn` a set of texts with union, intersection and difference; `std/queue.lyn` a queue of anything (`put(q, [x])`, `front`
gives `[]` or `[x]`). All three keep their work O(1) or O(log n) when an older copy is still there: a map or a list of the language copies itself when a name
or a place it has gets another value, so they only add to those, and what changes is in memory of their own (`set.free`, `omap.free`).

`list_sort(xs, 0)` sorts by bytes and `list_sort(xs, 1)` by number; equal ones keep their order.
`str_packed(s, i)` is the letter at byte `i` times 8, plus how many bytes it takes: divide by 8, or ask `str.letter(s, i)` of `std/str.lyn`, that is only the letter.

`read_file` reads to the end, also what says no size (`/proc`, pipes). A file that is not there ends the program, compiled and with `--aot` the same way. A file with a byte 0 is no text, and ends the program with its place, with both of them: what comes after it would be lost (#1126). `read_bytes` reads such a file, and `str_chr(0)` and `\u0000` in json are errors too. `read_file_soft` gives `""` when the file is not there, and `file_exists` tells that from an empty file. `sys.own_tmp("name")` is a folder for temporary files that only this user can open.

`mem_rows(job)` turns the rows of a database that are in memory into JSON in one step: see `src/host/x86_64/crypt.S`.

`sin cos tan asin acos atan atan2 exp ln pow sqrt floor ceil` are ours (`src/host/x86_64/mathf.S`); no libm. `ln` is the natural logarithm. Base 10 is `ln(x)/ln(10)`. `print(ln(100.0)/ln(10.0))` printed `2`. Against the exact value, 20,000 of each:
within 0.75 units of the last place, and 0.89 for `atan`, 0.96 for `atan2` and 1.73 for `tan`. Without FMA they use the x87 unit, slower.

`fma(a, b, c)` is `a*b + c` rounded once, and `a*b + c` is still rounded twice: a program that wants the first one says so. The digits are the same in any
processor: the ones without that instruction do it with whole numbers, some thirty times slower. Against the instruction, 100 million of each kind of number: the same bits.

## A program in one file

A first line that starts with `#!` is ignored, so a `.lyn` file can be run by its name:

```lyn
#!/usr/bin/env lyn
m/hello
f/main()>U/io{print("hello")}
```

`write_file` writes the new bytes beside the file and then replaces the name. A stop in the middle leaves the old file or the new complete file. On Linux the folder is synced after the replace. A cut of power can still lose the last write if the disk did not keep those bytes. A link is followed, and the file it names is the one replaced; the mode of the file that was there is kept. A pipe or a device is written where it is.

`lyn affected FILE` prints the tests under `$LYN_ROOT/tests` that a change of FILE can break: a test that imports it, or imports something that imports it, or runs it as a command. A file that is not a module gives every test. `lyn qa --changed FILE` runs those tests. `lyn mutate FILE` changes one operator or condition of FILE at a time and names each change that the tests did not catch. A change that is not a program is counted apart, not as caught.


`chmod +x hello.lyn`, then `./hello.lyn`.

## Commands written in Lyn

`lyn help` lists them: `as build install cat ls cp mv rm mkdir touch head tail wc sort uniq find tree du tee cmp
pwd which env sleep date echo explain printf seq basename dirname sh stty tput clear seed gui unpack bench lint rigor affected mutate debate vaccine sabotage reach pocket words contract shrink forget vote try fmt doctor report api unstable handoff rehearse learn memory undo whatif assume replica capsule bait conf review save examples diff audit cost map face plan update uninstall retire names witness shadow keys stat prop easy compact replay`. Each is one file in `tools/cmd`; a new
command is a new file, and `lyn NAME` runs it. `lyn which cat` printed `lyn cat`. `lyn which uname` printed `/usr/sbin/uname`. `lyn which nosuch_cmd_xyz` printed `lyn: there is no nosuch_cmd_xyz` and ended with 1. `lyn help NAME` prints the first `///` lines of that file: its options, and where it is not as GNU
(`grep -r` does not go into hidden folders), and one example from `std/examples.lyn`. `lyn qa` runs each of those examples in a temp folder; a failing example names the command. `tests/cmd/help_example.lyn` copies `src`, `std` and `tools`, changes the `cat` row so that example fails, runs the same test, and looks that the printed line names the command. That run printed `cat 1|lyn cat: missing-help-example.txt: No such file or directory`. A command with no row is left out. `lyn help cat` printed:

```
cat [-n] [FILE...]        files one after another; the standard input without FILE or with -
example: lyn cat a.txt
```

An option they do not know is an error, never ignored. `std/sys.lyn` is the only one that knows the system.

```bash
lyn cat > notes.txt <<'EOF'
any text, $as 'it' is
EOF
lyn find src -name '*.lyn' | lyn wc -l
```

They go through big files in assembly (`src/host/x86_64/scan.S`, `grep.S`, `sort.S`), 256 KB at a time: `io_count`, `io_lines`,
`io_last`, `io_number`, `io_uniq`, `io_cmp`, `io_grep`, `io_sort` and `io_walk` are for any program. With 40 MB they are faster than
those of GNU (`wc` 14 times, `sort` 3.7, `grep` 2 to 7); `wc -l`, `du`, `cat` and `grep -r` are about equal. With small files the
start decides.

The commands `echo`, `cat`, `wc`, `ls`, `grep` and `head` of Lyn, with a file of 1450 bytes and 20 lines, on an AMD Ryzen 9 7900X3D (Linux 6.18.68-1-cachyos-lts): 80 runs, median microseconds, process start included, GNU `/usr/bin/echo`, `/usr/bin/cat`, `/usr/sbin/wc`, `/usr/bin/ls`, `/usr/bin/grep` and `/usr/sbin/head`. In three runs Lyn took 2.02 to 3.26 of the time of GNU.

```text
bytes 1450 lines 20
echo lyn 3495 gnu 1717 ratio 2.04
cat lyn 4042 gnu 1593 ratio 2.54
wc lyn 4212 gnu 2087 ratio 2.02
ls lyn 4490 gnu 1722 ratio 2.61
grep lyn 6584 gnu 2066 ratio 3.19
head lyn 4384 gnu 1787 ratio 2.45
```

```text
bytes 1450 lines 20
echo lyn 3695 gnu 1580 ratio 2.34
cat lyn 3910 gnu 1650 ratio 2.37
wc lyn 4375 gnu 1799 ratio 2.43
ls lyn 4755 gnu 1749 ratio 2.72
grep lyn 6386 gnu 2021 ratio 3.16
head lyn 4637 gnu 1723 ratio 2.69
```

```text
bytes 1450 lines 20
echo lyn 3567 gnu 1649 ratio 2.16
cat lyn 3942 gnu 1717 ratio 2.30
wc lyn 4329 gnu 1889 ratio 2.29
ls lyn 4461 gnu 1709 ratio 2.61
grep lyn 6679 gnu 2049 ratio 3.26
head lyn 4514 gnu 1627 ratio 2.77
```

A command is started with only what it uses of its modules
(`src/front/x86_64/prune.S`) and already read: `lyn --images`, that the build calls, leaves one file for each in `target/debug/lyn.images`
(`src/front/x86_64/image.S`). When the binary, the command or a module of it changed, its text is read as before. `LYN_IMAGES=why` says why
an image was not used. They start without `--check`: `tests/cmd/bulk.lyn` checks them all. `sort` goes by bytes, as with `LC_ALL=C`. `sort -r` puts equal lines in the reverse of the order they came, as GNU `sort -r` does. `sort -n -r` of `2 b`, `1 a`, `1 c`, `3 d` prints `3 d`, `2 b`, `1 c`, `1 a`.

`lyn sh` is a shell: pipes, `&&`, `for`, `while`, `case`, functions, `<<`, `$((..))`, its files as `#!`. 82 texts give the same as `dash`.
`trap ACTION EXIT` (or `0`) runs ACTION once when the shell ends, also by `exit` or `set -e`. A second one takes the place of the first, `trap - EXIT`
takes it away, and `trap` alone prints them all as `trap -- 'ACTION' NAME`. `trap ACTION TERM WINCH 28 RTMIN+3` (signals 1 to 64, by name, with `SIG` or not,
or number; 34 to 64 are `RTMIN`, `RTMIN+1`.. `RTMAX-1`, `RTMAX`, as bash names them) runs ACTION when the signal comes, after the command that runs then, and goes on; `trap '' TERM` lets it go by, `trap - TERM` and `trap 15` take it back.
A program that the shell starts has them as they were, not the actions. A subshell prints those of its shell, runs only its own, and its own EXIT when it ends;
`$$` in it is that of the shell. `KILL` and `STOP` no process can hold; those of a fault (ILL TRAP BUS FPE SEGV SYS) are not held, because Linux ends a
process at once when a held one comes from a real fault; 32 and 33 the C library keeps for its threads: `sh: trap: SEGV is no signal that a trap can hold: ...`,
and 1. On Windows only EXIT: Windows has no signals.
`kill` takes `-NAME`, `-SIGNAME`, `-N` and `-s NAME`, 0 to 64; one that it does not know is `sh: kill: X is no signal: ...` and 1, and nothing is sent.
On Windows it is what `sh` and `/bin/sh` are, for programs of Lyn, and the other commands are `/usr/bin/NAME` there. A program made with `--aot`
has them when a Lyn started it.

`rm -r` refuses `/`, the current folder and any folder above it, and never follows links.

## Calling the system from Lyn

`src/host/x86_64/ffi.S`: `ffi_call(ffi_sym(0, "getpid"), [])` calls a function of our own
assembly, or of the system on Windows, with integers, texts and decimals: they have the names and arguments that C uses, and no library of C is loaded; `ffi_mem`, `ffi_get`, `ffi_put` work on raw memory.
Calls are made from the machine code too, and the place of each function is remembered.

**Little protects raw memory.** Only what `ffi_mem` gave knows where it ends. What `--check` and the errors with a number see is the rest of the language. These take an address, a size or a function as they
are given, and nobody looks whether they are right:

- `ffi_get`, `ffi_put`, `ffi_str`, `ffi_free`, `ffi_call` and what `ffi_call` calls; `mem_be`, `mem_ints`, `mem_xor` and all the others with `mem_` and an address.
- `ffi_mem(n)` gives 0 when there is no memory for n bytes, or n is less than 0: look at it. What it gives is not collected: `ffi_free` it, once.
- A wrong address that did not come from `ffi_mem` may end the program, and it may also read or change something else of it, without a word. Only the first one is seen.
- `ffi_get` of 1 byte is 0 to 255. Of 2 and 4 it may be less than 0, as in C; `mem_be` and `mem_le` never are, up to 7 bytes.
- `mem_be(ptr, off, size)` reads with the highest byte first, `mem_le` with the lowest. `mem_put_be` and `mem_put_le` write the same way and give the pointer.
  The size is any width from 1 to 8, 3 and 6 too; another one, or address 0, ends the program with `E517: mem: the size must be 1 to 8` or `E517: mem: null address`.
  A number below 0 is written as C writes it, and one that does not fit loses its highest bytes. `tls`, `pqc`, `net`, `ip` and `x11` use them, not loops of their own.
  What `ffi_mem` gives knows how big it is (#1120). `off + size` out of it ends the program with `E517`, that says how many bytes, where and how many there are, and so does using it after
  `ffi_free`, or giving it back twice. It is so for these four, and for `ffi_get`, `ffi_put`, `ffi_getf` and `ffi_putf`. What is not known goes on, as before: a pointer that C gave, a place
  inside of a memory (`b+8`), what `ffi_call`, `ffi_str` and `mem_ints` do with an address, and a memory that was given back and that another one has now.
- What is looked at: that it is inside of what `ffi_mem` gave, that a size is 1, 2, 4 or 8, how many arguments there are, and their kinds.

When it ends the program: `lyn: internal error: signal 11 (in fn app.load) at app.lyn:12`, one `called from` line for each active call, and exit 139. The
optimizer may put a function inside of who calls it, and then the message names that one: `LYN_OPT=0` gives all of them. It never leaves a core file.

`tests/dogfood/only_lyn.lyn` fails when a file in another language appears or grows, shell
included and in `.github` too, when a `.lyn` file starts the interpreter of another language, or when our assembly starts one more foreign program. Its lists are debt: they only shrink.

**Lyn first** (rule 2 of [CONTRIBUTING.md](../CONTRIBUTING.md), #1210). `lyn rigor pr.md` wants a section `## Assembly` with `None.`, `Necessary:` and why, or
`Moved to Lyn:` and what moved, with `Removed:` and the assembly that went. `tests/dogfood/assembly_inventory.lyn` holds [ASSEMBLY.md](ASSEMBLY.md) to the `.S` files that are there. It reads the words only: whether assembly was necessary is for who reviews. A body without that section printed
`FAIL no section ## Assembly (see .github/pull_request_template.md)`. `tests/dogfood/lyn_first.lyn` looks at the pages that carry the rule and printed
`lyn first: 0 missing`.
