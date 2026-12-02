# Web host subset (closed by design)

`lync --web` emits a browser HTML/JS host. It is **not** a full Lyn runtime.

## Rejected (clear compile error)

- `tui_*` / games surface
- `http_get` / net
- `join` / channels / most async task bridging
- `read_file` / `write_file`
- quantum / REA builtins

## Available

- Core control flow, records/enums (limited), strings/lists/maps (JS)
- UI helpers that map to DOM (`page_title`, `heading`, `text`, …)
- Float literals emit JS numbers

This closes dogfood hole #5: no silent JS stubs — unsupported surface **hard-errors** at emit.
