# Tasks: design

**This is a design. There is no `std/task.lyn` yet.** The owner has not approved it. No runtime code comes with this page ([#711](https://github.com/tobbikz/Lyn/issues/711)). The owner says yes before there is code (rule 9 of CONTRIBUTING.md).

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

```task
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

It will take the time of one wait and not of two, because both wait at once. The list has the order of the tasks, not the order in which they ended.

## One fails

```task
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

```task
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

```task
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

```task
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

A server is this block with a loop: accept a connection, `task.start` one task for it, go on. That is for [#712](https://github.com/tobbikz/Lyn/issues/712) and [#713](https://github.com/tobbikz/Lyn/issues/713).

## Many, a few at a time

```task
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

1. Its wait ends at once, and each wait after it too. A function that gives a `Result` gives `Err("cancelled")`; one that gives a `B` gives `false`; `net.lost` is `true`; `sleep_ms` comes back early.
2. The task sees that as any other failure, and does what it does then: closes the file, closes the connection, gives an `Err`.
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

Checked today with `lyn 66e4494`:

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

Today `src/host/x86_64/gc.S` marks from the registers, one stack, the data, the malloc heap and the arena. It looks at the stack from where it is now up to `gc_base`. With tasks:

- Each task has its own stack. The change from one to another saves the registers that a call keeps on the stack that stops, so a task that waits has everything on its stack.
- The collector runs inside the task that asked for memory. The others are all waiting, so nothing moves while it marks. It needs no signals and no barriers.
- It marks from the stack that runs, as today, and from the used part of each stack that waits: from where that one stopped up to its end. `gc_base` becomes the end of the stack that runs.
- The stack of a task that ended is not looked at, and the next task takes it.
- A program without tasks has one stack, and its collector does what it does today.

The price is that each collection reads the used part of every waiting stack. With many tasks that is the first thing to measure.

## Stacks

- 1 MB of addresses for each task, and only the pages that it touches use memory. A page that cannot be touched lies below it.
- A recursion that is too deep ends with `E506`, as today. The stack is an eighth of the 8 MB of a program, where [Limits](limits/README.md) says about 230,000 calls, so about 28,000 in a task.
- 10,000 tasks are 10 GB of addresses and 20,000 of the 65,530 pieces that Linux allows by default in one process.
- In Windows the change of stack also changes the limits that the system keeps for the thread.

## Where a task waits

Today every wait of `std/` for the network or for a program goes through `poll`, in seven places: `net`, `dns`, `tls`, `proc`, `link`, `x11` and `w32`. They and `sleep_ms` become one built-in, `wait_for(fds,ms)`:

- With no other task it is the `poll` of today.
- With others, the task stops there, and the next one that is ready goes on, in the order in which they became ready. When none is ready, the program sleeps until the first time limit or the first connection. [#712](https://github.com/tobbikz/Lyn/issues/712) makes that one fast for many connections.

These do not give a turn, and stop all the tasks while they last: a read or a write of a file on disk, `sh_eval`, `proc_run`, `http_get`, `sql_ask`, `pg_ask`, `proc.run_here`, `proc.stop`, and a `print` to a pipe that is full. `proc.run` and `web.fetch` do the work of three of them and do wait well.

## More than one core

One heap and one task at a time means one core. For work that only counts, a second step:

`task.cores(fs)` runs each function in a process of its own, as many at a time as there are cores, and gives the same as `all`. The process begins with a copy of all the values. What it gives back is copied, so it has to be made of numbers, texts, `B`, lists and maps. A mistake of the program there is an `Err` here.

Starting a process this way costs little: 500 calls of `run_task`, which already does it, took 77 and 81 ms, 0.16 ms each.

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

## What the owner decides

1. **The model**: one task at a time, turns where a task waits, one heap. Everything else on this page follows from it.
2. **A mistake of the program in a task ends the program**, and only an `Err` cancels the block. The other way is that a mistake becomes an `Err` too: then a program goes on after a mistake that nobody looked at.
3. **`task.cores` comes after** the blocks and the server, and not with them.

## Order of work, after the yes

1. [#782](https://github.com/tobbikz/Lyn/issues/782): the stacks, the change between them, the collector, `wait_for`, and `std/task.lyn`.
2. [#712](https://github.com/tobbikz/Lyn/issues/712): many connections.
3. [#713](https://github.com/tobbikz/Lyn/issues/713): the HTTP server.
4. `task.cores`.

## How the code will be checked

- Each program of this page prints what the page says, with `std/task.lyn` and not with the stand-in of the test.
- A test starts several tasks and the block waits for all. In another one a task fails, the others are cancelled, and each one closes what it had open.
- `LYN_GC_STRESS=1 lyn qa`, with tasks that hold the only copy of a value on a stack that waits.
- `LYN_TASKS=N` changes the order in which ready tasks go on, always the same one for the same N. The tests with tasks run with many of them.
- Measured before and after: `tests/bench`, which may not be slower; the time to start a task; the change between two; the memory of one that waits; and a collection with 1, 100 and 10,000 waiting. None of these has been measured yet.

`tests/dogfood/tasks_design.lyn` runs the programs of this page today with a stand-in for `std/task.lyn` that runs one task after another. It shows that they are programs of Lyn and that their types fit. It does not show that tasks work.
