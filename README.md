# Lyn

![A pond of Lyn turtles](docs/art/banner.svg)

Lyn is a language. You write a program in `.lyn` files: functions, records, enums, lists, maps, and closures. Each function becomes machine code the first time it is called. `lyn file.lyn` runs it. `lyn --check file.lyn` reads the types and the effects. `lyn --fmt file.lyn` puts the spaces in order and keeps the line breaks between items. `lyn --fmt --check file.lyn` says whether that would change the file, and writes nothing. `lyn --aot file.lyn -o bin` writes one binary. `std/` holds the kits: files, text, archives, the network, and TLS.

The commands `echo`, `cat`, `wc`, `ls`, `grep` and `head` of Lyn, with a file of 1450 bytes and 20 lines, on an AMD Ryzen 9 7900X3D (Linux 6.18.68-1-cachyos-lts): 80 runs, median microseconds, process start included, GNU `/usr/bin/echo`, `/usr/bin/cat`, `/usr/sbin/wc`, `/usr/bin/ls`, `/usr/bin/grep` and `/usr/sbin/head`. In three runs Lyn took 2.02 to 3.26 of the time of GNU.

## Check

`--check` stops a program that breaks a type or an effect. It does not run the program.

`print` needs `io`. A `pure` function says that it uses no effect:

```lyn
module error_pure_io

// print needs io; a pure function says that it uses no effect.
fn main() pure {
    print("hi")
}
```

```bash
lyn --check examples/error_pure_io.lyn
```

It printed:

```
lyn: line 4, column 4: `main` is pure, and it needs `io` in error_pure_io.lyn
```

A path that came from a file cannot go straight into `write_file`:

```lyn
module error_unverified_path

// read_file brings text from outside; write_file needs a verified path.
raw = read_file("note.txt")
write_file(raw, "x")
```

```bash
lyn --check examples/error_unverified_path.lyn
```

It printed:

```
lyn: E340: `write_file` takes a path, and here it gets what `read_file` brings from outside in error_unverified_path.main at examples/error_unverified_path.lyn:4: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn error_unverified_path.main) at examples/error_unverified_path.lyn:5
```

`lyn tests/dogfood/limits_shown.lyn` tries the same through a list, a record, a closure and another name, at a file, SQL, a command and a page. The longer notes are on [Marks](docs/MARKS.md) and [Errors](docs/ERRORS.md).

`--check` also reports a name that nothing gives a value to, including when the only block is a condition that is written and never true. `lyn --check` of that program printed `lyn: E311: unbound nv (in fn t.main)` with the file and the line. `get([1,2,3],9)` printed `lyn: E515: get: there is no element 9, the list has 3` and `failed get`. `print(1/0)` printed `lyn: E514: division by zero`. `get([1,2,3],1)` printed `proved get` and `check ok`. `8/2` printed `check ok`. A divisor that is not known before the run still stops with `E514` when it is zero. `tests/dogfood/check_never.lyn` and `tests/dogfood/check_seen.lyn` cover these.

`--check` also notices a text that looks like a key or a password. It prints the file and the line, and not the text. A line with `// key-ok:` and a reason is left alone.

```bash
lyn --check key.lyn
```

A file whose second line prints `sk-` and 29 more letters and digits printed:

```
lyn: notice: a text looks like a key at key.lyn:2
check ok
```

The same check of a file that prints `hello` printed `check ok`. Of 726 `.lyn` files, 27 lines say `// key-ok:` and a reason, and `--check` of those 726 files printed no notice. Five written samples were noticed: `sk-` and 29 more, `AKIAIOSFODNN7EXAMPLE`, `password:="hunter2"`, `password=hunter2`, and the same password inside a longer text. These were not noticed: `ask-` and 29 more, `mypassword=hunter2`, `sk-`, `hello`, and `db_password=hunter2` was noticed.

## Version

The version is the one of [lyn.toml](lyn.toml), and it is written only there. `lyn build` puts it in the binary, `lyn --version` prints it, and the tag of a release is `v` and that number. `lyn build` refuses a `lyn.toml` without it.

