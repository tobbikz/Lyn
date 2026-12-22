**Lyn — professional systems language** (asm runtime + `.lyn` prelude).
Agent/Speak wire is native, not the sole purpose.

# Lyn source

Implementation of the Lyn language (asm). Rust toolchain was removed (F-ASM-100); this tree is the seed we rebuild from.

| Dir | Role | Status |
|-----|------|--------|
| [host/](host/) | `lyn` entry, machine code (`jit.S`), our C library (`core/`), collector, debugger, tests, kits | live |
| [lang/](lang/) | App, policy, and kit wrappers. Primitives migrate to asm. | live |
| [front/](front/) | Spaced-dense FE (lex→parse→check) | live |

Docs, corpus, examples, smokes: `~/Projects/Lyn-vault/`.

**FE (live):** `fe.S` SSOT (no `.c`). Rule: asm first; `.lyn` only after the primitive exists in asm. Zap = separate app (`~/Projects/zap`).

**Two Lyn layers:** program dialect = spaced-dense `.lyn` (`DENSE_SYNTAX.md`). Agent think/peer dialect = **Speak** (`Lyn-vault/docs/SPEAK.md`) → `li/k/c/r/b/f` wire.
