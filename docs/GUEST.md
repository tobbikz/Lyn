# A guest: code that somebody else wrote (#871)

An AI writes a program, or a stranger sends one. `lyn FILE` runs it with all that you may do, for as long as it wants. `lyn guest` runs it with the effects that you grant and no more, and with a limit of steps, of memory and of time. Past one of them it ends with a normal error.

```
lyn guest [--may /io,/fs,/net,/ffi] [--steps N] [--mb N] [--ms N] FILE [ARG..]
```

Without options: `--may /io`, 100,000,000 steps, 256 MB and 10 seconds. `spin.lyn` says `I start` and counts for ever, `reads.lyn` says `/io,fs` and reads a file, and `sly.lyn` says only `/io` and tries to remove a file with `sys.unlink`, to look at another one and to read `HOME`:

```
$ lyn guest spin.lyn
I start
lyn: E504: the program has more than the 100000000 steps that it may do (LYN_STEPS) (in fn spin.main) at guest.lyn:5
guest: it did more than 100000000 steps
$ lyn guest --ms 300 --steps 1000000000000 spin.lyn
I start
guest: it ran for more than 300 ms
$ lyn guest reads.lyn
guest: main says /fs, and it was not granted
$ lyn guest sly.lyn
false
false
0
```

It ends as the program does. When it was not let run, or a limit ended it, it ends with 125 and says which.

## From a program

```lyn
m/ask
i/guest
f/main()>U/io,fs{
  code:="m/g\nf/main()>U/io{\n  print(str_len(get(args(),0)))\n}\n"
  #guest.run(code,["four"],"",guest.limits(["/io"],1000,16777216,2000)){
    Ok(r)>{print(str_join([str_int(r.code),r.out]," "))}
    Err(e)>{print(e.why)}
  }
}
```

```text
0 4

```

`Ok` has how it ended, what it wrote and its errors: a program that fails by itself is there with `code` 1. `Err` says why it did not run, or which limit ended it (`why`), with what it had written until then (`out`, `err`).

## What holds it

1. **Before it runs.** A guest is one file, and its modules are those of Lyn. When the head of one of its functions says an effect that was not granted, or `ffi` is named without its grant, nothing runs. Then it is compiled, and what does not compile does not run.
2. **While it runs, the kernel.** A head is what the program says of itself, and functions of `std` that say `/io` can do more: `sys.unlink` removes a file. So the guest is a process of its own, and Linux refuses the calls that were not granted (a list of what is allowed, seccomp), whatever its text says.

| Granted | What it can do |
|---|---|
| `/io` | write to its output and its errors, read its input, the time, random numbers, end |
| `/fs` | also read, write, make and remove files, all that the user may: not one folder |
| `/net` | also connections of IPv4 and IPv6. A name, not a number, needs `/fs` too, to read `/etc/resolv.conf` |
| `/ffi` | everything. Only the limits of steps, memory and time are left, and native code can leave the first two |

Only `/ffi` lets it start another process. The variables of your environment do not go in, so a key that is there is not read. Of its output, 64 MB at most in one file.

- **Steps** are those of `run_task`: a statement that runs, or a turn of a loop that has none. It is the same number with `LYN_OPT=0` and with `--aot`. `LYN_STEPS=N` sets it for any program, which then ends with `E504`.
- **Memory** is the heap of its values, `LYN_MEM_LIMIT` ([Memory](MEMORY.md)).
- **Time** is from its start to its end, waits included.

## What is not isolated

- It is not a sandbox of its own making: it is a list of calls that the kernel holds. A fault of the kernel, or of the runtime with a call that is allowed, is not stopped by it.
- **The compiler is not held.** It reads the text of the guest as you, with a limit of time (`ms` and 10 seconds more) and no other.
- With `/fs`, it is the whole disk that your user has. With `/net`, all the network, this computer and your own servers too.
- The steps count what is Lyn. One call of the language that takes long (to sort a big list) is one step: the time ends it.
- The memory is that of the values. The code of the program and what the kernel has for it are apart.
- What it writes is what a stranger says. The output is not marked: do not run it nor put it in a query as it is.
- Only Linux x86-64. In Windows `lyn guest` says that it cannot, and nothing runs.

`lyn tests/dogfood/guest.lyn` tries each of these ways out, and prints `bad: 0`.
