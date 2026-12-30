# Core

**Core.** `lyn file.lyn`, `lyn --check`, and `lyn --aot` are the core: a program runs, the marks are checked, and `--aot` writes one binary. **Experimental.** The GUI, `lyn harness`, the pack kernels, and the benchmark table are there, and they are not the first minute. Early and experimental — not for production.

```mermaid
flowchart TB
  FE[src/front fe.S] --> Bin[lyn]
  Host[src/host] --> Bin
  Bin --> Run[machine code in the process]
  Bin --> AOT["--aot: one file"]
```
