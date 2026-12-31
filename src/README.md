# Source

The compiler is assembly and `.lyn`. There is no C frontend in this tree.

**Lyn first.** New work goes in `.lyn`, and assembly is written only when it is necessary. What can move from assembly to Lyn moves, in the order of [#863](https://github.com/tobbikz/Lyn/issues/863), and is removed from assembly. [docs/ASSEMBLY.md](../docs/ASSEMBLY.md) says where each file goes. See rule 2 of [CONTRIBUTING.md](../CONTRIBUTING.md).

```mermaid
flowchart TB
  Front["src/front"] --> Host["src/host"]
  Lang["src/lang"] --> Host
  Std["std"] --> Front
  Host --> Lyn[lyn]
```

| Folder | Role |
|---|---|
| [front](front/README.md) | Lex, parse, and check, in `x86_64/fe.S` |
| [host](host/README.md) | The entry of `lyn`, machine code, memory, and the commands |
| [lang](lang/README.md) | Modules in `.lyn` over the host calls |

`lyn build` reads `src/lyn.txt` and writes `target/debug/lyn`, with the version of [lyn.toml](../lyn.toml) in it.
