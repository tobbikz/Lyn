# Source: a program read as text, and copies that are watched

`std/source.lyn` reads a Lyn program from its text, with no parser of the compiler: what the commands that look at programs need (`lyn reach`,
`lyn sabotage`, `lyn shrink`, `lyn forget`, `lyn words`, `lyn vote`..). Texts and notes are made blanks first (`source.code`), so a `print(`
inside `"..."` or after `//` is not a call.

| Function | Gives |
|---|---|
| `code(line)` | the line, with what is in texts and notes as blanks: the same length |
| `names(code)`, `uses(code,v)` | the names in it; true when v is one of them |
| `calls(code)`, `call_name(c)`, `call_parts(c)` | the calls, each with its name and what it is given |
| `assigned(code)` | `name\tvalue` for each `name:=value` and `name=value` of the line |
| `functions(text)` | `name\tpublic\tparams\ttypes\treturns\teffects\tfirst\tlast`; `fn_name`, `fn_params`, `fn_types`, `fn_returns`, `fn_effects`, `fn_first`, `fn_last`, `fn_verifier` |
| `find(fns,name)`, `owner(fns,line)`, `text_of(text,f)` | a function by its name; the one that has a line; its lines |
| `graph(text)` | `name\tcallee,callee` for each function |
| `bound(code)` | `name\tvalue` for each `%name~value{` and each `Some(name)>`, `Ok(name)>`, `Err(name)>` of a `#value{` |
| `follow(path,text,fn,v,paths,texts)` | where the name v of fn goes, through assignments, loops, matches, calls, returns, a file written and read with the same path text, and another module: `value`, `call`, `returns`, `back`, `verified`, `place`, each with its file and line |
| `swap(text,names,before,tag)` | each call `name(..)` of names is `before`+`name(..)`; with tag, `"fn:line"` goes first |
| `with_effects(text,more)` | each head says the effects more too |
| `noted(text,kit)`, `taking(text,kit)` | each function calls `kit.enter("name"); ` first; the text takes `i/kit` in a line at its end |
| `blank_idle(dir,text)`, `blank_file(path)` | an import the text no longer uses becomes an empty line, so the line numbers stay |
| `note(s)`, `enter(name)` | a line at the end of `$LYN_TRACE`; nothing without it |

A watched copy keeps the line numbers of the program: `taking` adds its line at the end, and an import the copy no longer uses becomes an empty line. It passes `--check` and gives
the same output (`tests/cmd/source_one.lyn`).

What it does not see: a function given as a value, and a call made from a text (`proc.run([lyn,...])`).
