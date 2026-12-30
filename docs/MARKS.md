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

Ready verifiers are in [VERIFY.md](VERIFY.md).

## What `--check` also sees

- A shell in a list (`sh`, `bash`, and the others in `marks.S`): what comes after `-c` is a command, and takes `V[S,shell]`.
- `http_get`, `web.fetch`, and `web.save` take `V[S,url]`.
- `sys.below(dir,way)` is the verifier for a file name under `dir`. It does not look at links.
- Digits of a number are not a path. In SQL, right after a `-`, they can start a comment, and that is refused.

What `--check` does not see is written in the source of `marks.S`: a file written and then given to `sh`, and a command taken by a program the table does not name.