While it begins with `0.`, what works today can change in the next version. Before this, the binary said `1.10.0-wave5-kits` and the tag `v1.0.0`; both came before `0.4.0`, and what was measured with them keeps their name in its page.

## Glossary

### First steps

- [Start](docs/start/README.md): Linux, Windows, and macOS, then a first project.
- [Core](docs/core/README.md): the commands, the folders, and what is still experimental.
- [Limits](docs/limits/README.md): the machines, a text, the recursion limit, and a value from outside.
- [Art](docs/art/README.md): the banner, the palette, and the small turtle.

### Language

- [Syntax](docs/SYNTAX.md): every form, with a tested example. In `@post` the result is `ret`.
- [Easy syntax](docs/EASY.md): the form for people, `if x > 1 { print("yes") }`. Lyn reads both.
- [Old value](docs/OLD.md): the design of a name for the value before the call, not built yet.
- [Tasks](docs/TASKS.md): several things at once in one program, in blocks that wait for all of them; channels, and work in all the cores.
- [What a text costs](docs/TEXTS.md): which functions go along the whole text.
- [Databases](docs/DB.md): sqlite and PostgreSQL, where a value never becomes part of the question.
- [A server](docs/SERVE.md): a page or an API over HTTP, where what a client says cannot get to a file, SQL or a command by itself.
- [A page](docs/PAGE.md): what it has, how it looks and what it does, all in Lyn. Lyn draws it in its own window and brings it from a server, with no HTML, CSS nor JavaScript.
- [One function for many types](docs/GENERICS.md): `f/id[T](x:T)>T`, and `--check` keeps what `T` is.
- [What is done when a block ends](docs/DEFER.md): `defer close(fd)`, also with an error.
- [JSON](docs/JSON.md): read into a record, with what is wrong and where.
- [What a server says of itself](docs/WATCH.md): a log without secrets, metrics and traces.
- [Naming](docs/NAMING.md): one verb for each operation of the library. The owner approved it.
- [Marks](docs/MARKS.md): Verified, Inferred, and Tainted.
- [Profiles](docs/PROFILES.md): what `--check`, a run, and `--aot` keep.
- [Errors](docs/ERRORS.md): each `Exxx` that a program can print.
- [Match](docs/MATCH.md): types with cases, Option, and Result.
- [Results](docs/RESULTS.md): how a result is opened.
- [Built-ins](docs/BUILTINS.md): what each built-in function does.
- [Try](docs/TRY.md): try many pieces of Lyn in one call and find the right function.
- [Verify](docs/VERIFY.md): who lets in what comes from outside.
- [Uses](docs/USES.md): agents, web, data and windows: what comes in, what it could do, and a program that stops it.
- [Kits](std/README.md): the optional kits in `std/`.

### Runtime

- [Memory](docs/MEMORY.md): the collector and the memory limit.
- [Network](docs/NETWORK.md): TCP, TLS, and HTTP.
- [Source tree](src/README.md): the folders of the compiler.
- [Front](src/front/README.md): lex, parse, and check.
- [Host](src/host/README.md): machine code, memory, and the commands.
- [Lang](src/lang/README.md): the modules in `src/lang`.

### Tools

