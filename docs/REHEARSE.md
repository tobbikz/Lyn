# Rehearse: what a program would do (#962)

`lyn rehearse FILE` runs a watched copy of FILE. Calls that write, erase, read, reach the network or start a process go through `std/rehearse.lyn` (`source.swap`, `source.noted`, `source.taking`, [SOURCE.md](SOURCE.md)). The list has each effect in the order it ran, with the function and the line, including loops.

```bash
lyn rehearse app.lyn
lyn rehearse app.lyn -t 2    # seconds; default 5
```

A program that writes `/tmp/lync/old/s1112/rehearse_out.txt` and reads it back printed:

```
write at main:5 /tmp/lync/old/s1112/rehearse_out.txt
read at main:6 /tmp/lync/old/s1112/rehearse_out.txt
output of the copy:
hello
the real run can be different if the data changes
```

The file was not created. A read of a file written during the rehearsal sees that content. A read of a file that was already there reads it.

Where the program needs an answer that is not there, as `http_get` or `proc.run`, it says `the answer is not there` and stops. It does not invent the answer. FFI, and `sql_eval` `html_eval` `css_eval`, stop with `cannot follow`.

The last line says that the real run can be different if the data changes.

`tests/cmd/rehearse_one.lyn` checks writes, erasures, network, processes, that the folder is the same afterwards, FFI, and a time limit.

A call inside a std module that this copy does not rewrite can still run. The recorders are the stop for the calls they replace.
