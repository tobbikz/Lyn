# Undo what was approved (#1063)

`std/undo.lyn` runs an action as steps that can be undone. Before each step, the journal (a folder) keeps what was there, and the
permissions of the file. When the action fails half way, even when the program ends at that step, `lyn undo back JOURNAL` puts each
file back, the last first, and says what stayed. `lyn undo run JOURNAL PROGRAM` does that roll-back when PROGRAM fails. A step that
has no undo only runs when a person approved it, and that approval says it has no undo.

```
m/job
i/undo
f/main()>U/io,fs{
  j:="/tmp/lync/old/s1114/job"
  #undo.start(j){Err(e)>{print(e) exit(1)} Ok(s)>{s=s}}
  w:=undo.write(j,"/tmp/lync/old/s1114/ud/a.txt","new a")
  w=undo.write(j,"/tmp/lync/old/s1114/ud/b.txt","new b")
  ?undo.none(j,"send the invoice"){print("sent")}:{exit(2)}
  w=undo.write(j,"/tmp/lync/old/s1114/ud/no/such/dir/c.txt","c")
  k:=undo.done(j)
}
```

```
$ lyn /tmp/lync/old/s1114/job.lyn
undo: no undo: send the invoice: a person approves it before it runs (lyn undo approve /tmp/lync/old/s1114/job "send the invoice" --by NAME)
$ lyn undo back /tmp/lync/old/s1114/job
undone: write /tmp/lync/old/s1114/ud/b.txt: it was not there, and it is not now
undone: write /tmp/lync/old/s1114/ud/a.txt: it was not there, and it is not now
$ lyn undo approve /tmp/lync/old/s1114/job "send the invoice" --by Ana
approved "send the invoice" by Ana: it has no undo, and the approval says so
$ lyn /tmp/lync/old/s1114/job.lyn
sent
lyn: E_FS: write /tmp/lync/old/s1114/ud/no/such/dir/c.txt (in fn undo.write) at /tmp/lync/old/w1114/std/undo.lyn:38
  called from job.main at /tmp/lync/old/s1114/job.lyn:9
$ lyn undo back /tmp/lync/old/s1114/job
undone: write /tmp/lync/old/s1114/ud/no/such/dir/c.txt: it was not there, and it is not now
stayed: send the invoice (no undo; approved by Ana)
undone: write /tmp/lync/old/s1114/ud/b.txt: it was not there, and it is not now
undone: write /tmp/lync/old/s1114/ud/a.txt: it was not there, and it is not now
```

## The steps

| Step | What the journal keeps | Back |
|---|---|---|
| `undo.write(j, path, text)` | what the file had, its permissions, or that it was not there | the same text and permissions again, or no file |
| `undo.erase(j, path)` | what the file had, and its permissions | the file again |
| `undo.none(j, what)` | that it ran, and who approved it | `stayed: ..` |

`undo.start` refuses a journal with an action that did not end: `lyn undo back` first. `undo.done` empties it. `undo.back(j)` does in
a program what `lyn undo back` does. After each step of back the journal is rewritten, so a crash leaves the steps that are still
to undo, and the next `back` continues. `tests/cmd/undo_one.lyn` writes a journal with `rolling` and runs `back` again.

`lyn undo run JOURNAL PROGRAM [ARG..]` starts the journal, runs PROGRAM, and when it ends with a code other than 0 it puts the files
back. When PROGRAM is a `.lyn` file, this Lyn runs it.

## An action without its undo is marked in the approval

`undo.none(j, what)` gives false, and nothing is done, until `lyn undo approve JOURNAL WHAT --by NAME` (or `undo.approve`) wrote in
`JOURNAL/approved` a line with what, who, when and `no undo`. Who approves sees that it has none.

`lyn undo plan FILE` says, for each call of FILE that acts:

- `can be undone`: `undo.write` and `undo.erase`;
- `no undo`: `write_file`, `sys.unlink`, `sys.rename`.. do not keep what was there; `http_get`, `web.fetch`, `proc.run`, `sh_eval`,
  `sql_eval`.. send something that cannot be called back;
- `marked without undo`: `undo.none`.

## What it cannot undo

What went out of the computer (an e-mail, a payment, a request), what another program changed at the same time, and a file that
was written without `undo.write`. Back puts the text and the permissions of a file back, not its owner.

Test: `tests/cmd/undo_one.lyn`.
