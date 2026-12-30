# Rehearse: what a program would do (#962)

`lyn rehearse FILE` inspects every call of FILE and of its local modules, then runs a watched copy. Own functions and pure calls pass. Modelled effect calls go through `std/rehearse.lyn` (`source.swap`, `source.taking`, [SOURCE.md](SOURCE.md)). Any other call that can have an effect stops with `cannot follow: NAME at fn:line`. The first statement of the copy is `rehearse.lock()`, a seccomp filter that refuses writes, creates, erasures, sockets and new processes. The log and the rehearsed state use file descriptors opened before that filter.

```bash
lyn rehearse app.lyn
lyn rehearse app.lyn -t 2    # seconds; default 5
```

A program that writes `/tmp/lync/old/s1112/rehearse_out.txt` and reads it back printed:

```
write at main:3 /tmp/lync/old/s1112/rehearse_out.txt
read at main:4 /tmp/lync/old/s1112/rehearse_out.txt
output of the copy:
hello
the real run can be different if the data changes
```

The file was not created. A read of a file written during the rehearsal sees that content. A read of a file that was already there reads it. `list_dir` sees folders and files made during the rehearsal. `sys.unlink` of a missing file returns false.

Where the program needs an answer that is not there, as `http_get` or `proc.run`, it says `the answer is not there` and stops. It does not invent the answer. FFI, and `sql_eval` `html_eval` `css_eval`, stop with `cannot follow`. `sys.mkdir` is modelled: the folder is not created.

A copy that does not compile, ends with an error, or runs out of time (`proc.run` ends with 124) is reported, and `lyn rehearse` ends with 1.

The last line says that the real run can be different if the data changes.

`tests/cmd/rehearse_one.lyn` printed:

```
writes reads erasures and folder unchanged: 8 cases, 0 wrong
mkdir and unmodelled calls cannot follow: 3 cases, 0 wrong
records use tabs so paths stay whole: 2 cases, 0 wrong
modelled sys calls and list_dir: 6 cases, 0 wrong
erase of a missing file is false: 1 case, 0 wrong
local modules are copied and watched: 2 cases, 0 wrong
compile fail timeout and copy error exit nonzero: 3 cases, 0 wrong
no enter lines in the log: 1 case, 0 wrong
```

`tests/cmd/rehearse_filter.lyn` printed:

```
kernel filter refuses mkdir write socket and a new process: 4 cases, 0 wrong
filter fails closed without a rehearsal folder: 1 case, 0 wrong
```
