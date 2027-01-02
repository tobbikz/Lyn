# Tasks

`std/task.lyn` runs several things at once in one program. The owner approved this design on 2026-12-30 ([#711](https://github.com/tobbikz/Lyn/issues/711)), and [#782](https://github.com/tobbikz/Lyn/issues/782) made it. `task.cores`, below, is not made yet.

Several things at once in one program: ask two servers together, give up after a second, stop the rest when one fails.

## In short

- A task is a function that runs beside others. It begins inside a block, and the block does not end before all of its tasks have ended. No task is left behind.
- One task runs at a time. Another one gets its turn only where the first one waits: for the network, for a program, for the clock. Between two waits nobody else changes anything.
- All the tasks use one heap and one collector. They share values without copies and without locks, because a value of Lyn does not change.
- When a task fails, the block cancels the others, waits for them, and gives the failure back as an `Err`.
- No new syntax. A task is a closure, and the blocks are functions of `std/task.lyn`.

## The functions

| Function | What it does | What it gives |
|---|---|---|
| `task.all(fs)` | runs all of them | `Ok` of the list of what they gave, in the order of `fs`, or the first failure |
| `task.each(xs,most,f)` | `f(x)` for each `x`, at most `most` at a time | the same as `all` |
| `task.race(fs)` | runs all of them until one gives a value, and cancels the rest | that value, or an `Err` when all of them failed |
| `task.within(ms,f)` | runs `f`, and cancels it after `ms` milliseconds | what `f` gave, or `Err("no time left")` |
| `task.group(f)` | calls `f(g)`: a block where `f` starts tasks one by one | what `f` gave, or the first failure |
| `task.start(g,f)` | starts a task in the block `g` | the task |
| `task.value(t)` | waits for the task `t` | `Ok` of what it gave, or its failure |
| `task.cancelled()` | does not wait | `true` when this task was cancelled |
| `task.rest()` | gives a turn to the others | nothing |

A task fails when it gives an `Err`. A task that gives anything else has a value, and an `Ok(v)` counts as `v`. The reason of an `Err` is a text.

## Two at once

```lyn
m/two
i/task
f/price(shop:S)>Result[I,S]/io{
  sleep_ms(20)
  ^Ok(str_len(shop)*10)
}
f/main()>U/io{
  #task.all([||price("north"),||price("sea")]){
    Ok(ps)>{print(ps)}
    Err(e)>{print(e)}
  }
}
```
```text
[50, 30]
```

It takes the time of one wait and not of two, because both wait at once. The list has the order of the tasks, not the order in which they ended.

## One fails

```lyn
m/fails
i/task
f/price(shop:S)>Result[I,S]/io{
  sleep_ms(20)
  ?shop=="closed"{^Err("closed: no answer")}
  ^Ok(str_len(shop)*10)
}
f/main()>U/io{
  #task.all([||price("closed"),||price("north")]){
    Ok(ps)>{print(ps)}
    Err(e)>{print(e)}
  }
}
```
```text
closed: no answer
```

## The first one that answers

```lyn
m/first
i/task
f/ask(name:S,ms:I)>Result[S,S]/io{
  sleep_ms(ms)
  ?name=="down"{^Err("down")}
  ^Ok(name)
}
f/main()>U/io{
  #task.race([||ask("down",1),||ask("near",5),||ask("far",50)]){
    Ok(s)>{print(s)}
    Err(e)>{print(e)}
  }
}
```
```text
near
```

`down` ends first and fails, so the race goes on. `near` wins and `far` is cancelled. An `Err` comes back only when all of them failed: it is the last one.

## A time limit

```lyn
m/limit
i/task
f/main()>U/io{
  #task.within(1000,||str_upper("ready")){
    Ok(s)>{print(s)}
    Err(e)>{print(e)}
  }
}
```
```text
READY
```

## Tasks that are not known at the start

```lyn
m/block
i/task
f/size(s:S)>I/io{
  sleep_ms(5)
  ^str_len(s)
}
f/main()>U/io{
  r:=task.group(|g|{
    a:=task.start(g,||size("one"))
    b:=task.start(g,||size("three"))
    ^Ok(task.value(a)?+task.value(b)?)
  })
  #r{Ok(n)>{print(n)} Err(e)>{print(e)}}
}
```
```text
8
```

`?` gives the failure of a task back from the block. A task that nobody asks with `value` is waited for too, and its failure is the failure of the block: it cannot be lost.

### A server

It is this block with a loop: accept a connection, start a task for it, go on. `task.go(g,f)` starts one whose value nobody asks for, so its memory is free when it ends and not when the block does. A server that never stops needs that.

```lyn
i/net
i/task

f/talk(fd:I)>I/io,net{
  h:=net.reader(fd,5000)
  s:=net.line(h)
  @s!=""{
    _b:=net.say(fd,str_join(["hello ",s,"\n"],""))
    s=net.line(h)
  }
  _a:=net.free(h)
  ^net.close(fd)
}
f/ask(port:I,s:S)>Result[S,S]/io,net{
  fd:=net.dial("127.0.0.1",port,2000)?
  _b:=net.say(fd,str_concat(s,"\n"))
  h:=net.reader(fd,2000)
  out:=net.line(h)
  _a:=net.free(h)
  _a=net.close(fd)
  ^Ok(out)
}
f/main()>U/io,net{
  r:=task.group(|g|{
    l:=net.listen(0)?
    _t:=task.go(g,||{
      @true{
        fd:=net.accept(l)?
        _c:=task.go(g,||talk(fd))
      }
    })
    print(ask(net.port_of(l),"Ana")?)
    print(ask(net.port_of(l),"Luis")?)
    ^Err("closed")
  })
  #r{Ok(_)>{} Err(e)>{print(e)}}
}
```
```text
hello Ana
hello Luis
closed
```

An `Err` of a task of `go` cancels the block as any other does. So what one connection does wrong should end as a value, as `talk` does, and not as an `Err`: otherwise one bad client stops the server.

The system lets a program have some 1024 files and connections open. `net.room(n)` asks for `n`, and gives `false` when the system does not allow so many (`ulimit -Hn` says how many it allows). In Windows a program of Lyn has at most 256.

## Many, a few at a time

```lyn
m/few
i/task
f/main()>U/io{
  #task.each(["a","bb","ccc"],2,|s|str_len(s)){
    Ok(ns)>{print(ns)}
    Err(e)>{print(e)}
  }
}
```
```text
[1, 2, 3]
```

## Cancelling

Lyn has no exceptions, and cancelling does not bring them. A cancelled task goes on to its own end:

1. Its wait ends at once, and each wait after it too. A function that gives a `Result` gives `Err("cancelled")`; one that gives a `B` gives `false`; `net.lost` is `true`; `proc.run` ends its program and gives 124; `sleep_ms` comes back early. A task that had not begun does nothing.
2. The task sees that as any other failure, asks `task.cancelled()` where a wait gives no `Result`, and does what it does then: closes the file, closes the connection, gives an `Err`.
3. The block waits until it ended.

So the code that cleans up after a broken connection is the code that cleans up after a cancel. The blocks that a cancelled task has open are cancelled with it.

A task that only counts and never waits does not notice. It asks:

```
@i<n{
  ?task.cancelled(){^Err("cancelled")}
  task.rest()
  ...
}
```

A task that never waits and never asks holds the block, and the program, until it ends. `LYN_STEPS` stops it, as today.

## When a task has an error of the program

`Err` is what a program expects. A division by zero, an index outside of the list or a failed `@pre` is a mistake in the program. It ends the whole program with 1, as today, and the message says where the task began:

```
lyn: E514: division by zero (in fn app.half) at app.lyn:4
  in a task that app.main started at app.lyn:9
```

To go on after a mistake in code that you do not trust, there is `lyn guest` and `try_task`, which use another process.

## Memory that two tasks share

| What | Shared? | Why it is safe, or who takes care |
|---|---|---|
| Numbers, texts, lists, maps, records, enums | yes, without a copy | They do not change. `push` and `map_set` give a value, and the other task keeps the one it had |
| The variables around a closure | no | A closure keeps the value that they had when it was made. A change inside of it is not seen outside: this is how it is today |
| Memory by address: `ffi_mem`, a reader of `net`, a picture | yes | It changes in place. Between two waits nobody else touches it. Across a wait, one task owns it |
| A connection or a file | yes | One task reads and one writes. Two that read the same one is a mistake of the program |
| What the built-ins keep, as `mem_put` | yes | Each call is whole. What one puts, the others see |

A result goes back through what the task gives, not through a variable. There are no locks, because there is nothing to lock: two tasks never run at the same moment.

What a task gives counts for `--check` as what comes from outside: a path or a program out of it goes through a verifier first ([Marks](MARKS.md)), also when the task made it.

What a closure keeps:

```lyn
m/shared
f/main()>U/io{
  n:=0
  up:=||{
    n=n+1
    ^n
  }
  print(up())
  print(up())
  print(n)
  xs:=[1]
  more:=||push(xs,9)
  ys:=more()
  xs=push(xs,2)
  print(ys)
  print(xs)
}
```
```text
1
1
0
[1, 9]
[1, 2]
```

## What the collector does

`src/host/x86_64/gc.S` marks from the registers, the stack, the data, the malloc heap and the arena. It looks at the stack from where it is now up to `gc_base`. With tasks (`src/host/x86_64/stack.S`):

- Each task has its own stack, at addresses that do not change, though it may be out of its place while it waits ([Stacks](#stacks)). The change from one to another saves the registers that a call keeps on the stack that stops, so a task that waits has everything on its stack.
- The collector runs inside the task that asked for memory. The others are all waiting, so nothing moves while it marks. It needs no signals and no barriers.
- It marks from the stack that runs, as today, and from the used part of each stack that waits: from where that one stopped up to its end. One that is out of its place is memory of `malloc`, and is marked with it. `gc_base` becomes the end of the stack that runs.
- The stack of a task that ended is not looked at, and the next task takes it.
- A program without tasks has one stack, and its collector does what it does today.

The price is that each collection reads the used part of every waiting stack. The same work, 3,000,000 lists of four numbers, took 80 ms with no task waiting, 81 ms with 100, and 278 ms with 10,000.

How long it stops a server, as `lyn tests/dogfood/pauses.lyn 100 1000 10000` prints it. Each answer is a list of 20 records, and the clients are another process:

| Clients at once | Collections | p50 | p99 | Longest | Most memory |
|---|---|---|---|---|---|
| 100 | 217 | 0.5 ms | 0.6 ms | 0.7 ms | 11 MB |
| 1,000 | 219 | 0.4 ms | 0.7 ms | 1.7 ms | 12 MB |
| 10,000 | 223 | 0.4 ms | 1.1 ms | 1.4 ms | 13 MB |
| 100, `LYN_GC_STRESS=1` | 2,569 | 0.3 ms | 0.4 ms | 0.5 ms | 8 MB |
| 1,000, `LYN_GC_STRESS=1` | 3,601 | 0.2 ms | 0.4 ms | 1.1 ms | 11 MB |

Each row is 40,000 answers. Before a connection without a question stopped being a task (#626), the row of 10,000 was 25.5 ms the longest and 200 MB on the same computer.

## Stacks

- There are 256 places for a stack, of 1 MB of addresses each, and only the pages that are touched use memory. A page that cannot be touched lies below each one.
- Up to 256 tasks, nobody moves. With more, several have the same place, and who is in it changes: what the one that waits uses of its stack goes to memory of `malloc`, without its zeros, and comes back to the same address before it goes on. No task has an address of the stack of another one: a closure takes [values](#memory-that-two-tasks-share) along.
- A recursion that is too deep ends with `E506`, as in the rest of the program. In one program a function that only calls itself went 23,107 calls deep in a task; the whole program has about eight times that ([Limits](limits/README.md)).
- So the number of tasks has no limit of addresses. Before (#626) each one was 1 MB of them, and two of the 65,530 pieces that Linux allows by default in one process.
- In Windows the change of stack also changes the limits that the system keeps for the thread.
- The stack of a task stays until its block ends, because `task.value` may ask for what it gave. The one of `task.go` is free when the task ends.
- A task that waits in `sleep_ms` with nothing else costs some 2 KB, and one that waits for a line of a connection some 4. Starting one and ending it took 0.7 microseconds, and a turn from one to another 0.33 with 100 tasks and 0.89 with 2,000, where each turn moves what two of them have (0.48 before). `lyn tests/dogfood/many_tasks.lyn` checks what 1,000 of them had after each wait.

## Where a task waits

Every wait of `std/` for the network or for a program goes through `task.wait(m,n,ms)`: `net`, `dns`, `tls`, `proc`, `link`, `x11` and `w32`. So does `sleep_ms`.

- With no task it is the `poll` of the system.
- With tasks, the one that waits stops there, and the next one that is ready goes on, in the order in which they became ready. When none is ready, the program sleeps until the first time limit or the first connection.
- One `poll` asks for all that wait. Who was asked 8 times for nothing, when there are more than 8 of them, goes to the `epoll` of the system: it says who has something and does not look at the others. In Windows, which has no `epoll`, all of them stay in `poll`.
- `task.write(fd,b,n)` is one write that waits the same way until some of it fits, and `task.write_in(fd,b,n,ms)` for `ms` at most. `net.send` and `proc.write` use it.
- When each one waits for another one, the program says so and ends with 1.

These do not give a turn, and stop all the tasks while they last: a read or a write of a file on disk, `sh_eval`, `proc_run`, `http_get`, `sql_ask`, `pg_ask`, `proc.run_here`, `proc.stop`, and a `print` to a pipe that is full. `proc.run` and `web.fetch` do the work of three of them and do wait well, and `db.ask` ([DB.md](DB.md)) the one of `sql_ask` and `pg_ask`.

`task.lock(n)` is for something that only `n` tasks may have at once: `task.take(l)` waits until one is left, in the order in which they came, and `task.give(l)` gives it back.

## Many connections

`lyn tests/dogfood/connections.lyn 1 100 10000` is a server that holds all of them open at once in one process, one task each, and answers a line for each line. The clients are another process on the same machine. The server without its clients:

| Connections | Questions | Time | CPU of the server | CPU for each question | Most memory |
|---|---|---|---|---|---|
| 1 | 20,000 | 658 ms | 339 ms | 17.0 µs | 5 MB |
| 100 | 20,000 | 101 ms | 87 ms | 4.4 µs | 10 MB |
| 10,000 | 20,000 | 599 ms | 459 ms | 23.0 µs | 53 MB |

It is the middle one of five runs. With 10,000 there are two questions for each connection, so opening and closing them is in that number too. With 1 the server sleeps and wakes for each question. A server of HTTP needs less, as there one that asks nothing has no task: 10,000 of them are [less than 1 MB](SERVE.md#many-connections).

What the others cost when they say nothing is what `lyn tests/bench/idle.lyn 0 100 1000 4000` prints: one question and its answer between two tasks of one program.

| Others that wait | 0 | 100 | 1,000 | 4,000 |
|---|---|---|---|---|
| One question and its answer | 9.9 µs | 10.8 µs | 11.6 µs | 13.8 µs |

## Channels

`task.channel(n)` has room for `n` values that go from some tasks to others, in the order in which they were sent. Who sends to a full one waits, and so does who receives from an empty one.

```lyn
i/task

f/main()>U/io{
  c:=task.channel(2)
  r:=task.all([||{
    %i~range(1,6){_s:=task.send(c,i*i)}
    ^task.close(c)
  },||{
    sum:=0
    @true{#task.receive(c){Some(v)>{sum=sum+v} None>{^sum}}}
  }])
  #r{Ok(xs)>{print(get(xs,1))} Err(e)>{print(e)}}
  _a:=task.channel_free(c)
}
```
```text
55
```

- `task.send(c,v)` is `false` when nobody will get the value: the channel is closed, or the task was cancelled.
- `task.receive(c)` is `None` when it is closed and has no more, or the task was cancelled.
- `task.close(c)` wakes all who wait. The values that it had are still there to receive.
- `task.channel_free(c)` gives its memory back, when no task has it any more.

A value of any type goes through, a function too, and is not copied.

## More than one core

One heap and one task at a time means one core. For work that only counts, `task.map` does it in several processes, that begin as copies of this one:

```lyn
i/task

f/heavy(n:I)>I{
  a:=0
  %i~range(0,n){a=a+i-i/7*7}
  ^a
}
f/main()>U/io{
  #task.map([10,20,30],0,|n|heavy(n)){Ok(xs)>{print(json_stringify(xs))} Err(e)>{print(e)}}
}
```
```text
[24,57,85]
```

- `task.map(xs,n,f)` gives what `f` gave for each one, in the order of `xs`, with `n` processes; 0 is one for each core. `task.cores(fs)` runs functions that way, and `task.cpus()` says how many cores there are. `task.copy(f)` is one process that runs `f` and ends, for who looks after it alone, as [a server in each core](SERVE.md#more-than-one-core).
- The first `Err` in that order is the one that comes back. A mistake of the program in one of them is an `Err` here, and its message goes to the errors as always.
- Who is free takes the next piece of the list, so pieces that take longer do not make the others wait.
- What `f` changes stays in its process. What it gives is copied, so it has to be made of `I`, `F`, `B`, `S`, `None`, lists and maps. A record comes back as a map, and `Bytes` as a list of numbers, that `bytes(xs)` makes `Bytes` again.
- Other tasks go on meanwhile, and a process may have tasks of its own.
- In Windows no process can begin as a copy of another, so there they go one after another.

`lyn tests/dogfood/cores.lyn show`, on a computer with 2 cores:

| Processes | Time | Speed |
|---|---|---|
| 1 | 104 ms | 1 |
| 2 | 54 ms | 1.92 |

## The same order again

A program with tasks may be wrong only in some order of them. `LYN_REPLAY=N` makes the order and the clock depend on `N` and on nothing else, so the same number gives the same run:

- Among the tasks that are ready, `N` says who goes on.
- `now_ms` begins at a moment that depends on `N`, and goes on only when all the tasks wait: then to when the first of them ends its wait. A program that sleeps an hour takes no time. A loop that only looks at the clock sees it go on 1 ms every 1024 times.

`lyn replay FILE` tries 100 numbers and stops at the first one that goes wrong. In `tests/cmd/replay_one.lyn` two tasks read a number, wait, and write it with one more; it printed this at the end:

```
replay: 1 goes wrong, after 0 that did not. Again: LYN_REPLAY=1 lyn b.lyn
```

What another program or another computer answers, and the time of day (`std/date.lyn`), are not repeated. `LYN_TASKS=N` changes only the order, with the real clock.

## Why not something else

| Other way | Why not |
|---|---|
| Threads of the system on one heap | The collector, the code generator and the kits keep their state in fixed places. All of it would need locks or a copy for each thread, and every program would pay. Two tasks could change the same memory by address at the same moment |
| `async` and `await` | It parts all functions in two kinds, and those of `std/` would have to be written again |
| Callbacks | The order of a program is lost, and nobody waits for the end |
| Turns by the clock, at any place | Then any two lines may have a change between them. `run_task` already shows what counting steps costs: its code goes as with `LYN_OPT=0` |
| Starting a task without a block | It can outlive who started it, and its failure is lost |
| New syntax for the blocks | The closures of today are enough. It can come later, over these functions |

## In the easy form

The same functions, as [EASY.md](EASY.md) writes them:

```
r = task.all([() => price("north"), () => price("sea")])
switch r {
    case Ok(ps) { print(ps) }
    case Err(e) { print(e) }
}
```

## What the owner decided

1. **The model**: one task at a time, turns where a task waits, one heap.
2. **A mistake of the program in a task ends the program**, and only an `Err` cancels the block.
3. **`task.cores` comes after** the blocks and the server, and not with them.

The HTTP server is in [SERVE.md](SERVE.md), and `task.cores` is made too.

## How it is checked

- `tests/dogfood/tasks.lyn`: the blocks, cancelling at any depth, what each one closes, values that only a stack that waits has, a server and its clients in one program, programs, and the errors.
- `LYN_TASKS=N` changes who goes on among those that are ready, always the same for the same N. `tests/dogfood/tasks_order.lyn` runs those tests with 20 of them, with `LYN_OPT=0`, with `LYN_GC_STRESS=1`, and as `--aot` makes them.
- `lyn examples` runs the programs of this page.
