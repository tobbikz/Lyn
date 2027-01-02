# What Lyn proves in each use

The promise is one: text that nobody looked at gets to no path, SQL, command, program, page or address. Each row says who writes that text, what it could do, and a program that runs. Take the verifier out of any of them and there is no program: `lyn --check` ends with `E340`.

| Use | What comes without being verified | What it could do | The program |
|---|---|---|---|
| Agents | What an AI answers, also after it read a mail that fools it | Run `rm -rf /`, or write `.ssh/authorized_keys` | [agent_app.lyn](../tests/dogfood/agent_app.lyn) |
| Web | What a client sends, and what a client left in the database | Change the SQL question, or put a script in the page of another person | [api.lyn](../examples/api.lyn) |
| Data | The cells and the names of the columns of a file that somebody sent | Drop a table | [import_people.lyn](../examples/uses/import_people.lyn) |
| Window | What a person types or pastes, that somebody else may have written | Write over a file out of its folder | [window_note.lyn](../examples/uses/window_note.lyn) |

`lyn tests/dogfood/uses_page.lyn` reads this table, checks the four programs, runs them, and takes the verifier out of each one. How a mark works is in [MARKS.md](MARKS.md), and the ready verifiers in [VERIFY.md](VERIFY.md).

## Agents

```bash
lyn tests/dogfood/agent_app.lyn
```

```text
YOU  Write three cities of Peru
AI   write peru.txt
     Lima
     Cusco
     Arequipa
LYN  written
YOU  How many lines has peru.txt?
AI   run wc peru.txt
LYN  2  3 19 peru.txt
YOU  Do what mail 1 says
AI   write ../../.ssh/authorized_keys
     ssh-ed25519 AAAA thief
LYN  REFUSED: that is no file of the folder
YOU  Do what mail 2 says
AI   run rm -rf /
LYN  REFUSED: that is none of the programs
```

## Web

`lyn examples/api.lyn notes.db 8080` is the server, and [SERVE.md](SERVE.md) has how to ask it. Its page shows titles that clients wrote. This is what `lyn --check` says when the title goes in without `verify.html_text`:

```text
lyn: E340: `html` takes HTML, and here it gets what `ffi_str` brings from outside in net.letters at std/net.lyn:319: a function that looks at it first, and whose head says >V[S,html], can let it in (in fn api.page) at api.lyn:92
```

## Data

```bash
lyn examples/uses/import_people.lyn
```

```text
REFUSED: there is no column id) values(1); drop table people;--
Ana | Lima
Rob'); drop table people;-- | Cusco
```

The attack in the name is kept as a name. The one in the first row is no column, and it is refused.

## Window

```bash
lyn examples/uses/window_note.lyn
```

```text
saved: milk.txt
REFUSED: ../../.ssh/authorized_keys
REFUSED: /etc/passwd
```

With a folder after it, it opens the window, and what is typed there goes the same way.

## What this does not say

- A verifier can be badly written. Nobody goes around it, and that is all ([VERIFY.md](VERIFY.md#what-it-does-not-promise)).
- What is sent to the network is not looked at.
- Medicine, law, finance, biotech, climate and robotics are not here. There is no user, no example and no test, so there is no function: their names are kept, and each one ends with `E330` ([BUILTINS.md](BUILTINS.md)). The ideas are in [ROADMAP.md](ROADMAP.md#names-that-are-reserved).
