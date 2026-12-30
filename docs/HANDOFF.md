# Handoff: the state of a project (#995)

Who comes next needs what changed, which tests passed, what was not tested, which assumptions are open, and what is next. `lyn handoff` writes that from commands that ran.

```bash
lyn handoff                 # this folder
lyn handoff --skip-tests    # do not run lyn qa; say so
lyn handoff --note TEXT     # a note of a person or an agent, marked Inferred
lyn handoff --stdin         # the same, from the standard input
lyn handoff PATH            # another folder
```

`lyn handoff --skip-tests` in this tree printed, among other lines:

```
what changed: git status --short
command: git -C /tmp/lync/old/w1112 status --short
exit: 0
```

and later:

```
which tests pass: skipped with --skip-tests: the tests were not run
what was not tested: the tests, because --skip-tests was given
```

Without `--skip-tests` it runs `lyn qa` with `LYN_ROOT` set to the project, and pastes the command, the exit code and the output. A tiny project whose `tests/one.lyn` prints `1` gave `qa: 1 passed, 0 failed`.

Open assumptions are `assume(..)` in the code and `TODO`, `FIXME` or `XXX` in a comment, each with file and line, from reading the `.lyn` files.

A `--note` or `--stdin` text is printed as `Inferred:`: no command produced it.

Secrets are taken out of the whole report: values of env names that look like a token, a password or a key; the home path; credentials in a URL; a private key block. Other env values stay. `HANDOFF_TOKEN=handoff-secret-995` with `--note "token is handoff-secret-995"` printed `Inferred: token is [taken]`.

Outside a git repository the git commands still run, their exit is not 0, and the report says that it is not a git repository or that git could not run.

Unknown options end with 1.

Test: `tests/cmd/handoff_one.lyn`.
