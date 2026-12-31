# Core

**Core.** `lyn file.lyn`, `lyn --check`, and `lyn --aot` are the core: a program runs, the marks are checked, and `--aot` writes one binary. **Experimental.** The GUI, `lyn harness`, the pack kernels, and the benchmark table are there, and they are not the first minute. Early and experimental — not for production.

```mermaid
flowchart LR
  File["a .lyn file"] --> Check["lyn --check"]
  File --> Run["lyn FILE"]
  File --> Aot["lyn --aot"]
  Check --> Seen[check ok, or an error]
  Run --> Code[machine code in the process]
  Aot --> Bin["--aot: one file"]
```

## Compile & run

Each function becomes machine code at its first call. There is no interpreter and no virtual machine.

| Mode | Command | What it does |
|------|---------|------|
| **run** | `lyn file.lyn [ARG...]` | Runs it. Machine code is made in the process |
| **check** | `lyn --check file.lyn` | Reads the types and the effects. Does not run. A name with no value, a constant index outside a written list, and a written division by zero are errors here. A range, an index, `@pre` or `@post` that the text decides is `proved`, `failed`, or `checked at run time` ([Prove](../PROVE.md)). `lyn --check --json file.lyn` prints the mistakes as JSON |
| **fmt** | `lyn --fmt file.lyn` | Puts the spaces and the indent in order. It keeps comments and the line breaks between items, and drops empty lines at the end. `--compact` drops every empty line. `lyn --fmt` of a folder writes each `.lyn` file in that folder; a file that is already formatted keeps its bytes. `lyn --fmt --check FILE` or a folder says which `.lyn` files would change, and writes nothing: 0 when none would, 1 when one would, 2 when a path could not be checked, and it names each of those files. Hidden folders and `target` are skipped. `tests/dogfood/limits_shown.lyn` shows the format |
| **AOT** | `lyn --aot in.lyn -o bin` | Writes one file that needs nothing else |
| **as** | `lyn as -o out a.S b.S` | Assembles and links x86-64 |
| **harness** | `lyn harness FILE` | One `lyn_intent` line. Prose ends with `E540`, the error for prose or Markdown where a `lyn_intent` line is wanted ([Errors](../ERRORS.md)) |
| **hot-patch** | `lyn --hot-patch base patch` | Says whether each function keeps the type it gives. It does not reject a patch that adds an effect, or one that changes a parameter from `S` to `Tn[S]`. Both of those printed `hot-patch ok: 1 functions change, 0 are new` |

```bash
lyn examples/print.lyn
lyn --check examples/print.lyn
lyn --aot examples/print.lyn -o /tmp/hi && /tmp/hi
```

The run printed `hello from lyn`, `hello Lyn`, `sum: 5`, `interpolation: one and 2`, `literal braces: {x}`, and `true 42 [1,2,3]`. The check printed `check ok`. `--aot` printed `aot examples/print.lyn → /tmp/hi (one file: its code and our runtime, no cc)` and wrote a file of 644992 bytes. `/tmp/hi` printed the same six lines.

`lyn harness` of a file with one `{"li":1,"k":"w.ping","c":1,"r":"U","b":"-","f":"a"}` line printed the same line.

`lyn --fmt --check` of a file that was already formatted ended with 0 and wrote nothing. Of `dirty.lyn` with `print(1)` on one line it printed `dirty.lyn` and ended with 1; the bytes of the file stayed the same. Of a missing `none.lyn` it printed `fmt: none.lyn` and ended with 2.

## Layout

| Path | Role |
|------|------|
| `src/front/` | Lex, parse, check. The front is `src/front fe.S` |
| `src/host/x86_64/jit.S` | Machine code from the parsed program |
| `src/host/x86_64/core/` | System calls, memory, heap, text, numbers, time |
| `src/host/` | The entry, the debugger, the tests, the collector |
| `src/lang/` | `.lyn` over the host calls |
| `std/` | The kits |
| `examples/` | Short programs: one language feature or one kit of `std/` each |
| `tools/cmd/` | One file for each `lyn NAME` |

**Lyn first.** New work goes in `.lyn`. The assembly of `src/front` and `src/host` is changed only when necessary, and moves to Lyn piece by piece ([#863](https://github.com/tobbikz/Lyn/issues/863)). See rule 2 of [CONTRIBUTING.md](../../CONTRIBUTING.md).

`lyn new NAME` writes a project, or writes nothing if `NAME` is already there. `lyn new hello` wrote `README.md`, `main.lyn`, `src/greet.lyn`, `tests/greet.lyn`, and `tools/hello.lyn`. The run printed `hello, world`. The check printed `check ok`.

`lyn code examples/print.lyn main` printed `print.main, 1889 bytes` and `examples/print.lyn:6`. It prints the bytes of the machine code in hexadecimal, without the names of the instructions.

## What ships

| | Today |
|---|---|
| Language | `.lyn`, then parse, check, and machine code. `wrapping_add`, `wrapping_sub` and `wrapping_mul` wrap; `+` still gives `E513` |
| Law | Effects, `@pre`, `@post`, `@fuel`, and the marks |
| Wire | `lyn harness`. Prose ends with `E540` |
| Runtime | Assembly in `src/front` and `src/host`. Memory is collected: [MEMORY.md](../MEMORY.md) |
| Network | TCP, TLS, and HTTP in `std/`: [NETWORK.md](../NETWORK.md) |
| Lower | `lyn FILE` in the process. `--aot` writes one file |
