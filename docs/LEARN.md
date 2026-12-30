# Learn: repair a broken program (#958)

`lyn learn` is a set of short lessons in English and Spanish. Each lesson writes a broken program. You repair it in that file until `lyn learn N --check` sees the output the lesson asks for. Progress is kept only then. `--erase` forgets it. It works without internet.

```bash
lyn learn
lyn learn 1
lyn learn 1 --hint
lyn learn 1 --check
lyn learn --es
lyn learn --erase
```

`lyn learn` printed:

```
[ ] Lesson 1: print needs the closing parenthesis
[ ] Lesson 2: a text is written in quotes
[ ] Lesson 3: print needs the /io effect
[ ] Lesson 4: there is no %, the remainder is a-a/b*b
[ ] Lesson 5: there is no xs[i], use get(xs,i)
not tried with three people yet
```

The hint is printed only with `--hint`. The lessons live in `std/lessons.lyn`. `tests/dogfood/learn_lessons.lyn` reads that same source, checks that every broken program fails and every solution passes. `tests/cmd/learn_one.lyn` runs the command.

This was not tried with three people who do not know Lyn.
