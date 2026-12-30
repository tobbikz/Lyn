# Face: a user text and a repair text (#993)

An error has a code, a text for the person who uses the program (with what to do now), and a text for who repairs it. Both are found by the same code.

`std/face.lyn` holds the faces. `lyn face CODE` prints them. The user text is a fixed sentence. Anything interpolated is scrubbed: a path, a query or a secret cannot stay in it.

```bash
lyn face E340
lyn face missing
lyn face --own APP1 "Try again." "APP1: empty id"
```

`lyn face E340` printed:

```text
user E340 A text from outside was used where it can hurt. Stop and ask who repairs it.
repair E340 E340: Text from outside reached a path, SQL, a command, a program, HTML or a URL. Pass it through a verifier: lyn try -s verify, or sys.below(dir,name), or std/verify.lyn
```

`lyn face missing` printed:

```text
user missing The file is not there. Check the name and try again.
repair missing missing: the read found no file
```

The compiler codes are those of `know.errors()` and `docs/ERRORS.md`. Runtime codes include `E_FS`, `E_NET` and `missing`. A program defines its own with `face.own` or `lyn face --own`.

Test: `tests/cmd/face_one.lyn`.
