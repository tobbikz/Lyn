# JSON

`json_read` gives a value of a type, or says what is wrong and where. `json_stringify` writes a value.

```lyn
r/Tag{name:S}
r/Note{title:S done:B tags:L[Tag] due:Option[S]}

f/look(text:S)>U/io{
  #json_read(text,Note){
    Ok(n)>{print(str_join([n.title," ",str_int(len(n.tags))],""))}
    Err(e)>{print(e)}
  }
}
f/main()>U/io{
  look("{\"title\":\"milk\",\"done\":false,\"tags\":[{\"name\":\"home\"}]}")
  look("{\"title\":\"milk\",\"tags\":[]}")
  look("{\"title\":7,\"done\":false,\"tags\":[]}")
  look("{\"title\":\"milk\",\"done\":false,\"tags\":[{\"name\":\"home\"},{}]}")
  look("[1]")
  look("{\"title\":")
  print(json_stringify(Note{title:"milk" done:true tags:[] due:None}))
}
```
```text
milk 1
done: it is not there
title: it has to be S, and it is I
tags[1].name: it is not there
it has to be Note, and it is a list
it is not JSON
{"title":"milk","done":true,"tags":[],"due":null}
```

The second argument is a type, as it is written in a head, and it begins with a capital letter: `json_read(text,L[I])`, `json_read(text,M[S,Note])`. In the easy form it is `json_read(text, Note)` and `json_read(text, list<int>)`.

## What each type takes

| Type | JSON |
|---|---|
| `S` `B` | a text, `true` or `false` |
| `I` | a whole number of 64 bits. `1.0` and a longer one are not |
| `F` | any number. `1` is the `F` 1.0 |
| `L[T]` | a list, each one of them a `T` |
| `M[S,T]` | an object, each value a `T` |
| `Option[T]` | `null` is `None`. The field may not be there: it is `None` too |
| a record | an object with its fields, in any order |
| `Json` | anything, as `json_parse` gives it. `L` and `M` alone are lists and maps of that |

- A field that the record does not have is left out, and nobody says it: who sends more than before does not break who reads.
- Of two fields with one name the last one counts, as in `json_parse`.
- The text has to be JSON as RFC 8259 writes it, as for `json_ok`.
- The first thing that is wrong ends it. The order is that of the fields of the record.
- An enum, a function, a `Result`, a `V` and a record with `[T]` cannot be read: `--check` says `E335`.
- 20,000 lists and objects one inside of the other are the limit.

## What comes from outside stays so

A value that came from outside is `Tn` after `json_read` too, each field of it and the `Err`: having the type `S` says nothing of what the text will do in a path or in SQL. A [verifier](VERIFY.md) lets it through for one use.

```lyn
m/notepath
i/net
r/Note{file:S}
f/main()>U/io,fs,net{
  #json_read(net.line(net.reader(0,2000)),Note){
    Ok(n)>{print(read_file(n.file))}
    Err(e)>{print(e)}
  }
}
```

`lyn --check notepath.lyn` ends with `E340`.

## Without a type

`json_parse(text)` gives any value: `map_at(v,"title")` is a field (`v["title"]` in the easy form), and the program stops with `E515` when it is not there. `map_or(v,"title","")` gives another value then, and `map_get(v,"title")` gives `None`, or `Some(None)` when it is `null`. `get(v,0)` is the first of a list. And [MATCH.md](MATCH.md) opens it. A text that is no JSON gives `None`, as `null` does, so `json_ok(text)` goes first. It is for JSON whose form nobody knows before.

`tests/dogfood/json_records.lyn` checks this page.
