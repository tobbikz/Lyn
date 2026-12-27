# Configuration is checked like code (#976)

The compiler checks the program, but not the file that it reads when it starts; a bad file can stop everything. Here the form of a
configuration is a schema, the file is checked against it before it goes out, and the program checks it again each time it reads it.

## The schema

One field on each line: `NAME TYPE [LOW..HIGH] [A|B|C] [required] [secret]`. `TYPE` is `I`, `F`, `S` or `B`; `LOW..HIGH` limits a whole number,
or the letters of a text; `A|B|C` are the values that may be; `#` begins a note.

```
# the form of app.conf
name S 1..40 required
port I 1..65535 required
mode S fast|safe
token S 12..64 required secret
```

The file has `NAME = VALUE` lines.

## Before it goes out: `lyn conf SCHEMA FILE...`

Each mistake has its file and line, and it ends with 1:

```
$ lyn conf app.schema app.conf
app.conf:2: port is "99999": above 65535
app.conf:3: tokn is not known; the closest is token
app.conf:4: mode is "slow": not one of fast|safe
app.conf:5: ratio is not known; the closest is name
app.conf:6: token is [secret]: shorter than 12 letters
app.conf:7: name again; the first is on line 1
conf: 6 mistakes
$ lyn conf app.schema b.conf
b.conf:2: port is "eighty": not I
app.schema:5: token is required and b.conf does not have it
conf: 2 mistakes
```

- A missing field points at its line in the schema; a wrong type or a value out of its limits at its line in the file.
- A name that is not known gives the closest one that exists: the fewest letters to change, put or take.
- A secret is never shown: its value is `[secret]`. The value of a name that is not known is not shown either, because it can be a secret
  written with a mistake (`tokn`).

## When the program reads it: `std/conf.lyn`

```lyn
i/conf
f/main()>U/io,fs{
  c:=conf.load("app.schema","app.conf")
  serve(conf.value(c,"port"))
}
```

`conf.load` checks the file against the schema each time. A good file is kept beside it as `app.conf.good`. When a new file is wrong while the
program runs, the program does not stop: it writes the mistakes to its errors, says `kept the last good one, app.conf.good`, and goes on with those
values. Without a good one, the first time, it stops and says why. `tests/cmd/conf_one.lyn` changes the file under a running program, to a wrong one
and then to a new good one.

## What it does not do

- It does not run inside `lyn --check`: the schema is a file of its own, not a record of the program. #775 and #847 are types with rules.
- Only `NAME = VALUE` files, one level: no sections, lists or JSON (#719).
