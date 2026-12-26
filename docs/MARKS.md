# Marks: Tn, Inf and V (#833)

What the owner approved on 2026-12-24. This is the design; `docs/BUILTINS.md` says what is there today.

1. **What comes from outside is born marked, and nobody writes it.** `Tn`: files, the network, the standard input, what other programs and data bases
   answer. `Inf`: what an AI answers, or a guess. `args` and `env_get` are not marked: who starts the program has those permissions already.
2. **The mark follows the value by itself**: through joins, cuts, lists, maps, records, closures and calls of functions that say `S` and not `Tn[S]`.
   What is made of a `Tn` and something else is `Tn`. When `--check` cannot know, the value counts as marked: it never says that something is good
   without knowing it. A program that sends nothing of outside to a place that hurts does not change.
3. **Only the places that hurt ask**: the path of a file, SQL, a command or the name of a program, HTML, an address. The error says what was wanted, where the value
   came from (function and line) and where it got to.
4. **A function is a verifier when its head says so**: `f/file_name(s:Tn[S])>V[S,path]`. Nothing else gives `V`: `verify_gate`, `verified` and
   `epi_unwrap` do not.
5. **Each verification is for one use.** `V[S,path]` is not good for SQL. Joining or cutting a `V` loses it.
6. **What goes apart needs no verifier**: the values of `sql_ask` and `pg_ask`, the arguments of a program that is started without a shell, and what is
   written inside of a file.
7. **The mark is of the type, not letters in the text**: nobody can write it, and nothing gets `Tn|` before.
8. All of it is at `--check` and when the program is compiled. A program that runs is not slower.

**What it does not promise:** that a verifier is well written. It promises that nobody goes around it.

## What is there today

`src/front/x86_64/marks.S` does it, in `--check` and each time that a program is read to be run or built (`lyn FILE`, `LYN_OPT=0`, `--aot`, `lyn prof`): the program is run once without
its values, only with their marks. A function is looked at once for each different set of marks that gets to it, so `sys.join` of two texts of the program is not what it is
for somebody who gives it a file. All the points are there. The names that wrote or read the letters are in docs/BUILTINS.md.

```
f/file_name(s:Tn[S])>V[S,path]{
  assert(s!="" and str_contains(s,"/")==false)
  ^str_concat("/srv/files/",s)
}
f/main()>U/io,fs,net{
  #web.fetch("GET","http://a/name",[],"",5000){
    Ok(p)>{
      write_file(p.body,"x")              // E340: a path, and it comes from outside
      write_file(file_name(p.body),"x")   // good
      r:=sh_eval(file_name(p.body))       // E341: it was verified as V[S,path]
    }
    Err(e)>{print(e)}                     // the reason has the marks too
  }
}
```

- **From outside:** `read_file`, `list_dir` (the names too), `http_get`, `sh_eval`, `proc_run`, `sql_*`, `pg_*`, `html_eval`, what is read from memory (`ffi_str`, `ffi_get`, `mem_*`), and
  so all that `std/net`, `std/web`, `std/proc` and `sys` read; what the head calls `Tn[..]`; and what the language keeps apart from the variables (`dict_get`, `graft_get`...), as nobody
  knows who put it there. A guess: `infer`, `assume`, `infer_p`, `measure_inferred` and `Inf[..]`. The text of `strerror`, `getenv` and `realpath` is not.
- **Places:** a path: `read_file`, `write_file`, `list_dir`, `px_load`, `px_save`, `html_write`, `css_write`, `io_walk`, and in C `open`, `unlink`, `rename`, `link`, `mkdir`, `chdir`, `chmod`...; SQL: the question of
  `sql_eval`, `pg_eval`, `sql_ask` and `pg_ask`; a command: `sh_eval`, `system`, `popen`; a program: the first thing of the list of `proc_run`, `execvp`, `dlopen`, and a command in that list, below; HTML: what
  `html_write` and `css_write` write. What only asks for something is none: `file_exists`, `stat`, `access`, `realpath`; a verifier needs them. A C function that is not known takes nothing from outside.
- **A shell in a list** (`proc_run`, all of `std/proc`, `execl`): `sh`, `bash`, `dash`, `ash`, `zsh`, `ksh`, `mksh`, in any place of the list (`env`, `busybox`, `lyn sh`), also with their folder and `.exe`.
  What comes after its `-c`, `-lc`.. is a command, and takes `V[S,shell]`. What comes after that is `$0`, `$1`.., arguments, and may be from outside. For `cmd`, `powershell` and `pwsh` all
  that comes after them is a command, but after `-File`. So a text from outside goes beside the command: `["sh","-c","grep -- \"$1\" log","sh",name]`.
- **No function that puts quotes makes a V**: what it gives is right as a word by itself, and no more. Between quotes that are open already, `"\""+q(x)+"\""`, a `$(..)` in it runs.
- **Another program that takes a program** is the same thing, with a table in marks.S and no code for each one: the `-c` or `-e` of `python3`, `perl`, `node`, `ruby`, `lua`, `php`.., `fish`, `csh`, `tcsh`, and
  `lyn --eval`; the first text of `awk` and `sed`; what `env`, `xargs`, `nohup`, `sudo`, `timeout`, `nice`.. and `find -exec` start; `su -c`, `script -c`, `flock .. -c`; all that comes after `watch` and `parallel`, and after the host of `ssh`. For `sqlite3`, `duckdb`, `psql`, `mysql`, `mariadb` and
  `sqlcmd` the text that they run is SQL, and takes `V[S,sql]`.
