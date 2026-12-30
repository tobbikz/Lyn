# A file keeps its line ends (#1041)

`ends.of(path)` is `LF`, `CRLF`, `mixed`, or `none`. `ends.require(path, want)` is true when the file has those line ends. A mismatch prints `line ends changed: NAME has GOT, wanted WANT` and gives false. NAME is the file name.

`lyn cat` of a file written with LF wrote LF back. The same for CRLF. On `main` `41dc531`, `lyn cat` of a CRLF file still had the bytes `a \r \n b \r \n`.

`tests/dogfood/line_ends.lyn` printed:

```text
LF kept
CRLF kept
line ends changed: want_crlf.txt has LF, wanted CRLF
mismatch names the file
windows LF kept
windows CRLF kept
```

The Windows lines came from `lyn build --windows` and `lyn cat` under Wine. The test takes `WINE`, then `/usr/bin/wine`, then a Wine under `$HOME/.local/share/lutris/runners/wine`. This run used that last one.
