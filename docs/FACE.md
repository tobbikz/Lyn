# Face: a user text and a repair text (#993)

An error has a code, a text for the person who uses the program (with what to do now), and a text for who repairs it. Both are found by the same code.

`std/face.lyn` holds the faces. `lyn face CODE` prints them. Built-in user texts are fixed sentences and are not scrubbed. A face a program defines with `face.own` wholly replaces unsafe user text. `face.from` splits a real runtime message: it looks only at `lyn:` lines, keeps the call trace in the repair text, and gives an uncoded stop such as `assert failed` the code `E_RUN`. `lyn face --run FILE [ARG...]` runs a program, passes its output and arguments through, and keeps the exit code. `--log FILE` prints only the user text; the repair text goes to the log.

```bash
lyn face E340
lyn face E560
lyn face --own APP5 "Try again?" "APP5: empty id"
lyn face --run boom.lyn
lyn face --run --log repair.log boom.lyn
```

`lyn face E340` printed:

```text
user E340 A text from outside was used where it can hurt. Stop and ask who repairs it.
repair E340 E340: Text from outside reached a path, SQL, a command, a program, HTML or a URL. Pass it through a verifier: lyn try -s verify, or sys.below(dir,name), or std/verify.lyn
```

`lyn face E560` printed:

```text
user E560 A secret must not go to a public place. Stop and ask who repairs it.
repair E560 E560: secret must not flow to public
```

`lyn face --own APP5 "Try again?" "APP5: empty id"` printed:

```text
user APP5 Try again?
repair APP5 APP5: empty id
```

`lyn face --run` of a program that called `get` past the end of a list printed:

```text
user E515 An index is outside the list. Check the position you gave.
repair E515 lyn: E515: get: there is no element 9, the list has 1 (in fn boom.main) at /tmp/lyn_plan_docs_1000/boom.lyn:4
```

The command ended with 1. The user line has no path. The repair line is the full runtime line. `lyn face --run --log repair.log` of a program that failed `assert` printed only the user line; `repair.log` held:

```text
repair E_RUN lyn: assert failed (in fn asrt.main) at /tmp/lyn_plan_docs_1000/asrt.lyn:3
```

The compiler codes are those of `know.errors()` and `docs/ERRORS.md`. Runtime codes include `E_FS`, `E_NET` and `E_RUN`. A user text that holds a path, a query, `key=value`, a SQL verb, a long mixed token, a file name or a secret such as `AKIAIOSFODNN7EXAMPLE` is replaced.

Test: `tests/cmd/face_one.lyn`.
