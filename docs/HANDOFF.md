# Handoff: the state of a project (#995)

Who comes next needs what changed, which tests passed, what was not tested, which assumptions are open, and what is next. `lyn handoff` writes that from commands that ran.

```bash
lyn handoff                 # this folder
lyn handoff --skip-tests    # do not run lyn qa; say so
lyn handoff --note TEXT     # a note of a person or an agent, marked Inferred
lyn handoff --stdin         # the same, from the standard input
lyn handoff PATH            # another folder
```

`lyn handoff --skip-tests /tmp/lyn-pr1112-project` printed, among other lines:

```
what changed: git status --short
command: git -C /tmp/lyn-pr1112-project status --short
exit: 0
```

and later:

```
which tests pass: skipped with --skip-tests: the tests were not run
what was not tested: the tests, because --skip-tests was given
```

Without `--skip-tests` it runs `lyn qa TESTS` on the project's tests folder and keeps the real `LYN_ROOT`, so a test that takes `i/sys` still finds the std module. `LYN_QA_STATE` points at a temp file, so the run does not write `target/qa-failed` of this tree. A tiny project whose `tests/one.lyn` takes `i/sys` and prints `a/b` gave `qa: 1 passed, 0 failed`. The untested `.lyn` files are those that no test imports or names. A failing qa run is listed under `what is next`.

Open assumptions are `assume(..)` in the code and `TODO`, `FIXME` or `XXX` in a comment, each with file and line, from reading the `.lyn` files. The walk does not follow a symlink.

A `--note` or `--stdin` text is printed as `Inferred:`: no command produced it. Every line of a multiline note is marked Inferred. The whole note is cleaned before it is split, so the body of a private key does not leak.

Secrets are taken out of the whole report: values of env names whose words are a token, a password, a key, `pwd` or `pass` (the name `PWD` stays; `KEYBOARD_LAYOUT` stays); the home path; credentials in a URL; a private key block; quoted keys, `:=`, and quoted values with spaces; a key that is a listed secret name or a piece or ending of one, so `db_password` and `DB_PASSWORD` are taken out; Bearer tokens; `ghp_`, `github_pat_`, `sk-` with dashes, `xox`, `AKIA`; JWTs. Other env values stay. A pattern that does not compile ends the command. `--note 'password=hunter22 ghp_abcdefTOKEN'` printed `Inferred: [taken] [taken]`. `--note '"password": "hunter22"'` printed `Inferred: [taken]`. `--note 'db_password=hunter2'`, `--note 'user_password=hunter2'`, `--note '"db_password": "hunter2"'` and `--note 'DB_PASSWORD=hunter2'` each printed `Inferred: [taken]`. `--note 'tests pass: 12'` kept that line.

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

`tests/cmd/handoff_more.lyn` printed:

```
quoted keys, :=, dashed sk- tokens and a multiline private key are taken out: 6 cases, 0 wrong
names that end with password are taken out: 4 cases, 0 wrong
tests pass stays and whole env key words are matched: 3 cases, 0 wrong
untested names only files no test imports: 2 cases, 0 wrong
qa state stays out of the tree: 1 case, 0 wrong
```
