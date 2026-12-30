# Front

The front is `x86_64/fe.S`. It reads a `.lyn` file, parses it, and checks the types and the effects.

`lyn --check FILE` stops after this step. `lyn FILE` and `lyn --aot` go on to machine code in `src/host`.

**Lyn first.** While the front is assembly, a fix inside it is made in `fe.S`, as small as it can be, and the pull request says why under `## Assembly`. A new piece that can stand alone is written in `.lyn`. What can move from here to Lyn moves: [#1204](https://github.com/tobbikz/Lyn/issues/1204) for the formatter, [#1205](https://github.com/tobbikz/Lyn/issues/1205) for the parser and the checker. What moves is removed from here. [docs/ASSEMBLY.md](../../docs/ASSEMBLY.md) says where each file goes. See rule 2 of [CONTRIBUTING.md](../../CONTRIBUTING.md).
