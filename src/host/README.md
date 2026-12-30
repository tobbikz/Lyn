# host

What a program in Lyn stands on, in assembly for Linux x86-64. Nothing here is linked with a library of someone else.

**Lyn first.** A new command goes in `tools/cmd/` and a new library in `std/`, in `.lyn`. These files are changed only when the change cannot be done without assembly, for example a fix inside `gc.S` or `jit.S`, and the pull request says why under `## Assembly`. What can move to Lyn moves: [#1206](https://github.com/tobbikz/Lyn/issues/1206) the code generator, [#1207](https://github.com/tobbikz/Lyn/issues/1207) the optimizer, [#1208](https://github.com/tobbikz/Lyn/issues/1208) the runtime, the tools and the built-in functions. What moves is removed from here. [docs/ASSEMBLY.md](../../docs/ASSEMBLY.md) says where each file goes. See rule 2 of [CONTRIBUTING.md](../../CONTRIBUTING.md).

| File | Role |
|------|------|
| `x86_64/native.S` | Entry of `lyn` and its options |
| `x86_64/jit.S` | Machine code from the parsed program, at the first call of each function |
| `x86_64/recs.S` | Loops with records and lists of lists, and calls of functions of a text or a record in them, written another way before they are compiled |
| `x86_64/words.S` | Texts and maps for the code that is made |
| `x86_64/core/` | Our C library: system calls, memory, heap, text, numbers, time |
| `x86_64/opt.S` | The optimizer: functions and loops of numbers and of lists of numbers, also many rounds at a time, called by `jit.S`. What it cannot do, `jit.S` does |
| `x86_64/fsum.S` | What some loops do many at a time before they begin: sums of Floats, sums that are worked out at once, lists that are added or filtered, divisors |
| `x86_64/gc.S` | The collector |
| `x86_64/debug.S`, `prof.S`, `qa.S` | `lyn debug`, `lyn prof`, `lyn cover` and `lyn qa`. `lyn stat` is `tools/cmd/stat.lyn`; `prof.S` still counts the network of that run |
| `x86_64/kits.S`, `spine.S`, … | Built-in functions |
