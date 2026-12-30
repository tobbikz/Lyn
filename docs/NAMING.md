# Naming: one verb for each operation

The library uses one verb for each operation. The same work is not `read` in one module and `load` in another. This page writes the rule. It does not rename anything. A rename waits until the owner approves it. **The owner has not approved this page.** Until that yes, a live scan of `std/` is advisory: `tests/dogfood/names_rule.lyn` prints a `qa-note:` line for a name that would break the rule, and does not fail.

## The rule

1. A public name of `std/` is a verb, or a verb and a noun (`read`, `read_file`).
2. One verb means one operation. A new public name uses the verb already chosen for that operation, not a synonym of it.
3. The verbs below come from a survey of the public names of `std/` on this tree. For each common operation the verb that already has the most names was chosen.
4. A name that uses a synonym today stays until the owner approves a rename. The table of exceptions lists those names. After approval, a new public name that uses a listed synonym, and is not on that list, is refused. Until then the live scan only notes it.
5. A name whose first word is not a listed synonym is free: `box`, `line`, `ask` and the rest of the survey stay as they are. The test does not freeze today's names.
6. `get` and `set` are for a collection. `read` and `write` are for a file or a document. They are not synonyms of each other.

## Operations

| Operation | Verb | Synonyms to avoid | Names today |
|---|---|---|---|
| make a collection, a handle or a value | `new` | `make`, `create` | `cache.new`, `omap.new`, `queue.new`, `rate.new`, `set.new` |
| release what `new` made | `free` | `drop` | `cache.free`, `deflate.free`, `net.free`, `omap.free`, `pattern.free`, `rate.free`, `set.free`, `unicode.free` |
| put a value in | `put` | `insert`, `add` | `cache.put`, `omap.put`, `queue.put`, `sys.put`, `tui.put`, `w32.put`, `x11.put` |
| take a value of a collection | `get` | | `gui.get` |
| set a value of a collection | `set` | | `edit.set`, `w32.set_title`, `x11.set_title` |
| take a value out for good | `remove` | `delete` | `cache.remove`, `omap.remove`, `set.remove`, `sys.remove_tree` |
| ask whether a value is there | `has` | `have`, `contains` | `omap.has`, `pattern.has`, `set.has`, `source.has` |
| how many | `size` | `len`, `length` | `cache.size`, `font.size`, `hash.size`, `omap.size`, `queue.size`, `set.size`, `unicode_data.size` |
| read a file, a document or a stream | `read` | `load` | `csv.read`, `proc.read`, `schema.read`, `toml.read`, `x509.read`, `xml.read` |
| write a file or a stream | `write` | | `proc.write`, `sys.write` |
| start a handle | `open` | | `font.open`, `pack.open`, `sys.open`, `tls.open`, `w32.open`, `win.open`, `x11.open` |
| end a handle | `close` | | `net.close`, `proc.close`, `sys.close`, `w32.close`, `win.close`, `x11.close` |
| search | `find` | `search` | `dns.find`, `pattern.find`, `pattern.find_at`, `source.find` |
| take the next item of a queue or a stream | `take` | `pop` | `queue.take`, `tls.take`, `tui.take` |

`open`, `close`, `get` and `set` have no synonym listed. They stay the verbs of those operations.

Words that look close, and are not listed as synonyms, stay free: `look`, `unlink`, `fetch`, `save`. They do not yet mean one operation in `std/`.

## Names that break it today

These stay. The test allows them by name. A rename waits for the owner.

| Name | Synonym | Chosen verb |
|---|---|---|
| `edit.make` | `make` | `new` |
| `host.make` | `make` | `new` |
| `pattern.make` | `make` | `new` |
| `sys.create` | `create` | `new` |
| `cff.drop` | `drop` | `free` |
| `tui.drop` | `drop` | `free` |
| `edit.insert` | `insert` | `put` |
| `set.add` | `add` | `put` |
| `net.have` | `have` | `has` |
| `tui.length` | `length` | `size` |
| `schema.load` | `load` | `read` |
| `queue.pop` | `pop` | `take` |

`csv.read`, `xml.read`, `toml.read` and `schema.read` already share `read` for a document. That is the rule kept.

## What a new name does

A new public name of `std/` may use a chosen verb, or a word that is not a listed synonym. After the owner approves this page, it may not use a listed synonym unless it is added to the exceptions with the reason. Until then, `tests/dogfood/names_rule.lyn` reads this page and prints `qa-note:` for a live name that uses a listed synonym and is not an exception. It does not keep a copy of today's names, and it does not fail the suite for those notes.

Nothing was renamed in this change. Other open changes may still add names such as `conf.load`.
