# What comes from outside, and who lets it in

You need no Lyn to read this page. Each program here is complete, and what is below it is what it says: `lyn qa` runs them all.

## The problem

A program gets a text from outside: a form of a web page, a file, the answer of an AI. Then it uses it as the name of a file, or puts it in a command.
Whoever wrote that text now chooses the file or the command: `../../.ssh/authorized_keys`, `x; rm -rf /`. It is one of the oldest holes, and it is still
there, because nothing in the program tells a text that somebody sent from one that the programmer wrote. Both are text.

## The error

In Lyn they are not the same. What comes from outside is marked, and nobody has to write the mark. It goes along with the text into variables, lists and
other functions, and when it gets to a place that hurts there is no program:

```lyn
m/saver
i/ai

f/main()>U/io,fs,net{
  a:=ai.ask("http://127.0.0.1:11434/v1","llama3","","","A name for a file, and no more",60000)
  write_file(a.said,"hello")
}
```
```text
lyn: E340: `write_file` takes a path, and here it gets what `infer` guesses in ai.ask at std/ai.lyn: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn saver.main) at saver.lyn:6
```

It says where the text came from and where it got to. This is before the program runs, so the program is not slower.

The places that ask are six: the **path** of a file, the text of an **SQL** question, a **command** for a shell, the name of a **program**, the **HTML** of a page, and the
**address** that is asked for (`V[S,url]`): a server that fetches any address for anybody reads the machines of its own network for them.

## The fix

A function that looks at the text, and says in its head for what it is good after that. It is called a verifier. There are some ready in `std/verify.lyn`:

```lyn
m/saver
i/verify

f/save(name:S)>U/io,fs{
  file:=verify.below("/tmp",name)
  ?file==""{print(str_concat("no: ",name))}:{
    write_file(file,"hello")
    print(str_concat("written: ",file))
  }
}
f/main()>U/io,fs{
  // infer(..) marks a text as what an AI said
  save(infer("lyn_verify_hello.txt"))
  save(infer("../etc/passwd"))
}
```
```text
written: /tmp/lyn_verify_hello.txt
no: ../etc/passwd
```

Or you write your own. `V[S,path]` in the head is what makes it a verifier, and it is good for a path and for nothing else:

```lyn
m/own
f/report(name:Tn[S])>V[S,path]{
  ?str_contains(name,"/") or str_find(name,"report-")!=0{^"/tmp/report-none"}
  ^str_concat("/tmp/",name)
}
f/main()>U/io{
  name:=infer("report-7")
  print(report(name))
  r:=sh_eval(report(name))
}
```
```text
lyn: E341: `sh_eval` takes a command, and what it gets here was only verified as V[S,path]: what `infer` guesses in own.main at own.lyn:7 (in fn own.main) at own.lyn:9
```

## The ready ones

All of them give `""` when they say no. They do not end the program: a server must not end because somebody sent a bad name. And if you forget to look, `""` is
no file, no command and no SQL.

| `verify.` | For | It lets in | It does not look at |
|---|---|---|---|
| `one_path` `one_program` `one_shell` `one_sql` | each its use | one of the list that the program writes, and gives that one. **The strongest: use it when you can** | |
| `file_name(name)` | path | a name without folders: no `/ \ :`, no `..`, no `NUL` or `con.txt`, no point or `-` at its beginning | whether that file was there |
| `below(dir,way)` | path | a way that stays in `dir`, `a/b.txt` | links in that folder |
| `below_links(dir,way)` | path | the same, and follows each link to see where it goes | a link made after it looked; a hard link |
| `sql_name(which,name)` | SQL | any name of a table or column, with its quotes for `"postgres"`, `"mysql"` or `"sqlite"` | whether that person may see that column |
| `sql_int(text,least,most)` | SQL | a whole number between those two; one below 0 comes as `(-1)`, as `x-` and `-1` together would be a comment | |
| `sql(question,parts)` | SQL | puts what the others gave in each `{}` | quotes that you wrote around a `{}`: write none |
| `html_text(text)` | HTML | any text, between tags or in quotes | `<script>`, `<style>`, `on..=`, `style=`, `href=` |
| `html_attr(text)` | HTML | any text, in an attribute, also without quotes | the same |
| `web_address(places,url)` | address | an address of one of the places of the list: scheme, host and port | where that server sends next; which machine the name is |
| `address(places,url)` | HTML | the same, for `href=` and `src=` | the same |
| `html(page,parts)` `html_all(parts)` | HTML | put what the others gave in each `{}`, or one after another | |

A name of a column, which cannot go apart from the question. A **value** goes apart, always, and needs no verifier (`sql_ask`, `pg_ask`):

```lyn
m/songs
i/verify
f/question(column:S,many:S)>S{
  ^verify.sql("select * from songs order by {} limit {}",[verify.sql_name("postgres",column),verify.sql_int(many,1,100)])
}
f/main()>U/io{
  print(question(infer("year"),infer("10")))
  print(question(infer("a\"; drop table songs; --"),infer("10")))
  print(question(infer("year"),infer("10; drop table songs"))=="")
}
```
```text
select * from songs order by "year" limit 10
select * from songs order by "a""; drop table songs; --" limit 10
true
```

A page:

```lyn
m/page
i/verify
f/main()>U/io{
  name:=infer("<script>alert(1)</script>")
  print(verify.html("<p title=\"{}\">{}</p>",[verify.html_attr("a b"),verify.html_text(name)]))
  print(verify.address(["https://example.org"],infer("https://example.org@evil.org/"))=="")
}
```
```text
<p title="a&#32;b">&lt;script&gt;alert(1)&lt;/script&gt;</p>
true
```

**For a shell there is no function that puts quotes**, because none is right in every place of a command: what `'..'` protects by itself runs inside of `"$(..)"`. Put the text
beside the command, where the shell takes it as an argument and does not read it. That needs no verifier:

```lyn
m/count
f/main()>U/io{
  text:=infer("x; echo it runs")
  print(proc_run(["sh","-c","echo \"$1\"","sh",text],""))
}
```
```text
0|x; echo it runs
```

An argument that begins with `-` is still an option for many programs: write `--` before it.

## An agent

`lyn examples/agent.lyn` is an agent that does what an AI says, in 66 lines, and runs without network. In it an AI that was fooled asks for `rm -rf /` and for a file out of its folder.

## What it does not promise

- **That a verifier is well written.** It promises that nobody goes around it. A verifier that lets everything in after a useless question is compiled.
- **That what it lets in is what you want.** `below` lets an AI write any file of that folder, also a wrong text over a good file.
- **More places than those six.** It does not look at what is sent to a network, nor at what is written inside of a file.
- **What chose a value.** `?answer=="yes"{path="/a"}` lets the outside choose between two paths that the program wrote.
- **What another program does with it**: a file that is written and then run by somebody else, `ssh host COMMAND`, `find -exec`. The list of what is known to go around it is
  in [MARKS.md](MARKS.md), with the design.
