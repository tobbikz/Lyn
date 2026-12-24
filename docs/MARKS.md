# Marks: Tn, Inf and V (#833)

What the owner approved on 2026-12-24. This is the design; `docs/BUILTINS.md` says what is there today.

1. **What comes from outside is born marked, and nobody writes it.** `Tn`: files, the network, the standard input, what other programs and data bases
   answer. `Inf`: what an AI answers, or a guess. `args` and `env_get` are not marked: who starts the program has those permissions already.
2. **The mark follows the value by itself**: through joins, cuts, lists, maps, records, closures and calls of functions that say `S` and not `Tn[S]`.
   What is made of a `Tn` and something else is `Tn`. When `--check` cannot know, the value counts as marked: it never says that something is good
   without knowing it. A program that sends nothing of outside to a place that hurts does not change.
3. **Only the places that hurt ask**: the path of a file, SQL, a command or the name of a program, HTML. The error says what was wanted, where the value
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
  name:=get(web.fetch("GET","http://a/name",[],"",5000),1)
  write_file(name,"x")              // E340: a path, and it comes from `ffi_str` in net.text
  write_file(file_name(name),"x")   // good
  r:=sh_eval(file_name(name))       // E341: it was verified as V[S,path]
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
- **The mark goes** with what a value is made of, a number too (`str_int`). It does not go with what chose it: a condition, a position, a length. `?s=="a"{x="b"}` gives `"b"`, that
  the program wrote.
- **A verifier** says no with `assert(..)` or `@pre{..}`, that end the program, or gives something else that is good. It may give its own argument: what it gives is good for that use, whatever it is
  made of. With `x:V[S,path]` a function asks for one; what the program wrote is good for it too. One that has no condition and works nothing out is `E342`.
- **`sys.below(dir,way)`** is the one for names of files: nothing out of `dir`. In Windows that is more: no `\`, no `:`, no name that ends in a
  point or a space, no `NUL` or `con.txt`. `sys.stays(way)` says it without ending the program. It does not look at links. `sys.beside(path,".part")` is the one for what is written first beside a path that is good.

What goes around it, and is not seen: a shell whose name, or whose `-c`, is not written in the program (`env_get("SHELL")`), or that came out of a list that was copied thing by thing;
a shell that the program starts by itself (`ssh host COMMAND`, `find -exec`), and a file that is written and then given to `sh`; `setenv` and then `env_get`; a program that sends SQL or HTML by a connection of its own, as there is no function of the language there to ask (a
function of that program with `q:V[S,sql]` in its head does); and `ffi_call` of an address that was read from memory.
