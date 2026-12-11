**Lyn — professional systems language** (asm runtime + `.lyn` prelude).
Agent/Speak wire is native, not the sole purpose.

# Lyn source

Implementation of the Lyn language (asm). Rust toolchain was removed (F-ASM-100); this tree is the seed we rebuild from.

| Dir | Role | Status |
|-----|------|--------|
| [kernel/](kernel/) | Int64 ops, cmp, overflow | live |
| [cli/](cli/) | `lyn` / `lyn-hosted` entry | live |
| [host/](host/) | ABI, print/arith glue, AOT `rt` | live |
| [lang/](lang/) | Prelude `.lyn` (speak/wire/math/…) | live |
| [front/](front/) | Spaced-dense FE (lex→check→eval+compile) | live |

Docs, corpus, examples, smokes: `~/Projects/Lyn-vault/`.

**FE (live):** spaced-dense + compact + verbose → AST → check → eval; control; Speak/wire; bytecode; AOT; Wave4 wire inbox + `http_get` TAINTED→`verify_gate`. Zap is a **separate app** (`~/Projects/zap`), not `src/lang`. SSOT: `Lyn-vault/bootstrap/lyn.c` → `lyn 1.7.1-wave4`.

**Two Lyn layers:** program dialect = spaced-dense `.lyn` (`DENSE_SYNTAX.md`). Agent think/peer dialect = **Speak** (`Lyn-vault/docs/SPEAK.md`) → `li/k/c/r/b/f` wire.
