# A server of HTTP

`std/serve.lyn` answers HTTP/1.1. Each connection is a [task](TASKS.md), so one process holds thousands of them. All that a client says is `Tn`: it does not get to a file, SQL, a command or a page before a [verifier](VERIFY.md) looked at it.

```lyn
i/serve
i/task
i/verify
i/web

f/main()>U/io,fs,net{
  #serve.open(0){
    Ok(s)>{
      at:=str_join(["http://127.0.0.1:",str_int(serve.port(s))],"")
      r:=task.all([||serve.run(s,[
        serve.on("GET","/",|q|serve.text(200,"it works")),
        serve.on("GET","/hi/:name",|q|serve.html(200,verify.html("<h1>Hi, {}</h1>",[verify.html_text(serve.part(q,"name"))]))),
        serve.on("POST","/length",|q|serve.json(200,["length",str_len(q.body)]))]),||{
        #web.fetch("GET",str_concat(at,"/"),[],"",2000){Ok(p)>{print(p.body)} Err(e)>{print(e)}}
        #web.fetch("GET",str_concat(at,"/hi/%3Cb%3EAna"),[],"",2000){Ok(p)>{print(p.body)} Err(e)>{print(e)}}
        #web.fetch("POST",str_concat(at,"/length"),[],"four",2000){Ok(p)>{print(p.body)} Err(e)>{print(e)}}
        ^serve.stop(s)
      }])
      #r{Ok(_)>{} Err(e)>{print(e)}}
    }
    Err(e)>{print(e)}
  }
}
```
```text
it works
<h1>Hi, &lt;b&gt;Ana</h1>
["length",4]
```

That one asks itself and ends. One that stays is `serve.open(8080)`, and then `serve.run(s,[..])` alone.

## Who can get to it

- `serve.open(port)` listens on `127.0.0.1`: only programs of this computer.
- `serve.open_on("0.0.0.0",port)` is for whoever gets to this computer. It is another function so that nobody does it without saying it. `"::"` is that with IPv6, and the address of one network card is for that network.
- Port 0 is any free one, and `serve.port(s)` says which.

There is no TLS here. A server that others see goes behind something that has it.

## Routes

`serve.on(method,way,f)`, and the first that is right answers.

| Way | Right for |
|---|---|
| `"/notes"` | that path |
| `"/notes/:id"` | one text between two `/`, that is not empty. `serve.part(q,"id")` has it, with each `%41` as its letter |
| `"/files/*rest"` | all that comes after, also with more `/` in it |

A `HEAD` goes to the `GET` of the same way, without the body. No way is right: 404. One is, for another method: 405, with the methods in `Allow`.

## What was asked

The function gets an `Asked`. Each of these is `Tn[S]`:

| | |
|---|---|
| `q.method` `q.path` `q.query` `q.body` | as they came |
| `serve.part(q,name)` | a part of the way |
| `serve.query(q,name)` | a value after the `?` |
| `serve.form(q,name)` | a value of a form in the body |
| `serve.head(q,name)` | a header, its name in any letters |

What is not there is `""`. `--check` stops a program that takes one of them to a place that hurts:

```lyn
i/serve

f/main()>U/io,fs,net{
  #serve.open(8080){
    Ok(s)>{print(serve.run(s,[serve.on("POST","/save/:name",|q|{
      write_file(serve.part(q,"name"),q.body)
      ^serve.text(200,"saved")
    })]))}
    Err(e)>{print(e)}
  }
}
```
```text
lyn: E340: `write_file` takes a path, and here it gets the head of the function says so: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn _.main) at example.lyn:6
```

With `verify.below("/srv/notes",serve.part(q,"name"))` it goes, and a name such as `../../etc/passwd` gives `""`.

## What goes back

- `serve.text(status,body)`, `serve.json(status,value)`, and `serve.html(status,page)`, whose page has to be a `V[S,html]`.
- `serve.with(reply,"Cache-Control: no-store")` is the same reply with one line more. A line end in it is refused.
- A function may give an `Err` too: the client gets a 500 that says nothing, and the reason goes to the errors of the server.

A mistake of the program, as a division by zero, ends the whole server and not one answer: tasks work like that ([TASKS.md](TASKS.md)).

## Limits

`serve.limit(s,name,n)` changes one.

| Name | What | At first | When it is over |
|---|---|---|---|
| `body` | bytes of a body | 1 MB | 413 |
| `head` | bytes of the lines before it | 64 KB | 431 |
| `idle` | ms of a connection that asks nothing | 15,000 | it is closed |
| `whole` | ms from the first letter of a question to its last one, however it comes; and for a client that does not take its answer, each wait | 30,000 | 408, or it is closed |
| `most` | connections at once | 10,000 | the next ones wait to be accepted |
| `stop` | ms for the answers that are not ready when the server ends | 10,000 | they are cut |

A question that can be read in two ways is refused with 400: two lengths, a length and pieces, a blank before the `:`, a line that goes on in the next one, no `Host` or two. Who sits between the client and us could read it in the other way.

## The end

`serve.stop(s)`, from a route or from any task. In Linux also `SIGTERM` and Ctrl-C; a second one ends the program at once.

1. Nobody more is accepted.
2. The connections that ask nothing are closed.
3. Those that were asked answer, with `Connection: close`.
4. `serve.run` comes back, and says how many answers went.

`examples/api.lyn` is a whole API with a [database](DB.md): it creates, reads, updates and deletes.

## How fast

`lyn tests/bench/serve.lyn 1 100 1000`, with the server and its clients in one program, on one core:

| Clients | Answers a second |
|---|---|
| 1 | 61,349 |
| 100 | 55,710 |
| 1,000 | 42,918 |

It is the middle one of five runs.

## What it does not do

- TLS and HTTP/2.
- Bodies with a zero byte, as a picture has: texts of Lyn end there. The client gets a 415.
- More than one core.

`tests/dogfood/http_server.lyn` checks this page: routes, connections that stay, sizes, times, 23 wrong questions, one cut at each place, 400 with letters changed, the end, and where it listens.
