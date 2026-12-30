# Rehearse: what a program would do (#962)

`lyn rehearse FILE` inspects every call of FILE and of its local modules, then runs a watched copy. Own functions and pure calls pass. Harmless `sys` helpers that only parse, compute paths or report errors pass. `sys.lines`, `sys.look` and `sys.full` are modelled. Modelled effect calls go through `std/rehearse.lyn` (`source.swap`, `source.taking`, [SOURCE.md](SOURCE.md)). Any other call that can have an effect stops with `cannot follow: NAME at fn:line`. After the contracts of `main`, the copy calls `rehearse.lock()`, a seccomp allow list. The log and the rehearsed state use file descriptors opened before that filter. The original file is checked with `--check` first.

```bash
lyn rehearse app.lyn
lyn rehearse app.lyn -t 2    # seconds; default 5
```

This program, saved as `/tmp/lyn-pr1112-sample/w.lyn`, writes `/tmp/lyn-pr1112-sample/rehearse_out.txt` and reads it back:

```lyn
m/w
f/main()>U/io,fs{
  r:=write_file("/tmp/lyn-pr1112-sample/rehearse_out.txt","hello")
  print(read_file("/tmp/lyn-pr1112-sample/rehearse_out.txt"))
}
```

`lyn rehearse /tmp/lyn-pr1112-sample/w.lyn` printed:

```
write at main:3 /tmp/lyn-pr1112-sample/rehearse_out.txt
read at main:4 /tmp/lyn-pr1112-sample/rehearse_out.txt
output of the copy:
hello
the real run can be different if the data changes
```

The file was not created. A read of a file written during the rehearsal sees that content, including `café`. A read of a file that was already there reads it. Paths are absolute, so `list_dir(".")` sees a file written as `x.txt`. `sys.unlink` of a missing file returns false. `sys.remove_tree` hides the children. Renaming a folder keeps it a folder. A symlink is followed as the real calls do.

Where the program needs an answer that is not there, as `http_get` or `proc.run`, it says `the answer is not there` and stops. It does not invent the answer. FFI, and `sql_eval` `html_eval` `css_eval`, stop with `cannot follow`. `sys.mkdir` is modelled: the folder is not created, and the log says `mkdir`.

A copy that does not compile, ends with an error, or runs out of time (`proc.run` ends with 124) is reported, and `lyn rehearse` ends with 1. Errors of the original `--check` are printed once. A local module named `rehearse` is refused.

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

`tests/cmd/rehearse_more.lyn` printed:

```
sys helpers parse paths and modelled look lines and full: 5 cases, 0 wrong
totals call is not a function value and a bare name is: 2 cases, 0 wrong
std heads load without LYN_ROOT: 1 case, 0 wrong
overlay keeps cafe and relative names: 3 cases, 0 wrong
remove_tree hides children and rename keeps a folder: 3 cases, 0 wrong
symlink is followed as the real calls do: 2 cases, 0 wrong
dotdot original check local rehearse and contracts: 4 cases, 0 wrong
```

`tests/cmd/rehearse_filter.lyn` printed:

```
kernel filter refuses mkdir write socket and a new process: 4 cases, 0 wrong
filter fails closed without a rehearsal folder: 1 case, 0 wrong
allow list refuses kill ftruncate utimensat and O_TRUNC: 4 cases, 0 wrong
```
