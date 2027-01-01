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

`lyn tests/dogfood/web_speed.lyn 100 7 40000` asks each server the same, `GET /hi/ana` for `hello ana`, in turns. Each one is a process apart, with the clients in another one. It takes the rivals that there are in the computer, with what each one has of its own, and says their version. cargo brings those of Rust. Where Lyn loses, it says so. In a computer with 2 cores, an Intel Xeon of 2.30 GHz:

```text
100 clients, the middle one of 7 rounds of 40000 answers
lyn 0.4.1: 126984 answers a second, p50 0.714 ms, p99 1.684 ms, 7.750 ms of CPU for 1,000 answers, 11360 kB
lyn 0.4.1, a process for each core: 114285 answers a second, p50 0.515 ms, p99 4.640 ms, 8.250 ms of CPU for 1,000 answers, 27416 kB
Rival: node, v22.24.0: 62992 answers a second, p50 1.453 ms, p99 3.540 ms, 15.750 ms of CPU for 1,000 answers, 66412 kB
Rival: go, go1.27.5 linux/amd64: 79051 answers a second, p50 0.801 ms, p99 6.345 ms, 13.250 ms of CPU for 1,000 answers, 14912 kB
Rival: nginx, nginx/1.24.0 (Ubuntu): 121580 answers a second, p50 0.800 ms, p99 3.236 ms, 5.000 ms of CPU for 1,000 answers, 23744 kB
Rival: hyper 1.13.1, rustc 1.97.0 (2d8144b78 2026-07-07): 142348 answers a second, p50 0.690 ms, p99 0.866 ms, 5.000 ms of CPU for 1,000 answers, 5156 kB
Rival: axum 0.8.9, rustc 1.97.0 (2d8144b78 2026-07-07): 154440 answers a second, p50 0.623 ms, p99 1.210 ms, 5.500 ms of CPU for 1,000 answers, 5704 kB
Rival: python3, Python 3.13.18: 11644 answers a second, p50 5.078 ms, p99 29.199 ms, 88.250 ms of CPU for 1,000 answers, 21760 kB
Rival: Lyn loses to nginx in CPU
Rival: Lyn loses to hyper 1.13.1 in answers a second
Rival: Lyn loses to hyper 1.13.1 in p50
Rival: Lyn loses to hyper 1.13.1 in p99
Rival: Lyn loses to hyper 1.13.1 in CPU
Rival: Lyn loses to hyper 1.13.1 in memory
Rival: Lyn loses to axum 0.8.9 in answers a second
Rival: Lyn loses to axum 0.8.9 in p50
Rival: Lyn loses to axum 0.8.9 in p99
Rival: Lyn loses to axum 0.8.9 in CPU
Rival: Lyn loses to axum 0.8.9 in memory
```

`lyn tests/dogfood/web_speed.lyn 1000 5 50000`:

```text
1000 clients, the middle one of 5 rounds of 50000 answers
lyn 0.4.1: 67024 answers a second, p50 13.964 ms, p99 18.761 ms, 13.200 ms of CPU for 1,000 answers, 11776 kB
lyn 0.4.1, a process for each core: 72254 answers a second, p50 12.680 ms, p99 19.046 ms, 13.800 ms of CPU for 1,000 answers, 29044 kB
Rival: node, v22.24.0: 39968 answers a second, p50 19.477 ms, p99 35.371 ms, 25.000 ms of CPU for 1,000 answers, 98200 kB
Rival: go, go1.27.5 linux/amd64: 45913 answers a second, p50 19.460 ms, p99 43.079 ms, 23.600 ms of CPU for 1,000 answers, 41436 kB
Rival: nginx, nginx/1.24.0 (Ubuntu): 43478 answers a second, p50 21.996 ms, p99 28.274 ms, 11.200 ms of CPU for 1,000 answers, 24540 kB
Rival: hyper 1.13.1, rustc 1.97.0 (2d8144b78 2026-07-07): 45207 answers a second, p50 15.900 ms, p99 23.859 ms, 11.600 ms of CPU for 1,000 answers, 20036 kB
Rival: axum 0.8.9, rustc 1.97.0 (2d8144b78 2026-07-07): 45998 answers a second, p50 10.531 ms, p99 16.420 ms, 11.800 ms of CPU for 1,000 answers, 22728 kB
Rival: python3, Python 3.13.18: 11510 answers a second, p50 1.789 ms, p99 2129.879 ms, 89.400 ms of CPU for 1,000 answers, 20080 kB
Rival: Lyn loses to nginx in CPU
Rival: Lyn loses to hyper 1.13.1 in CPU
Rival: Lyn loses to axum 0.8.9 in p50
Rival: Lyn loses to axum 0.8.9 in p99
Rival: Lyn loses to axum 0.8.9 in CPU
Rival: Lyn loses to python3 in p50
```

`lyn tests/dogfood/web_speed.lyn 10000 3 50000`:

```text
10000 clients, the middle one of 3 rounds of 50000 answers
lyn 0.4.1: 44642 answers a second, p50 126.162 ms, p99 155.029 ms, 16.600 ms of CPU for 1,000 answers, 12360 kB
lyn 0.4.1, a process for each core: 43516 answers a second, p50 151.168 ms, p99 172.998 ms, 19.000 ms of CPU for 1,000 answers, 29316 kB
Rival: node, v22.24.0: 30581 answers a second, p50 213.410 ms, p99 300.693 ms, 31.400 ms of CPU for 1,000 answers, 157800 kB
Rival: go, go1.27.5 linux/amd64: 33244 answers a second, p50 212.674 ms, p99 243.613 ms, 29.000 ms of CPU for 1,000 answers, 288920 kB
Rival: nginx, nginx/1.24.0 (Ubuntu): 32030 answers a second, p50 217.572 ms, p99 231.869 ms, 13.800 ms of CPU for 1,000 answers, 29288 kB
Rival: hyper 1.13.1, rustc 1.97.0 (2d8144b78 2026-07-07): 35285 answers a second, p50 113.143 ms, p99 170.660 ms, 16.400 ms of CPU for 1,000 answers, 134724 kB
Rival: axum 0.8.9, rustc 1.97.0 (2d8144b78 2026-07-07): 34989 answers a second, p50 104.360 ms, p99 148.112 ms, 17.400 ms of CPU for 1,000 answers, 166820 kB
Rival: python3, Python 3.13.18: 7204 answers a second, p50 0.465 ms, p99 5405.904 ms, 142.400 ms of CPU for 1,000 answers, 29508 kB
Rival: Lyn loses to nginx in CPU
Rival: Lyn loses to hyper 1.13.1 in p50
Rival: Lyn loses to hyper 1.13.1 in CPU
Rival: Lyn loses to axum 0.8.9 in p50
Rival: Lyn loses to axum 0.8.9 in p99
Rival: Lyn loses to python3 in p50
```

`lyn tests/dogfood/web_speed.lyn 1 5 30000`. With one client nearly all the time is of the system, and who answers more changes from one run to the next:

```text
1 clients, the middle one of 5 rounds of 30000 answers
lyn 0.4.1: 24834 answers a second, p50 0.036 ms, p99 0.067 ms, 22.666 ms of CPU for 1,000 answers, 10480 kB
lyn 0.4.1, a process for each core: 24772 answers a second, p50 0.036 ms, p99 0.067 ms, 22.666 ms of CPU for 1,000 answers, 26084 kB
Rival: node, v22.24.0: 23255 answers a second, p50 0.040 ms, p99 0.084 ms, 31.666 ms of CPU for 1,000 answers, 61524 kB
Rival: go, go1.27.5 linux/amd64: 24979 answers a second, p50 0.034 ms, p99 0.100 ms, 30.666 ms of CPU for 1,000 answers, 13856 kB
Rival: nginx, nginx/1.24.0 (Ubuntu): 25706 answers a second, p50 0.035 ms, p99 0.064 ms, 18.666 ms of CPU for 1,000 answers, 23804 kB
Rival: hyper 1.13.1, rustc 1.97.0 (2d8144b78 2026-07-07): 27472 answers a second, p50 0.033 ms, p99 0.061 ms, 17.333 ms of CPU for 1,000 answers, 3148 kB
Rival: axum 0.8.9, rustc 1.97.0 (2d8144b78 2026-07-07): 25839 answers a second, p50 0.035 ms, p99 0.064 ms, 19.333 ms of CPU for 1,000 answers, 3332 kB
Rival: python3, Python 3.13.18: 11881 answers a second, p50 0.079 ms, p99 0.115 ms, 65.666 ms of CPU for 1,000 answers, 18624 kB
Rival: Lyn loses to go in answers a second
Rival: Lyn loses to go in p50
Rival: Lyn loses to nginx in answers a second
Rival: Lyn loses to nginx in p50
Rival: Lyn loses to nginx in p99
Rival: Lyn loses to nginx in CPU
Rival: Lyn loses to hyper 1.13.1 in answers a second
Rival: Lyn loses to hyper 1.13.1 in p50
Rival: Lyn loses to hyper 1.13.1 in p99
Rival: Lyn loses to hyper 1.13.1 in CPU
Rival: Lyn loses to hyper 1.13.1 in memory
Rival: Lyn loses to axum 0.8.9 in answers a second
Rival: Lyn loses to axum 0.8.9 in p50
Rival: Lyn loses to axum 0.8.9 in p99
Rival: Lyn loses to axum 0.8.9 in CPU
Rival: Lyn loses to axum 0.8.9 in memory
```

- Rival: nginx, hyper and axum take less CPU for an answer than Lyn, in all of them. Lyn takes less than go and node. These clients are slower than those three servers, so the CPU says more of them than the answers a second: with faster clients they are ahead there too.
- With 10,000 clients one process of Lyn has the least memory of all. With 100, those of Rust have half of it.
- Rival: go, nginx, hyper and axum use all the cores, and Lyn and node one, but where it says a process for each core. The clients are on one core, and the faster a server is the more they are what is measured.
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
- Bodies with a zero byte, as a picture has: texts of Lyn end there. The client gets a 415. To give such a file, `serve.file(kind,path)` sends it as it is.

What it writes about itself, a log, metrics and traces, is in [WATCH.md](WATCH.md).

`tests/dogfood/http_server.lyn` checks this page: routes, connections that stay, sizes, times, 23 wrong questions, one cut at each place, 400 with letters changed, the end, and where it listens. `api_call.lyn` checks the routes without a server, `server_events.lyn` the events, and `idle_connections.lyn` those that ask nothing.