- [Build and debug](docs/QA_DEBUG.md): build, test, search, and debug.
- [Vaccine](docs/VACCINE.md): a failure becomes a test.
- [Sabotage](docs/SABOTAGE.md): the same tests when the computer fails.
- [Shrink](docs/SHRINK.md): effects the tests did not use.
- [Report](docs/REPORT.md): a failure, ready to send by a person.
- [API](docs/API.md): a public function that accepts less.
- [Forget](docs/FORGET.md): what a program computed from one piece of data.
- [Reach](docs/REACH.md): what one value touched.
- [Doctor](docs/DOCTOR.md): what Lyn sees of this computer, and the differences that can matter.
- [Remember](docs/REMEMBER.md): what an agent remembers, with its mark.
- [Undo](docs/UNDO.md): undo what was approved.
- [What if](docs/WHATIF.md): change one value and see what moves.
- [Assume](docs/ASSUME.md): assumptions in sight.
- [Replica](docs/REPLICA.md): one file that can make a result again.
- [Capsule](docs/CAPSULE.md): a check to look at again on a day.
- [Guest](docs/GUEST.md): code that an AI or a stranger wrote, with only what you grant and with limits.
- [Bait](docs/BAIT.md): where a false value left a program.
- [Conf](docs/CONF.md): a configuration checked like code.
- [Review](docs/REVIEW.md): what a change means.
- [Save](docs/SAVE.md): a save that keeps a version.
- [Examples](docs/EXAMPLES.md): the programs of the documents.
- [Diff](docs/DIFF.md): two versions of one function.
- [Audit](docs/AUDIT.md): what a program trusts.
- [Retire](docs/RETIRE.md): functions that nothing calls, and functions not seen in runs.
- [Names](docs/NAMES.md): one function for what is repeated.
- [Witness](docs/WITNESS.md): who wrote a function, and which tests approved it.
- [Shadow](docs/SHADOW.md): the new version beside the old one.
- [Two keys](docs/TWO_KEYS.md): two approvals for a dangerous operation.
- [Source](docs/SOURCE.md): a program read as text.
- [Assembly](docs/ASSEMBLY.md): which assembly moves to Lyn and which stays.
- [Vote](docs/VOTE.md): a value that several sources agree on.
- [Words](docs/WORDS.md): a test from a rule said by a person.
- [Museum](docs/MUSEUM.md): wrong results that Lyn gave, and the test that keeps each answer.
- [Handoff](docs/HANDOFF.md): the state of a project, from commands that ran.
- [Rehearse](docs/REHEARSE.md): what a program would do, without doing it.
- [Learn](docs/LEARN.md): repair a broken program, in English and Spanish.
- [Contract](docs/CONTRACT.md): the form of data between teams.
- [Debate](docs/DEBATE.md): two ways of computing the same.
- [Cost](docs/COST.md): an estimate of a program before it runs.
- [Map](docs/MAP.md): a program as a city, from `lyn prof`.
- [Face](docs/FACE.md): a user text and a repair text for one error code.
- [Plan](docs/PLAN.md): steps from trusted input only.
- [Dates](docs/DATES.md): a date across a time zone.
- [Decimals](docs/DEC.md): exact decimals for money, without Float.
- [A world for a test](docs/FAKE.md): files, the clock and the network are of the test, and the code is the same.
- [Properties](docs/PROP.md): a generated test from a seed, with shrink and replay.
- [Prove](docs/PROVE.md): a range, an index, `@pre` or `@post` at check time.
- [Fuzz](docs/FUZZ.md): damaged programs that must not signal 11 or hang.
- [Seed](docs/SEED.md): the same `rand` seed prints the same.
- [Line ends](docs/ENDS.md): a file keeps LF or CRLF.

### Product

- [TUI](docs/TUI.md): the terminal library.
- [Interface](docs/GUI_BAR.md): the window, the letters, and the pixels.
- [Pocket](docs/POCKET.md): how small a program is today.
- [Benchmarks](docs/BENCHMARKS.md): Lyn, C, and Rust. The C and the Rust of each row are in [lyn-bench](https://github.com/tobbikz/lyn-bench).
- [Grammar](https://github.com/tobbikz/lyn-grammar): a `.lyn` file in an editor.
- [Roadmap](docs/ROADMAP.md): domains and what is still open.

### A change

- [Change steps](AGENTS.md): the steps of a change.
- [Contributing](CONTRIBUTING.md): the rules of the owner, Lyn first among them.
- [No product shortcuts](docs/agents/README.md#no-product-shortcuts): the engine of a product is written in `.lyn`, not first in another language.
- [Agents](docs/agents/README.md): one `.lyn` surface, and wire between peers.
- [Contributions](docs/contributions/README.md): one way to run, and the pages a change updates.
- [Security](SECURITY.md): how to report a hole.
- [Threat model](THREAT_MODEL.md): what Lyn trusts.
- [Issue form](.github/ISSUE_TEMPLATE/issue.md): the form of an issue.
- [Pull request form](.github/pull_request_template.md): the form of a pull request.

---

![A terminal demo of real lyn commands](docs/art/check.gif)

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
