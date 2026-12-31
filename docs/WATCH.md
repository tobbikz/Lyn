# What a server says of itself

Three things, each one with a name and a form that other programs read: a log, metrics and traces. `std/log.lyn` writes the lines, and [`std/serve.lyn`](SERVE.md) counts.

## A log: one line of JSON for each thing

```lyn
i/log

f/main()>U/io,fs{
  _b:=log.say(log.to(1),"started",[["port",8080],["db_password","hunter2"],["note","postgres://ana:hunter2@db/notes"]])
}
```
```json
{"time":"2026-12-31T07:33:05.163Z","what":"started","port":8080,"db_password":"***","note":"***"}
```

`log.to(2)` is where errors go. `log.file("a.log")` opens a file and writes at its end; only this user can read it. Each line is one write, so the lines of two processes do not mix.

### Secrets

A value is written as `"***"` when one of these is so, also when it is inside a list or a map:

- Its name has in it `password`, `passwd`, `passphrase`, `pwd`, `secret`, `token`, `authorization`, `cookie`, `apikey`, `credential`, `privatekey`, `sessionid`, `otp`, `cvv` or `cardnumber`. Capitals, `-` and `_` do not matter: `X-Api-Key` is one.
- It looks like a key: it begins as those of known services do, it is a private key, a `Bearer` or a `Basic`, or an address with a password in it.

A secret that looks like nothing in particular, under a name that says nothing, is written: `log.say(l,"a",[["x","hunter2"]])`. Give it a name that says what it is. The name of the event is not looked at either.

## A server

```lyn
i/log
i/serve

f/main()>U/io,fs,net{
  #serve.open(0){
    Ok(s)>{
      l:=log.to(2)
      _w:=serve.watch(s,l)
      _r:=[serve.on("GET","/notes/:id",|q|serve.json(200,log.span(l,serve.trace(q),"look for the note",||["a note"]))),
        serve.on("GET","/metrics",|_q|serve.text(200,serve.metrics(s)))]
      print("ready")
    }
    Err(e)>{print(e)}
  }
}
```
```text
ready
```

With `serve.watch(s,l)` each answer is a line:

```json
{"time":"2026-12-31T07:33:05.201Z","what":"span","trace":"0af7651916cd43dd8448eb211c80319c","name":"look for the note","ms":0,"ok":true}
{"time":"2026-12-31T07:33:05.201Z","what":"answer","trace":"0af7651916cd43dd8448eb211c80319c","method":"GET","route":"/notes/:id","status":200,"ms":0,"bytes":10}
```

It has the way of the route, `/notes/:id`, and not the address that came, that may have something secret in it. It never has the query, the headers or the body.

### Traces

`serve.trace(q)` is the number of the question. All the lines about it have the same one. When the client sends the header `traceparent` of [W3C Trace Context](https://www.w3.org/TR/trace-context/) it is that of the client, so what several servers wrote about one question can be put together. Without it, or when it is written wrong, the server makes one.

`log.span(l,trace,name,f)` gives what `f()` gives, and writes how many ms it took. An `Err` is said with `"ok":false` and without its reason, that may have anything in it.

### Metrics

`serve.metrics(s)` gives the text that Prometheus and others read:

| Name | What |
|---|---|
| `lyn_http_answers_total{status="200"}` | how many answers with each status |
| `lyn_http_answer_ms_bucket{le="5"}` | how many took at most 5 ms; also 1, 10, 50, 100, 500, 1000 and 5000 |
| `lyn_http_answer_ms_sum`, `lyn_http_answer_ms_count` | all their ms together, and how many they are |
| `lyn_http_body_bytes_total` | bytes of all the bodies |
| `lyn_http_connections` | connections that are open now |

They are counted also without `serve.watch`. Who gets to the server gets to a route: put `/metrics` where only yours do.

`tests/dogfood/watching.lyn` checks this page: it sends a password in the address, the query, a header, the body and a line that is no question, and looks for it in the log.
