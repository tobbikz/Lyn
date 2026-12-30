# Naming: one verb for each operation

The library uses one verb for each operation. The same work is not `read` in one module and `get` in another. This page writes the rule. It does not rename anything. A rename waits until the owner approves it.

`docs/NAMES.md` is another page. This one is the naming rule of #810.

## The rule

1. A public name of `std/` is a verb, or a verb and a noun (`read`, `read_file`, `int_or`).
2. One verb means one operation. A new public name uses the verb already chosen for that operation.
3. The verbs below come from a survey of the 823 public names of `std/` on this tree (`lyn tests/dogfood/names_rule.lyn`).
4. A name that breaks the rule today stays until the owner approves a rename. The test lists those names. A new public name that is not on that list has to keep the rule.

## Verbs of taking a value

| Verb | Operation | Names today |
|---|---|---|
| `read` | Take the contents of a text, a file or a stream as a document or as bytes | `csv.read`, `xml.read`, `toml.read`, `schema.read`, `proc.read`, `x509.read` |
| `load` | Read a file and parse it | `schema.load` |
| `get` | Take one item by key or index | `gui.get`; the language has `get` and `map_get` |
| `look` | Metadata of a path, without the contents | `sys.look` |
| `fetch` | Take a page from the network | `web.fetch` |
| `open` | Start a handle | `sys.open`, `font.open`, `tls.open`, `pack.open`, `x11.open`, `win.open`, `w32.open` |
| `take` | Remove from a queue or a stream | `queue.take`, `tls.take`, `tui.take` |
| `find` | Search | `dns.find`, `pattern.find`, `source.find` |
| `lines` | The lines of a file or of the standard input | `sys.lines` |

## Names that break it today

These stay. The test allows them by name. A rename waits for the owner.

| Name | Breaks the rule because |
|---|---|
| `schema.load` | Parses a schema from a text, as `schema.read` already does: two verbs for one operation |
| `gui.get` | Takes a value by key, as `map_get` and the language `get` do, in a GUI kit |
| `x509.read` | Reads bytes at an offset, not a document; `read` is the verb of a document |
| `proc.read` | Reads from a handle; `read` is also the verb of `csv.read` |
| `sys.look` | Takes metadata; `look` is used only here |
| `web.fetch` | Takes a page; `fetch` is used only here, which is right if `read` stays for documents |
| `pattern.find_at` | Same operation as `pattern.find`, with a place |
| `source.find` | Takes a function by name from a list, which `get` would also say |

`csv.read`, `xml.read`, `toml.read` and `schema.read` already share `read` for a document. That is the rule kept.

## What a new name does

A new public name of `std/` uses a verb of the tables of this page, or it is added to the list of exceptions with the reason. `tests/dogfood/names_rule.lyn` fails when a new public name uses a verb the rule does not have and the list does not name it.

Nothing was renamed in this change.
