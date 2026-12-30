# Limits

**Limits.** These are the limits the tree has today. A limit that an open issue asks to break stays until that issue lands.

| Limit | What happens | Issue |
|---|---|---|
| Machines | x86_64 only, Linux and Windows. macOS waits for the runtime port | [#1123](https://github.com/tobbikz/Lyn/issues/1123) |
| A text | A text ends at its first NUL byte | [#1126](https://github.com/tobbikz/Lyn/issues/1126) |
| Recursion | `recursion_limit_get()` is 1,024. Past it the program ends with `E506: recursion limit`. `recursion_limit(n)` raises it. A last call to itself becomes a loop, so a deep tail case ends with the answer: `down(200000,0)` printed `200000`. A call that is not the last step still meets the limit | [#1015](https://github.com/tobbikz/Lyn/issues/1015) · [#1132](https://github.com/tobbikz/Lyn/issues/1132) |
| Nesting | More than 20,000 things one inside of the other ends with `E324` | |
| `@fuel` | More than 4095 calls deep ends with `E504` | |
| A function | More than 2000 variables, or no room for its code, ends with `E518` | |
| XML and YAML | Both stop at 256 levels one inside the other | |
| Quantum | The simulator takes up to 3 qubits. More ends with `E545` | |
| What comes from outside | It stays marked until a verifier lets it through. [Marks](../MARKS.md) | |
| Memory | `LYN_MEM_LIMIT=BYTES` ends with `E508` when the heap would grow past that size. [Memory](../MEMORY.md) | [#779](https://github.com/tobbikz/Lyn/issues/779) |
| Windows | TLS on Windows looks at the certificates each time. A path longer than 260 characters works in Lyn commands | [#909](https://github.com/tobbikz/Lyn/issues/909) · [#1034](https://github.com/tobbikz/Lyn/issues/1034) |
| A budget | A step limit, a memory limit, and a time limit for generated code are not there yet | [#871](https://github.com/tobbikz/Lyn/issues/871) · [#935](https://github.com/tobbikz/Lyn/issues/935) |

## How to see them

`lyn tests/dogfood/limits_shown.lyn` shows three of these limits and prints:

```text
NUL: a file of 5 bytes, ab NUL cd, is read as "ab"
recursion: the limit is 1024, down(1000) gives 1000, down(1100) ends with E506, and with recursion_limit(3000) it gives 1100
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
