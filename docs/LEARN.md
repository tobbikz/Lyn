# Learn: repair a broken program (#958)

`lyn learn` is a set of short lessons in English and Spanish. Each lesson writes a broken program and shows it. You repair it in that file until `lyn learn N --check` sees the output the lesson asks for. Progress is kept only then. `--erase` removes the lesson files and the progress, and leaves any other file in the work folder. It works without internet.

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
[ ] Lesson 1: the first number
[ ] Lesson 2: a greeting
[ ] Lesson 3: a short word
[ ] Lesson 4: what is left
[ ] Lesson 5: one of three numbers
```

`lyn learn 1` printed:

```
Lesson 1: the first number
A call holds its values in parentheses. Repair the program until it prints 1.
the program:
m/one
f/main()>U/io{
  print(1
}

file: /home/tobbikz/.local/share/lyn/learn/work/lesson1.lyn
when you have repaired it: lyn learn 1 --check. Ask for the hint with lyn learn 1 --hint
```

`lyn learn 1 --es` ends with `cuando lo hayas arreglado: lyn learn 1 --es --check. Pide la pista con lyn learn 1 --es --hint`.

The hint is printed only with `--hint`. The titles do not give the answer. The lessons live in `std/lessons.lyn`. `tests/dogfood/learn_lessons.lyn` reads that same source, checks that every broken program fails and every solution passes, and printed `broken lessons fail and solutions pass: 5 cases, 0 wrong`. `tests/cmd/learn_one.lyn` printed:

```
lesson shows the broken program and the real number: 4 cases, 0 wrong
hint only on request and progress only after a pass: 4 cases, 0 wrong
spanish titles do not give the answer: 2 cases, 0 wrong
erase removes lesson files and keeps other files in work: 2 cases, 0 wrong
unknown option ends nonzero: 1 case, 0 wrong
spanish commands keep --es and the list does not say untried: 3 cases, 0 wrong
```

This was not tried with three people who do not know Lyn.
