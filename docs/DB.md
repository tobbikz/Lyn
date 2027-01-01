# Databases

`std/db.lyn` asks sqlite and PostgreSQL. The question is one thing and its values another, all the way: what is in a value is never read as SQL. And a question with text from outside in it is no program.

```lyn
i/db

f/main()>U/io,net{
  d:=db.sqlite(":memory:",1)
  _r:=db.ask(d,"create table notes(id integer primary key, title text)",[])
  #db.ask(d,"insert into notes(title) values(?),(?) returning id",["milk","it's '; drop table notes; --"]){Ok(rows)>{print(json_stringify(rows))} Err(e)>{print(e)}}
  #db.ask(d,"select title from notes where id>?",[1]){Ok(rows)>{%r~rows{print(map_or(r,"title",""))}} Err(e)>{print(e)}}
  #db.ask(d,"select * from other",[]){Ok(rows)>{print(len(rows))} Err(e)>{print(e)}}
  _a:=db.close(d)
}
```
```text
[{"id":1},{"id":2}]
it's '; drop table notes; --
no such table: other
```

`examples/api.lyn` is a whole API over HTTP that creates, reads, updates and deletes.

## Opening one

| | |
|---|---|
| `db.sqlite(file,most)` | A file, that is made when it is not there. It needs the program `sqlite3`, 3.37 or later, in this computer |
| `db.postgres(host,port,user,password,name,most)` | A server. Nothing else has to be here: Lyn speaks its protocol |

`most` is how many connections there may be at once. They are opened when they are needed and stay for the next question. When all of them are asking, the next task waits for its turn, in the order in which they came. It waits at most as long as an answer may take, and then it gets `Err("no connection was free in time")`. A connection comes back after each question, also when the question was wrong.

In a process that began as a copy of this one (`task.map`, `serve.run_cores`) the connections are opened again, as two processes that write in the same one would mix their questions.

While a question waits for its answer the other [tasks](TASKS.md) go on, so a [server](SERVE.md) answers others meanwhile. An answer may take 30 seconds; `db.patience(d,ms)` changes it.

## Asking

`db.ask(d,question,values)` gives `Ok` of the rows, or `Err` of what the database said.

- The marks are `?` for sqlite, one for each value, and `$1`, `$2` for PostgreSQL.
- A value is `I`, `F`, `B`, `S` or `None`, that is NULL. sqlite has no `B`: it gets 1 or 0.
- A row is a map: `map_or(row,"title","")`. NULL is `None`. From PostgreSQL a `numeric`, a date and whatever else is no number, no `B` and no JSON come as text.
- What comes back is from outside too: in a page it needs `verify.html_text`.

The question has to be a `V[S,sql]`. A text of the program is one:

```lyn
i/db

f/main()>U/io,net{
  d:=db.sqlite("notes.db",1)
  name:=taint("x' or '1'='1")
  print(db.ask(d,str_join(["select * from notes where title='",name,"'"],""),[]))
}
```
```text
lyn: E340: `ask` takes a question of SQL, and here it gets what `taint` brings from outside in _.main at example.lyn:5: a function that looks at it first, and whose head says >V[S,sql], can let it in (in fn _.main) at example.lyn:6
```

A name of a column cannot go apart. `verify.one_sql(["id","title"],what)` takes one of a list, and `verify.sql` puts it in its place ([VERIFY.md](VERIFY.md)).

## More rows than fit in memory

`db.each(d,question,values,f)` gives each row to `f` as it comes, and does not keep them. When `f` gives false no more are read. It gives how many rows `f` saw.

```lyn
i/db

f/main()>U/io,net{
  d:=db.sqlite(":memory:",1)
  many:="with recursive x(n) as (select 1 union all select n+1 from x where n<?) select n from x"
  #db.each(d,many,[1000000],|row|{
    print(map_or(row,"n",0))
    ^map_or(row,"n",0)<3
  }){Ok(n)>{print(str_concat(str_int(n)," rows were seen"))} Err(e)>{print(e)}}
  _a:=db.close(d)
}
```
```text
1
2
3
3 rows were seen
```

Who stops before the end closes that connection, and the next question opens another one. The connection is busy until the last row: a question inside `f` needs one more in `most`.

## All of them, or none

`db.all(d,[[question,values],[question,values]])` does several as one transaction, and gives the rows of each one. At the first mistake nothing of them stays. `begin` and `commit` in `db.ask` are refused: another task could ask in the middle.

## What it is like

2,000 questions, one after another, as `LYN_TEST_DB=.. lyn tests/dogfood/databases.lyn speed` prints them: 100 ms with sqlite and 120 ms with PostgreSQL 16, both on the same computer. `sql_ask`, that starts `sqlite3` for each one, took 3,207 ms.

## What it does not do

- TLS to PostgreSQL. The password is proved with SCRAM-SHA-256 and never goes on the wire, and a server that wants to see it is refused; but the questions and the rows go as they are. For a server in another computer use a tunnel.
- Bytes that are no text: `bytea` comes as PostgreSQL writes it, `\x..`, and a blob of sqlite with a zero is cut there.
- After an answer that was too late that connection is opened again: a temporary table or a `pragma` of before is not there.

`tests/dogfood/databases.lyn` checks this page, with 20 texts that would do harm, and `tests/dogfood/api.lyn` the example. With `LYN_TEST_DB=HOST:PORT:USER:PASSWORD:NAME` the first one asks a real PostgreSQL too.