- **The standard input** of a shell, of an interpreter without a file or of one of those databases is a command or SQL too: `proc_run(["sh"],t)`, `proc.run(["psql"],[],t,ms)`. Not when it does not read them there:
  `sh -c`, `python3 FILE`, `psql -c`, `sqlite3 FILE "select 1"`, `cmd /c`, `ssh HOST COMMAND`, `ssh -N`, `-n` or `-f`. When it is not known, it is.
- **A name that is not written** (`str_concat("/bin/","sh")`, `env_get("SHELL")`, a thing of `args()`) may be a shell: what comes after a written `-c`, `-lc`, `-e`, `/c`, `--command`.. of it takes `V[S,shell]`.
- **An option written another way** is that option: `str_concat("-","c")`, `-uc`, `-ne`, and with what goes after it, `str_concat("-e",t)`, `str_concat("--eval=",t)`, `-oProxyCommand=`. The host of `ssh` takes `V[S,shell]`, as one from outside
  may begin with `-`. A program that `proc.start` starts to read its commands is refused, as nobody knows here what is written to it later; not with a mode 2 or 3 that is written, that
  connect no input.
- **Memory of C**: `memcpy`, `memmove`, `strcpy`, `snprintf`, `read`.. and `ffi_put` mark the variable that they write to, and an address (`strdup`, `ffi_mem`) at a place of C counts as what it may point to.
  `ffi_sym(0,name)` takes a program, as does the second argument of `posix_spawn`.
- **The environment**: a written `PATH=`, `LD_PRELOAD=`, `PYTHONPATH=`, `BASH_ENV=`.. that something is joined to, and `setenv` of one of them, take a program.
- **An address**: `http_get`, `web.fetch` and `web.save` (and all that calls them, as `ai.ask`) take `V[S,url]`. What is sent, and its heads, do not. The addresses that `web.save` is sent to are its own business: never from https to
  http. A verifier says which hosts: `f/there(s:Tn[S])>V[S,url]{ ?str_find(s,"https://example.org/")!=0{^"https://example.org/"} ^s }`.
- **The mark goes** with what a value is made of, a number too. It does not go with what chose it: a condition, a position, a length. `?s=="a"{x="b"}` gives `"b"`, that the program wrote.
- **`Option[V[S,path]]` and `Result[V[S,path],S]`** in a head make a verifier too: what `Some` or `Ok` has is good for that use, and what `Err` has is looked at apart (`S`: it brings its marks). `None`
  says no without a text that has to be asked for. As a parameter they ask for the same. `V[S]` without a use is `E343`: it promised nothing (#753).
- **A `Result`** has the marks of what its `Ok` has and of what its `Err` has apart: what a match takes out of one says nothing of the other. `x?` gives the ones of the `Err` to who called, and
  `or_else(x,other)` has those of the `Ok` and those of `other`.
- **The digits of a number** (`str_int`, `str_float`) cannot be a path, a command, HTML or a host with a name, so no place refuses them: `str_join(["http://127.0.0.1:",str_int(port)],"")` needs no verifier. They have a mark of
  their own, that is seen in two cases:
  - who reads them back (`json_parse`, `str_packed`, `str_hex`) gets what who wrote them wants, and has all the marks again;
  - in SQL right after a `-`, or after what may end in one: `"a-"` and `-1` are `a--1`, and `--` begins a comment. `"a - "`, `"a="`, parentheses or `sql_ask` are good. `str_replace` does not say after what it puts them.
  The number itself keeps its marks: what `str_chr` makes of it, and memory where `ffi_put` writes it, are marked, and `json_stringify(n)` too, as `n:I` in a head is no proof that a text of a json did not get there. No other
  function takes a number for a text. In a command line that text may be an option, `-5`, or the time of `timeout`: what comes after it is looked at for both. What digits can still do: after `http://` a number alone is a host
  (`2130706433` is this machine), and it says which one: a process to end, a row, a port.
- **A verifier** says no with `assert(..)` or `@pre{..}`, that end the program, or gives something else that is good. It may give its own argument: what it gives is good for that use, whatever it is
  made of. With `x:V[S,path]` a function asks for one; what the program wrote is good for it too. One that has no condition and works nothing out is `E342`.
- **`sys.below(dir,way)`** is the one for names of files: nothing out of `dir`. In Windows that is more: no `\`, no `:`, no name that ends in a
  point or a space, no `NUL` or `con.txt`. `sys.stays(way)` says it without ending the program. It does not look at links. `sys.beside(path,".part")` is the one for what is written first beside a path that is good.

What goes around it, and is not seen:

- An option that is not known before something from outside, for a program whose name is not written (`[env_get("SHELL"),opt,t]`), and `--eval` of such a program: each place of ours that does it is right (`[lyn,file,arg]`).
- `setenv` and then `env_get`: what the program puts there of its own is nearly always a path of its own; to refuse it gave more than 60 places in one program (Zap), and none was a fault.
- A file that is written and then given to `sh`: to see it, `--check` would have to know that two paths are the same one. Only sometimes can it.
- SQL or HTML by a connection of the program: there is no function of the language there to ask. A function of that program with `q:V[S,sql]` in its head does.
- A file from outside that a program runs: `sh FILE`, `python3 FILE`, `awk -f FILE`, `flock FILE PROGRAM`, `docker run IMAGE PROGRAM`.
- A program that takes a command by a way that the table does not have (`git -c`, `tar --to-command`, `vim -c`, `make`..), and `ffi_call` of an address that was read from memory.
- A shell in a list that was copied thing by thing is seen as one of any order: that may refuse too much, and not too little.
- A text made again letter by letter from a table of the program (`str_slice(abc,k,k+1)`): the mark does not go with a position.
