# Configuration is checked like code (#976)

The compiler checks the program, but not the file that it reads when it starts; a bad file can stop everything. Here the form of a
configuration is a record of the program, with rules on its fields. `lyn --check` checks the file against it before it is deployed, and the program checks it again when it reads it.

```
r/App{
  name:S /// 1..40 required
  port:I /// 1..65535 required
  mode:S /// fast|safe
  token:S /// 12..64 required secret
}
/// conf app.conf App
```

`TYPE` is `I`, `F`, `S` or `B`; `LOW..HIGH` limits a whole number, or the letters of a text; `A|B|C` are the values that may be; `required` and `secret` are words of the rule.

The file has `NAME = VALUE` lines.

## Before it goes out

`lyn --check PROGRAM` and `lyn conf PROGRAM` report each mistake with its file and line. A wrong file at `--check` is an error:

```
$ lyn conf app.lyn
app.conf:2: port is "99999": above 65535
app.conf:3: tokn is not known; the closest is token
app.conf:4: mode is "slow": not one of fast|safe
app.conf:5: ratio is not known; the closest is name
app.conf:6: token is [secret]: shorter than 12 letters
app.conf:7: name again; the first is on line 1
conf: 6 mistakes
$ lyn --check app.lyn
lyn: conf: app.conf:2: port is "99999": above 65535
lyn: conf: app.conf:3: tokn is not known; the closest is token
lyn: conf: app.conf:4: mode is "slow": not one of fast|safe
lyn: conf: app.conf:5: ratio is not known; the closest is name
lyn: conf: app.conf:6: token is [secret]: shorter than 12 letters
lyn: conf: app.conf:7: name again; the first is on line 1
$ lyn conf b.lyn
b.conf:2: port is "eighty": not I
b.conf:3: token is [secret]: shorter than 12 letters
conf: 2 mistakes
```

- A missing field points at its line in the record; a wrong type or a value out of its limits at its line in the file.
- A name that is not known gives the closest one that exists: the fewest letters to change, put or take.
- A secret is never shown: its value is `[secret]`. The value of a name that is not known is not shown either, because it can be a secret
  written with a mistake (`tokn`).

A good file at `--check` says `check ok`.

## When the program reads it: `std/conf.lyn`

```lyn
i/conf
f/main()>U/io,fs{
  c:=conf.load("app.lyn")
  serve(conf.value(c,"port"))
}
```

`conf.load` checks the file against the record each time. A good file is kept beside it as `app.conf.good`. When a new file is wrong while the
program runs, the program does not stop: it writes the mistakes to its errors, says `kept the last good one, app.conf.good`, and goes on with those
values. Without a good one, the first time, it stops and says why. `tests/cmd/conf_one.lyn` changes the file under a running program, to a wrong one
and then to a new good one.

Only `NAME = VALUE` files, one level: no sections, lists or JSON (#719).

Test: `tests/cmd/conf_one.lyn`.
