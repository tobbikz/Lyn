# Save with a version (#990)

Two people can save the same data, and the later save can hide the earlier one. Data that is read to be changed keeps its version. Saving over a newer one is an error, not a silent loss.

```
$ lyn save row 0 first
saved 1
$ lyn save row 0 second
save: the file is 1 and the save is 0
old first
new second
$ lyn save row 1 third
saved 2
```

The file is the version on the first line and the text after it. `lyn save FILE VERSION TEXT` writes only when VERSION is still the one on the file. The check and the write are one step, under a lock of `FILE.lock`. Two processes that save at once lose no change: one is `saved 1`, the other is the error with both values. `tests/cmd/save_one.lyn` starts two real processes.

`std/save.lyn`: `save.read(path)` gives `[version, text]`, and `save.put(path, version, text)` is the same check and write.

Test: `tests/cmd/save_one.lyn`.
