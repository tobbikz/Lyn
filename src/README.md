# Source

The compiler is assembly and `.lyn`. There is no C frontend in this tree.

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

`lyn build` reads `src/lyn.txt` and writes `target/debug/lyn`.
