# Configuration is checked like code (#976)

The compiler checks the program, but not the file that it reads when it starts; a bad file can stop everything. Here the form of a configuration is a record of the program, with rules on its fields. `lyn --check` checks the file against it before it is deployed, and the program checks it again when it reads it.

```
r/App{
  name:S /// 1..40
  port:I /// 1..65535
  mode:S /// fast|safe optional
  token:S /// 12..64 secret
  ratio:F /// 0..1 optional
}
/// @conf app.conf App
```

`TYPE` is `I`, `F`, `S` or `B`. `LOW..HIGH` limits a whole number, a float, or the letters of a text. `A|B|C` are the values that may be. A field is required unless it says `optional` or a default `=VALUE`. `secret` hides the value in errors. An unknown rule, a bad range, or a type that is not one of those four is an error with the file and the line of the record. `#775` and `#847` are not on main: the rules live on the record fields here.

The file has `NAME = VALUE` lines. `name: S`, commas, several fields on one line, and `.r/` are read. A rule written after one field of a line stays on that field.

## Before it goes out

`lyn --check PROGRAM` and `lyn conf PROGRAM` report each mistake with its file and line. A wrong file at `--check` is an error:

```
$ lyn conf app.lyn
app.conf:2: port is "99999": above 65535
app.conf:3: tokn is not known; the closest is token
app.conf:4: mode is "slow": not one of fast|safe
app.conf:6: token is [secret]: shorter than 12 letters
app.conf:7: name again; the first is on line 1
conf: 5 mistakes
$ lyn --check app.lyn
lyn: conf: app.conf:2: port is "99999": above 65535
lyn: conf: app.conf:3: tokn is not known; the closest is token
lyn: conf: app.conf:4: mode is "slow": not one of fast|safe
lyn: conf: app.conf:6: token is [secret]: shorter than 12 letters
lyn: conf: app.conf:7: name again; the first is on line 1
```

When `port` is not a number:

```
$ lyn conf app.lyn
app.conf:2: port is "eighty": not I
app.conf:3: token is [secret]: shorter than 12 letters
conf: 2 mistakes
```

A missing field names the conf file and the last real line of that file, or line 1 when the file is empty:

```
$ lyn conf app.lyn
app.conf:2: name is required and app.conf does not have it
app.conf:2: token is required and app.conf does not have it
conf: 2 mistakes
```

An empty file names line 1:

```
$ lyn conf app.lyn
app.conf:1: name is required and app.conf does not have it
app.conf:1: port is required and app.conf does not have it
app.conf:1: token is required and app.conf does not have it
conf: 3 mistakes
```

- A missing field names the conf file and the last real line of that file, or line 1 when the file is empty.
- A name that is not known gives the closest one that exists: the fewest letters to change, put or take.
- A secret is never shown: its value is `[secret]`. A line that looks like a value, as a base64 secret with `=`, is shown as `[value]`.
- A malformed `/// @conf` note is an error.

A good file at `--check` says `check ok`.

## When the program reads it: `std/conf.lyn`

```lyn
i/conf
f/main()>U/io,fs{
  c:=conf.load("app.lyn")
  serve(conf.int(c,"port"))
}
```

`conf.load` reads every `/// @conf` note and checks each file against its record. `conf.reload(prog, c)` reads again. When a new file is wrong while the program runs, the last good values stay in memory: the program writes the mistakes, says `kept the last good one`, rechecks those values, and goes on. Nothing is written beside the file. Without a last good one, the first time, it stops and says why. `conf.int`, `conf.float`, `conf.flag` and `conf.text` read a value. `tests/cmd/conf_one.lyn` changes the file under a running program, to a wrong one and then to a new good one.

Only `NAME = VALUE` files, one level: no sections, lists or JSON (#719).

Test: `tests/cmd/conf_one.lyn`.
