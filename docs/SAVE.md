# Save with a version (#990)

Two people can save the same data, and the later save can hide the earlier one. Data that is read to be changed keeps its version. Saving over a newer one is an error, not a silent loss.

```
$ lyn save row 0 first
saved 1
$ lyn save row 0 second
save: the file is 1 and the save is 0
the file has first
this save has second
$ lyn save row 1 third
saved 2
```

The file is the version on the first line and the text after it. `lyn save FILE VERSION TEXT` writes only when VERSION is still the one on the file. `lyn save FILE VERSION --file PATH` takes the text from a file, `lyn save FILE VERSION --stdin` from the standard input, and `lyn save --version FILE` prints the version. Extra arguments and a VERSION that is not a number end with 2. Errors go to stderr.

The check and the write are one step, under a lock of `FILE.lock`. The new text is written beside the file and renamed onto it. An empty file, or one without a version on its first line, is an error: it is not treated as version 0. A missing file is version 0.

`std/save.lyn`: `save.read(path)` gives `Ok` of `[version, text]`, `save.version(path)` the number, and `save.put(path, version, text)` is the same check and write. A conflict is an `Err` that shows both values, so a program can retry. The lock helper is `sys.lock` and `sys.unlock` in `std/sys.lyn`.

`tests/cmd/save_one.lyn` starts several writers that each increment a counter many times, with retry, and checks the final count.

Test: `tests/cmd/save_one.lyn`.
