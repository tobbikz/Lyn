# Undo what was approved (#1063)

`std/undo.lyn` runs an action as steps that can be undone. Before each step, the journal (a folder, mode 0700) keeps what was there, and the
permissions of the file. Paths in the journal are absolute. When the action fails half way, even when the program ends at that step, `lyn undo back JOURNAL` puts each
file back, the last first, and says what stayed. `lyn undo run JOURNAL PROGRAM` starts the journal, passes `LYN_UNDO_JOURNAL` to PROGRAM, and when PROGRAM fails puts the files
back. A step that has no undo only runs when a person approved it, and that approval says it has no undo. The approval is used once. `undo.approve` is not of this module: a person runs `lyn undo approve`.

```
m/job
i/undo
f/main()>U/io,fs{
  j:="journal"
  #undo.start(j){Err(e)>{print(e) exit(1)} Ok(s)>{s=s}}
  w:=undo.write(j,"files/a.txt","new a")
  w=undo.write(j,"files/b.txt","new b")
  ?undo.none(j,"send the invoice"){print("sent")}:{exit(2)}
  w=undo.write(j,"files/no/such/dir/c.txt","c")
  k:=undo.done(j)
}
```

```
$ lyn job.lyn
undo: no undo: send the invoice: a person approves it before it runs
$ lyn undo back journal
undone: write /tmp/lyn_docs1114/ud/files/b.txt: it was not there, and it is not now
undone: write /tmp/lyn_docs1114/ud/files/a.txt: it was not there, and it is not now
$ lyn undo approve journal "send the invoice" --by Ana
approved "send the invoice" by Ana: it has no undo, and the approval says so
$ lyn job.lyn
sent
lyn: E_FS: write /tmp/lyn_docs1114/ud/files/no/such/dir/c.txt (in fn undo.write) at std/undo.lyn:95
  called from job.main at job.lyn:9
$ lyn undo back journal
undone: write /tmp/lyn_docs1114/ud/files/no/such/dir/c.txt: it was not there, and it is not now
stayed: send the invoice (no undo; approved by Ana)
undone: write /tmp/lyn_docs1114/ud/files/b.txt: it was not there, and it is not now
undone: write /tmp/lyn_docs1114/ud/files/a.txt: it was not there, and it is not now
```

## The steps

| Step | What the journal keeps | Back |
|---|---|---|
| `undo.write(j, path, text)` | what the file had, its permissions, or that it was not there | the same bytes and permissions again, or no file |
| `undo.erase(j, path)` | what the file had, and its permissions | the file again |
| `undo.rename(j, from, to)` | both names, and what `to` had | `to` back to `from`, and the overwritten file |
| `undo.mkdir(j, path)` | that the folder was not there | the folder is removed when it was made |
| `undo.step(j, what, how)` | the recorded undo action | `stayed: .. (undo recorded: ..)` |
| `undo.none(j, what)` | that it ran, and who approved it | `stayed: ..` |

A write without a started journal is refused. A folder and a symlink are refused. If the journal cannot keep the backup, the write does not happen. Binary content is kept byte for byte. A missing `.before`, a failed unlink or a failed chmod reports `stayed` and keeps the step. Restored files are written with their mode from the start.

`undo.start` refuses a journal with an action that did not end: `lyn undo back` first. `undo.done` clears the steps first, then the backups. `undo.back(j)` does in
a program what `lyn undo back` does. After each step of back the journal is rewritten, so a crash leaves the steps that are still
to undo, and the next `back` continues. `tests/cmd/undo_one.lyn` writes a journal with `rolling` and runs `back` again.

`lyn undo run JOURNAL PROGRAM [ARG..]` starts the journal, runs PROGRAM, and when it ends with a code other than 0 it puts the files
back. Effects of a failed run that are not `undo.*` are reported as `possibly stayed`. When PROGRAM is a `.lyn` file, this Lyn runs it.

## An action without its undo is marked in the approval

`undo.none(j, what)` gives false, and nothing is done, until `lyn undo approve JOURNAL WHAT --by NAME` wrote in
`JOURNAL/approved` a line with what, who, when and `no undo`. Who approves sees that it has none. Empty names, tabs and line ends are refused.

`lyn undo plan FILE` says, for each call of FILE that acts:

- `can be undone`: `undo.write`, `undo.erase`, `undo.rename`, `undo.mkdir` and `undo.step`;
- `no undo`: `write_file`, `sys.unlink`, `sys.rename`.. do not keep what was there; `http_get`, `web.fetch`, `proc.run`, `sh_eval`,
  `sql_eval`.. send something that cannot be called back;
- `marked without undo`: `undo.none`;
- `unknown`: a call that may act and is not a known step. Plan does not say that nothing acts when such a call is there. It uses the declared effects of a function of the same text.

## What it cannot undo

What went out of the computer (an e-mail, a payment, a request), what another program changed at the same time, and a file that
was written without `undo.write`. Back puts the bytes and the permissions of a file back, not its owner.

Test: `tests/cmd/undo_one.lyn`.
