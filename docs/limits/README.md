# Limits

**Limits.** These are the limits the tree has today. A limit that an open issue asks to break stays until that issue lands.

| Limit | What happens | Issue |
|---|---|---|
| Machines | x86_64 only, Linux and Windows. macOS waits for the runtime port | [#1123](https://github.com/tobbikz/Lyn/issues/1123) |
| A text | A text has no byte 0. A file, a `\u0000` of json or a `str_chr(0)` with one is an error, and nothing is lost in silence. `read_bytes` and `bytes` are for what is no text | [#1126](https://github.com/tobbikz/Lyn/issues/1126) |
| Recursion | The stack is the limit, 8 MB in most of Linux and 16 MB in Windows. There `down` below goes about 230,000 calls deep, and 15,000 with `LYN_OPT=0`. Past it the program ends with `E506: recursion limit`, which says how many calls there were. `ulimit -s` changes it (256 MB at most count). `recursion_limit(n)` sets a smaller one, `recursion_limit_get()` is 0 when there is none. A last call to itself becomes a loop, and has no limit: `down(200000,0)` printed `200000` | [#1015](https://github.com/tobbikz/Lyn/issues/1015) · [#1132](https://github.com/tobbikz/Lyn/issues/1132) |
| Nesting | More than 20,000 things one inside of the other ends with `E324` | |
| `@fuel` | More than 4095 calls deep ends with `E504` | |
| A function | More than 2000 variables, or no room for its code, ends with `E518` | |
| XML and YAML | Both stop at 2,048 levels one inside the other, a third of what the stack holds | |
| Quantum | The simulator takes up to 3 qubits. More ends with `E545` | |
| What comes from outside | It stays marked until a verifier lets it through. [Marks](../MARKS.md) | |
| Memory | `LYN_MEM_LIMIT=BYTES` ends with `E508` when the heap would grow past that size. [Memory](../MEMORY.md) | [#779](https://github.com/tobbikz/Lyn/issues/779) |
| Windows | TLS on Windows looks at the certificates each time. A path longer than 260 characters works in Lyn commands | [#909](https://github.com/tobbikz/Lyn/issues/909) · [#1034](https://github.com/tobbikz/Lyn/issues/1034) |
| Code of others | `lyn guest` gives it only the effects that you grant, and a limit of steps, memory and time. Linux only. [What is not isolated](../GUEST.md#what-is-not-isolated) | [#871](https://github.com/tobbikz/Lyn/issues/871) · [#935](https://github.com/tobbikz/Lyn/issues/935) |

## How to see them

`lyn tests/dogfood/limits_shown.lyn` shows three of these limits and prints:

```text
NUL: a file of 5 bytes, ab NUL cd, is an error with its place
recursion: down(1000) gives 1000 and down(10000) gives 10000, without end it is E506, and with recursion_limit(500) down(1000) is E506
fmt: the line breaks between items stay
a Tn through a list: refused at a file, SQL, a command and a page
a Tn through a record: refused at a file, SQL, a command and a page
a Tn through a closure: refused at a file, SQL, a command and a page
a Tn through another name: refused at a file, SQL, a command and a page
the same ways with a text of the program: accepted
the pages name this test: 0 missing
```

`lyn tests/dogfood/553_recursion_limit.lyn` is a program of six lines that calls itself without end and stops with `E506: recursion limit`.

The page that asks for the limits to be written clearly is [#895](https://github.com/tobbikz/Lyn/issues/895).

**What a release does not break.** There is no such promise yet.
