# Time capsule (#984)

A check that has to be looked at again on a day is written in the code, where it is:

```
/// @capsule 2027-01-10 the rate of the tax office changes in January
```

`/// @capsule`, a day `YYYY-MM-DD`, and the reason. The `@` keeps an ordinary doc comment that begins `/// capsule ` from being read as one. When the day comes, `lyn --check` says it, as a notice on stderr, not an error:

```
$ lyn --check a.lyn
notice: a.lyn:4: the capsule of 2020-01-01 has come: is the old address still used? (not an error; lyn capsule lists them all)
check ok
```

The check goes on, says `check ok` and ends with 0. The same `--check` looks at every module the compiler loaded. A day that is no day, a capsule without a reason, or `$LYN_DATE` that is no day, is an error:

```
$ lyn --check bad/c.lyn
lyn: bad/c.lyn:2: 2023-02-29 is not a day (YYYY-MM-DD)
lyn: bad/c.lyn:3: no reason after 2026-12-01
```

#949 is the other one: code that expires is refused after its day.

## One command lists them all

`lyn capsule [--date YYYY-MM-DD] [--] PATH..` reads every `.lyn` under the files and folders (not `target` nor `.git`), does not follow a symlink loop twice, and lists each capsule by its day, with its place, its reason and what is left. A tab in the reason stays:

```
$ lyn capsule .
2020-01-01  ./a.lyn:4  is the old address still used?  (has come: 2551 days ago)
2024-02-29  ./sub/b.lyn:2  a day that is  (has come: 1031 days ago)
2027-01-10  ./a.lyn:2  the rate of the tax office changes in January  (in 15 days)
3 capsules, 2 have come, 0 wrong (the day is 2026-12-26, from LYN_DATE)
```

A capsule that has come is a notice here too: it ends with 0. A day that is not one (`2023-02-29`, `2026-13-01`) or a capsule without a reason is `wrong`, with its place, and then it ends with 1:

```
bad/c.lyn:2: wrong: 2023-02-29 is not a day (YYYY-MM-DD)
bad/c.lyn:3: wrong: no reason after 2026-12-01
```

## The day, and tests

The day is `--date`, or `$LYN_DATE`, or else the day of the clock of this computer (its time zone). The summary says which one it was. Tests give a fixed day, so that they say the same tomorrow: `LYN_DATE=2026-12-26`. An invalid `LYN_DATE` is an error; it does not hide notices.

## How `--check` sees them

After the types, `lyn --check` runs `tools/aftercheck.lyn`. It refuses an import the file does not use, and a loop whose body can never run. It warns when a line gives a value and nobody looks at it. When a loaded module has a line that begins with `/// @capsule ` or `/// @conf `, it runs `tools/aftermarks.lyn`, which reads those markers. `--check` is the compiler, not a `--alone` program: `aftercheck.lyn` is read from `LYN_ROOT`, as `tools/cmd` is. The compiler keeps a saved `aftercheck` beside itself, and builds it again when `aftercheck.lyn`, `std/sys.lyn`, `std/proc.lyn` or the compiler is newer. One build runs at a time. The build writes nothing to the output of `--check`. A module already read is kept beside that saved checker, with its mtime, its size and a sum of its text, and is read again only when the file changed. It is not one of `im_tools` (`fetch`, `markup`, `gui`), which a running program starts. If `tools/aftercheck.lyn` is not on disk, or fork or readlink fails, `--check` fails. The notice itself is Lyn: `std/capsule.lyn`.

Test: `tests/cmd/capsule_one.lyn`.
