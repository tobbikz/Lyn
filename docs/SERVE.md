# A server of HTTP

`std/serve.lyn` answers HTTP/1.1. A connection with a question is a [task](TASKS.md), and one that asks nothing is 4 bytes, so one process [holds thousands of them](#many-connections). All that a client says is `Tn`: it does not get to a file, SQL, a command or a page before a [verifier](VERIFY.md) looked at it.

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

There is no TLS server here yet. Until there is one, a server that others see goes behind a proxy that has it:

1. The server listens on `127.0.0.1` with `serve.open(port)`, so that nobody gets to it by another way.
2. The proxy, in the same computer, has the certificate, listens on 443 and sends each question to that port.
3. For [events](#events) the proxy must not keep what comes until it is whole. In nginx that is `proxy_buffering off;`, and `proxy_read_timeout` longer than the longest wait between two of them.

What the proxy says about the client, as `X-Forwarded-For`, is a header like any other: a client can write it too.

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
| `json_read(q.body,Note)` | the body as a record, or what is wrong with it ([JSON.md](JSON.md)). Its fields are `Tn` too |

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

### Events

An answer that goes on, and says something each time that there is something to say: what a model of language writes, or how far some work is. The browser reads it with `EventSource`.

```lyn
i/serve

f/main()>U/io,net{
  routes:=[serve.on("GET","/ticks",|_q|serve.events(|out|{
    n:=0
    @serve.event(out,"tick",str_int(n)){
      n=n+1
      sleep_ms(5)
    }
  }))]
  print(serve.heard(serve.call(routes,"GET","/ticks",[],""),2))
}
```
```text
event: tick
data: 0

event: tick
data: 1


```

`serve.event` gives false when nobody hears it any more, or when the server has to end: then the function has to come back. One that waits long between two events asks `serve.still(out)` now and then, that also keeps the connection awake. The other tasks go on meanwhile.

This goes from the server to the client. WebSocket, that goes in both ways, is a later step.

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

## A test of the routes

`serve.call(routes,method,path,headers,body)` gives the `Reply` that a client would get, without a server, a port or a connection:

```lyn
i/serve

f/main()>U/io{
  routes:=[serve.on("POST","/notes/:id",|q|serve.json(201,[serve.part(q,"id"),serve.query(q,"sort"),q.body]))]
  r:=serve.call(routes,"POST","/notes/7?sort=title",["Accept: */*"],"milk")
  print(str_join([str_int(r.status),r.body]," "))
  print(serve.call(routes,"GET","/notes/7",[],"").status)
}
```
```text
201 ["7","title","milk"]
405
```

`serve.heard(reply,most)` gives the events of a reply, at most so many. What is of HTTP itself, as a question that is written wrong, needs a server.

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
| 1 | 126,582 |
| 100 | 121,212 |
| 1,000 | 99,009 |

A question is read where it came, with no text for each line, and the answer is written at one place. What is kept of a question is its address and its headers.

### Beside others

`lyn tests/dogfood/web_speed.lyn 100 9 40000` asks each server the same, `GET /hi/ana` for `hello ana`, in turns. Each one is a process apart, with the clients in another one. It takes the rivals that there are in the computer, with what each one has of its own, and says their version. Where Lyn loses, it says so. In a computer with 2 cores, an Intel Xeon of 2.30 GHz:

```text
100 clients, the middle one of 9 rounds of 40000 answers
lyn 0.4.1: 175438 answers a second, p50 0.518 ms, p99 1.045 ms, 5.750 ms of CPU for 1,000 answers, 11348 kB
lyn 0.4.1, a process for each core: 141843 answers a second, p50 0.513 ms, p99 3.971 ms, 7.000 ms of CPU for 1,000 answers, 27520 kB
Rival: node, v22.24.0: 95465 answers a second, p50 0.918 ms, p99 2.574 ms, 10.500 ms of CPU for 1,000 answers, 66428 kB
Rival: go, go1.27.5 linux/amd64: 102564 answers a second, p50 0.634 ms, p99 5.586 ms, 10.000 ms of CPU for 1,000 answers, 15220 kB
Rival: python3, Python 3.13.18: 13545 answers a second, p50 4.333 ms, p99 25.312 ms, 75.500 ms of CPU for 1,000 answers, 21692 kB
Lyn loses in nothing of this
```

`lyn tests/dogfood/web_speed.lyn 1000 5 50000`:

```text
1000 clients, the middle one of 5 rounds of 50000 answers
lyn 0.4.1: 131233 answers a second, p50 6.845 ms, p99 10.524 ms, 7.200 ms of CPU for 1,000 answers, 11636 kB
lyn 0.4.1, a process for each core: 119047 answers a second, p50 7.557 ms, p99 13.785 ms, 8.000 ms of CPU for 1,000 answers, 28860 kB
Rival: node, v22.24.0: 85616 answers a second, p50 9.298 ms, p99 25.175 ms, 11.600 ms of CPU for 1,000 answers, 97628 kB
Rival: go, go1.27.5 linux/amd64: 92936 answers a second, p50 9.159 ms, p99 22.896 ms, 11.800 ms of CPU for 1,000 answers, 41936 kB
Rival: python3, Python 3.13.18: 13123 answers a second, p50 1.619 ms, p99 1835.367 ms, 78.400 ms of CPU for 1,000 answers, 20044 kB
Rival: Lyn loses to python3 in p50
```

`lyn tests/dogfood/web_speed.lyn 10000 5 50000`:

```text
10000 clients, the middle one of 5 rounds of 50000 answers
lyn 0.4.1: 66401 answers a second, p50 86.697 ms, p99 98.198 ms, 12.400 ms of CPU for 1,000 answers, 12336 kB
lyn 0.4.1, a process for each core: 61425 answers a second, p50 97.615 ms, p99 108.213 ms, 13.800 ms of CPU for 1,000 answers, 29316 kB
Rival: node, v22.24.0: 42301 answers a second, p50 141.380 ms, p99 231.542 ms, 22.800 ms of CPU for 1,000 answers, 159444 kB
Rival: go, go1.27.5 linux/amd64: 54112 answers a second, p50 127.032 ms, p99 151.369 ms, 18.200 ms of CPU for 1,000 answers, 289524 kB
Rival: python3, Python 3.13.18: 8034 answers a second, p50 0.396 ms, p99 3205.430 ms, 129.600 ms of CPU for 1,000 answers, 23528 kB
Rival: Lyn loses to python3 in p50
```

`lyn tests/dogfood/web_speed.lyn 1 9 60000`. With one client nearly all the time is of the system, and who answers more changes from one run to the next:

```text
1 clients, the middle one of 9 rounds of 60000 answers
lyn 0.4.1: 26431 answers a second, p50 0.034 ms, p99 0.063 ms, 20.500 ms of CPU for 1,000 answers, 10460 kB
lyn 0.4.1, a process for each core: 26258 answers a second, p50 0.034 ms, p99 0.064 ms, 20.833 ms of CPU for 1,000 answers, 26088 kB
Rival: node, v22.24.0: 25850 answers a second, p50 0.036 ms, p99 0.070 ms, 26.000 ms of CPU for 1,000 answers, 61556 kB
Rival: go, go1.27.5 linux/amd64: 26737 answers a second, p50 0.035 ms, p99 0.091 ms, 29.166 ms of CPU for 1,000 answers, 13920 kB
Rival: python3, Python 3.13.18: 13020 answers a second, p50 0.072 ms, p99 0.108 ms, 59.000 ms of CPU for 1,000 answers, 18324 kB
Rival: Lyn loses to go in answers a second
```

- Go uses all the cores, and Lyn and node one. The clients are on one core, and the faster a server is the more they are what is measured.
- p50 is with all the clients asking all the time.
- Rival: python3 has a thread for each connection and answers a few of them again and again while the others wait: its p99 says it.
- The answer is small on purpose: it measures the server, and not the work of a route.
- The clients take one of the two cores, so a second process of the server has little room there. [More than one core](#more-than-one-core) has answers that take work.
- CPU and memory are those of all the processes of a server. Pages that two of them share are counted in both.

## Many connections

One that asked nothing, or that has its answer and did not ask again, has no task, no stack and no reader. The `epoll` of the system has it, and here there are 4 bytes that say since when. When something comes a task begins, and it ends with the answer. `lyn --aot tests/dogfood/idle_connections.lyn -o idle`, and then `./idle 10`, `./idle 1000` and `./idle 10000`, two seconds after the last question:

```text
10 connections: 2656 kB, its own 484, before them 236, the most 5188
1000 connections: 2824 kB, its own 652, before them 252, the most 11224
10000 connections: 3220 kB, its own 724, before them 260, the most 11936
```

- The first number is all that the server has in memory (`VmRSS`). Its own (`RssAnon`) is without the pages of its file, that the system may take away at any time. The most is while all of them asked at once.
- With `lyn FILE` in the place of `--aot` the program that is read and compiled is there too: 4800 kB with 10,000, and 4228 of its own before the first one.
- Before this (#626) those 10,000 were 203,436 kB with `lyn FILE`, and 20 MB more of tables of the system.
- The system has its own part of each connection, some 5 KB in Linux, that is not of the process, and that no server avoids.
- So that who asks all the time does not pay for that, up to 112 connections wait for their next question with their task, for a second. When more than that ask at once, nobody does, and all have the same turn.
- One or two seconds after the last question [`mem_rest`](MEMORY.md#a-program-that-waits) gives back what the busy ones needed.
- A question that came by half has its task until the rest comes or `whole` ends: 10,000 of them at once were 100 MB, and 222 before. In Windows, that has no `epoll`, each connection has its task.

## More than one core

`serve.run` is one process, that uses one core. `serve.run_cores(s,n,begin)` is `n` of them at the same place, 0 for one of each core:

```lyn
i/db
i/serve

f/main()>U/io,fs,net{
  #serve.open(0){
    Ok(s)>{
      _l:=serve.limit(s,"most",20000)
      begin:=||{
        d:=db.sqlite("notes.db",2)
        ^[serve.on("GET","/",|_q|{
          #db.ask(d,"select count(*) as n from notes",[]){
            Ok(rows)>{^serve.json(200,rows)}
            Err(_)>{^serve.text(503,"the database does not answer")}
          }
        })]
      }
      ?len(begin())==1{print("ready: serve.run_cores(s,0,begin) answers until it ends")}
    }
    Err(e)>{print(e)}
  }
}
```
```text
ready: serve.run_cores(s,0,begin) answers until it ends
```

- `begin()` is called in each process, and gives its routes. What it opens is of that process. A database of `std/db.lyn` that was open before is opened again by each one; `":memory:"` is only in the process that made it, and the others get an `Err`.
- What a route keeps in memory is of its process, and the next question of the same client on another connection may go to another one. What has to be for all goes to a database.
- The first process answers nobody. It begins the others, and when one dies, as by a mistake of the program, it says so and begins another one: at once, or after up to 5 seconds when it dies again and again. The questions that one had are lost, and the ones of the others are not. One that ends before it has its routes ends the server.
- `serve.stop`, SIGTERM and SIGINT end all of them: nobody new comes in, who was asked answers, and who takes longer than `stop` is killed. When the first one is killed the others end too, in order.
- `serve.metrics` and what `run_cores` gives count all the processes. `most` is for all of them together. Another `serve.limit` has to be said before `run_cores`; one that a route says is for its process.
- In Windows, where no process begins as a copy of another one, it is one process.

`lyn tests/dogfood/cores_speed.lyn 5`, with answers that take 0.4 ms of work:

```text
2 cores: one process 2439 answers a second, one for each core 4324
```

10,000 connections that ask nothing, in two processes of `--aot`: 4,902 in one and 5,118 in the other, and 1.5 MB of their own in all three.

## One file for a server

`examples/uses/service.lyn` is a service as it goes to a server: its settings come from the environment, `/health` says whether the database answers, each answer is a line of the log, and it ends in order.

```bash
lyn --aot examples/uses/service.lyn -o service
PORT=8080 DATA=/var/lib/notes.db LOG=/var/log/notes.log CORES=4 ./service
```

`service` is one file, and needs nothing of Lyn in the other computer. This one needs the program `sqlite3`. `tests/dogfood/service.lyn` makes it, asks it, and ends it with a question that came by half.

## The common attacks

`tests/dogfood/web_attacks.lyn` sends each one to a server that runs, and looks that the program that forgets its verifier is no program:

| Attack | What stops it |
|---|---|
| SQL in a value, or in the name of a column | values go apart (`db.ask`), and `verify.one_sql` |
| A path that leaves the folder: `..`, `%2e%2e%2f`, `/etc/passwd`, a link | `verify.below_links` |
| An end of line in a header, or a question that says twice how long it is | `serve.with` sends a 500, and the server a 400 |
| A question to an address of this network, as `169.254.169.254` | `verify.web_address`, `net.dial_out`, and `web.save`, that does not follow a server of the internet to one of them |
| A tag in a text | `verify.page` writes each text as a text |

## What it does not do

- TLS, HTTP/2 and WebSocket.
- Bodies with a zero byte, as a picture has: texts of Lyn end there. The client gets a 415.

What it writes about itself, a log, metrics and traces, is in [WATCH.md](WATCH.md).

`tests/dogfood/http_server.lyn` checks this page: routes, connections that stay, sizes, times, 23 wrong questions, one cut at each place, 400 with letters changed, the end, and where it listens. `api_call.lyn` checks the routes without a server, `server_events.lyn` the events, and `idle_connections.lyn` those that ask nothing.
