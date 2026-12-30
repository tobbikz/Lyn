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

Without `--skip-tests` it runs `lyn qa TESTS` on the project's tests folder and keeps the real `LYN_ROOT`, so a test that takes `i/sys` still finds the std module. A tiny project whose `tests/one.lyn` takes `i/sys` and prints `a/b` gave `qa: 1 passed, 0 failed`. The untested `.lyn` files are named. A failing qa run is listed under `what is next`.

Open assumptions are `assume(..)` in the code and `TODO`, `FIXME` or `XXX` in a comment, each with file and line, from reading the `.lyn` files. The walk does not follow a symlink.

A `--note` or `--stdin` text is printed as `Inferred:`: no command produced it. Every line of a multiline note is marked Inferred.

Secrets are taken out of the whole report: values of env names that look like a token, a password, a key, `pwd` or `pass` (the name `PWD` stays); the home path; credentials in a URL; a private key block; `key=value` and `key: value` secrets; Bearer tokens; `ghp_`, `github_pat_`, `sk-`, `xox`, `AKIA`; JWTs. Other env values stay. `--note 'password=hunter22 ghp_abcdefTOKEN'` printed `Inferred: [taken] [taken]`.

Outside a git repository the git commands still run, their exit is not 0, and the report says that it is not a git repository or that git could not run.

Unknown options end with 1.

`tests/cmd/handoff_one.lyn` printed:

```
git facts inferred skip and no git: 6 cases, 0 wrong
note secrets of several kinds are taken out: 6 cases, 0 wrong
qa keeps LYN_ROOT and a std import passes: 2 cases, 0 wrong
failing qa is next and untested files are named: 2 cases, 0 wrong
multiline note is Inferred on every line: 2 cases, 0 wrong
walk does not follow a symlink: 1 case, 0 wrong
unknown option ends nonzero: 1 case, 0 wrong
```
