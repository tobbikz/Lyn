# Lyn source

Implementation of the Lyn language (asm). Rust toolchain was removed (F-ASM-100); this tree is the seed we rebuild from.

| Dir | Role | Status |
|-----|------|--------|
| [kernel/](kernel/) | Int64 ops, cmp, overflow | live |
| [cli/](cli/) | `lyn` / `lyn-hosted` entry | live |
| [host/](host/) | ABI, print/arith glue, AOT `rt` | live |

Docs, corpus, examples, smokes: `~/Projects/Lyn-vault/`.

**Rebuild north (next slices):** lex → parse → check → eval for real `.lyn` programs, in asm (or `.lyn` where F-PL-00 applies), not a return to Rust app surfaces.
