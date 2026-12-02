# Referencias (cómo lo hacen los pros)

Fuentes canónicas que estamos siguiendo para etapas y práctica.

## Design referents (primary)

| Recurso | Por qué importa |
|---------|-----------------|
| **Bjarne Stroustrup** — *Design and Evolution of C++*, *The C++ Programming Language* | Compatibilidad, zero-overhead, “lo que no usas no lo pagas”, evolución cuidadosa. **Lyn language policy:** [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md) |
| **Grace Hopper** — compilers, machine-independent languages, domain-shaped programming | Verify-before-run, portable IR/backends, agent as author. **Policy:** [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md) |
| **Ken Thompson** — Unix, B/C, small composable tools | Thin CLI stages, kits that compose, simplicity. **Same policy doc:** [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md) |

## Libros / cursos prácticos (toolchain)

| Recurso | Por qué importa |
|---------|-----------------|
| [Crafting Interpreters](https://craftinginterpreters.com/) (Nystrom) | Mapa del territorio: lex → parse → static analysis → IR → VM/codegen. Empieza con tree-walk, luego bytecode. |
| [Dragon Book](https://en.wikipedia.org/wiki/Compilers:_Principles,_Techniques,_and_Tools) (*Compilers: Principles, Techniques, and Tools*) | Teoría clásica: front/mid/back-end, gramáticas, IR, optimización. |
| [Engineering a Compiler](https://www.elsevier.com/books/engineering-a-compiler/cooper/978-0-12-815412-0) (Cooper & Torczon) | Pipeline moderno, IR, SSA, backends. |
| [Create Your Own Programming Language with Rust](https://createlang.rs/) | Progresión Rust: intérprete → tipos → LLVM JIT. |
| [LLVM Kaleidoscope](https://llvm.org/docs/tutorial/MyFirstLanguageFrontend/) | Frontend real: lex, parse, AST, LLVM IR, JIT, object files. |
| [Resources for Building PLs](https://colinsblog.net/2022-12-10-programming-language-building-resources/) | Índice Cranelift, Inkwell, tutorials. |

## Arquitectura estándar (tres fases)

```
fuente → [front-end] → IR → [middle-end] → IR' → [back-end] → binario/asm
           lex/parse/     opts genéricas              selección
           resolve/types                             registros / emit
```

- **Front-end**: depende del lenguaje (Lyn).
- **Middle-end**: IR estable (aquí también el JSON AI-first).
- **Back-end**: por target (nativo, web, cuántica…).

## Testing como lo hacen los pros

1. **Unit tests por etapa** — lex, parse, check, eval/codegen aislados.
2. **Tests de archivo / golden** — `.lyn` de ejemplo + salida esperada (estilo LLVM lit/FileCheck más adelante).
3. **Round-trip** — parse → IR → (print) → parse.
4. **Propiedad / fuzz** — parser y checker (etapa posterior).
5. **CI** — `cargo test` en cada cambio.

Regla de trabajo Lyn: **ninguna etapa nueva sin tests en el mismo cambio**.
