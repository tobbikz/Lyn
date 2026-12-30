# Core

**Core.** `lyn file.lyn`, `lyn --check`, and `lyn --aot` are the core: a program runs, the marks are checked, and `--aot` writes one binary. **Experimental.** The GUI, `lyn harness`, the pack kernels, and the benchmark table are there, and they are not the first minute. Early and experimental — not for production.

```mermaid
flowchart TB
  FE[src/front fe.S] --> Bin[lyn]
  Host[src/host] --> Bin
  Bin --> Run[machine code in the process]
  Bin --> AOT["--aot: one file"]
```

## Compile & run

There is one way to run: each function becomes machine code at its first call. There is no interpreter and no virtual machine.

| Mode | Command | Plain | Tech |
|------|---------|-------|------|
| **run** | `lyn file.lyn [ARG...]` | Just run | Machine code made in the process (`jit.S`), no file on disk |
| **check** | `lyn --check file.lyn` | “Does this type-check?” — no run | Type / effect check only |
| **fmt** | `lyn --fmt file.lyn` | Put the spaces in order | Only spaces change; comments stay; Lyn reads the result again before it prints it |
| **AOT** | `lyn --aot in.lyn -o bin` | Build a real binary ahead of time | This binary and the program, already machine code, in one file that needs nothing |
| **as** | `lyn as -o out a.S b.S` | Assemble and link | x86-64, AT&T syntax. `--windows` writes a Windows file; on this Linux binary that flag exited 0. A run of `lyn as` on Windows itself was not repeated here. `-g` writes the names of the functions (`.symtab`, locals first); `lyn build -g` makes Lyn itself so, for gdb and perf. |
| **harness** | `lyn harness FILE` | Talk to peers / agents on the wire | One `lyn_intent` line. `examples/harness_ping.json` is the smallest example. A line that begins with `#` ends with `E540: prose/markdown is not wire`. |
| **hot-patch** | `lyn --hot-patch base patch` | “What would this patch change?” — no run | Checks that each function keeps the type it gives (`L[I]` stays `L[I]`). It does not reject a patch that adds an effect, or one that changes a parameter from `S` to `Tn[S]`. Both of those printed `hot-patch ok`. |

```bash
lyn examples/hello.lyn
lyn --check examples/hello.lyn
lyn --aot examples/hello.lyn -o /tmp/hi && /tmp/hi
```

The run printed `hello from lyn`. The check printed `check ok`. `--aot` printed `aot examples/hello.lyn → /tmp/hi (one file: its code and our runtime, no cc)` and wrote a file of 610528 bytes. `/tmp/hi` printed `hello from lyn`.

## Layout

| Path | Role |
|------|------|
| `src/front/` | Frontend — lex → parse → check (`fe.S`) |
| `src/host/x86_64/jit.S` | Machine code from the parsed program |
| `src/host/x86_64/core/` | Our C library: system calls, memory, heap, text, numbers, time |
| `src/host/` | `lyn` entry (`native.S`), debugger, tests, collector, kits, … |
| `src/lang/` | `.lyn` policy / kit wrappers over HostCall |
| `std/` | Library in Lyn: TLS, network, archives, the assembler (`x86.lyn`), … |
| `tools/cmd/` | One file for each `lyn NAME` |

`lyn new NAME` makes a project, whole or not at all, and writes nothing if `NAME` is already there: `README.md`, `main.lyn` (it only starts and calls `greet.hello`),
`src/greet.lyn` (one module for each concern), `tests/greet.lyn` (one `.lyn` for each test, `lyn qa tests` runs them) and `tools/hello.lyn` (one file for each
command). `i/greet` finds `src/greet.lyn` from any file of the project: the project is the nearest folder up with a `main.lyn`. `lyn guide projects` says why.

`lyn new hello` wrote `README.md`, `main.lyn`, `src/greet.lyn`, `tests/greet.lyn`, and `tools/hello.lyn`. The run printed `hello, world`. The check printed `check ok`.

`lyn code FILE NAME` prints the machine code of one function, 16 bytes a row, and the Lyn file and line where the code of each line begins; `NAME` may be
`module.name` when more modules have it. It prints bytes, not the names of the instructions. `lyn code examples/hello.lyn main` printed `hello.main, 212 bytes` and `examples/hello.lyn:2`.

```mermaid
flowchart TB
  FE[src/front] --> Host[src/host]
  Lang[src/lang .lyn] --> Host
  Std[std] --> FE
```

## What ships

| Pillar | Reality |
|--------|---------|
| **Language** | `.lyn` → parse → check → machine code. `wrapping_add`, `wrapping_sub` and `wrapping_mul` wrap; `+` still gives `E513` |
| **Law** | Effects · `@pre/@post/@fuel` · E### · epistemic lattice |
| **Wire** | `lyn harness` INTENT · prose → **E540** · fleets |
| **Runtime** | Asm FE (`src/front` · `src/host`) — **no** Rust under `crates/` (**F-ASM-99**). Memory is collected: [MEMORY.md](../MEMORY.md) |
| **Network** | TCP, framing, TLS, HTTP in `std/`. The kernel keeps the drivers: [NETWORK.md](../NETWORK.md) |
| **Lower** | `lyn file` in the process · `--aot` one file · what cannot be compiled is an error, never a slower way |
