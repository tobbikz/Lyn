# Naming: one verb for each operation

The library uses one verb for each operation. The same work is not `read` in one module and `load` in another. This page writes the rule. It does not rename anything. A rename waits until the owner approves it.

## The rule

1. A public name of `std/` is a verb, or a verb and a noun (`read`, `read_file`, `int_or`).
2. One verb means one operation. A new public name uses the verb already chosen for that operation, not a synonym of it.
3. The verbs below come from a survey of the 823 public names of `std/` on this tree: 407 distinct first words. For each common operation the verb that already has the most names was chosen.
4. A name that uses a synonym today stays until the owner approves a rename. The table of exceptions lists those names. A new public name that uses a listed synonym, and is not on that list, is refused.
5. A name whose first word is not a listed synonym is free: `box`, `line`, `ask` and the rest of the survey stay as they are. The test does not freeze today's names.

## Operations

| Operation | Verb | Synonyms to avoid | Names today |
|---|---|---|---|
| make a collection, a handle or a value | `new` | `make`, `create` | `cache.new`, `omap.new`, `queue.new`, `rate.new`, `set.new` |
| release what `new` made | `free` | `drop` | `cache.free`, `deflate.free`, `net.free`, `omap.free`, `pattern.free`, `rate.free`, `set.free`, `unicode.free` |
| put a value in | `put` | `insert`, `add`, `set` | `cache.put`, `omap.put`, `queue.put`, `sys.put`, `tui.put`, `w32.put`, `x11.put` |
| take a value out for good | `remove` | `delete`, `unlink` | `cache.remove`, `omap.remove`, `set.remove`, `sys.remove_tree` |
| ask whether a value is there | `has` | `have`, `contains` | `omap.has`, `pattern.has`, `set.has`, `source.has` |
| how many | `size` | `len`, `length` | `cache.size`, `font.size`, `hash.size`, `omap.size`, `queue.size`, `set.size`, `unicode_data.size` |
| write bytes | `write` | `save` | `proc.write`, `sys.write` |
| start a handle | `open` | | `font.open`, `pack.open`, `sys.open`, `tls.open`, `w32.open`, `win.open`, `x11.open` |
| end a handle | `close` | | `net.close`, `proc.close`, `sys.close`, `w32.close`, `win.close`, `x11.close` |
| search | `find` | `search`, `look` | `dns.find`, `pattern.find`, `pattern.find_at`, `source.find` |
| take the contents of a document, a file or a stream | `read` | `load`, `fetch`, `get` | `csv.read`, `proc.read`, `schema.read`, `toml.read`, `x509.read`, `xml.read` |
| take the next item of a queue or a stream | `take` | `pop` | `queue.take`, `tls.take`, `tui.take` |

`open` and `close` have no synonym in `std/` today. They stay the verbs of those operations.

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
| `edit.set` | `set` | `put` |
| `w32.set_title` | `set` | `put` |
| `x11.set_title` | `set` | `put` |
| `sys.unlink` | `unlink` | `remove` |
| `net.have` | `have` | `has` |
| `tui.length` | `length` | `size` |
| `web.save` | `save` | `write` |
| `sys.look` | `look` | `find` |
| `schema.load` | `load` | `read` |
| `web.fetch` | `fetch` | `read` |
| `gui.get` | `get` | `read` |
| `queue.pop` | `pop` | `take` |

`csv.read`, `xml.read`, `toml.read` and `schema.read` already share `read` for a document. That is the rule kept.

## What a new name does

A new public name of `std/` may use a chosen verb, or a word that is not a listed synonym. It may not use a listed synonym unless it is added to the exceptions with the reason. `tests/dogfood/names_rule.lyn` reads this page: the operations, the synonyms and the exceptions. It fails when a public name uses a listed synonym and is not an exception. It does not keep a copy of today's 823 names.

Nothing was renamed in this change.
