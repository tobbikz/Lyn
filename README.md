# Lyn

Lenguaje de programación **AI-first**: diseñado para que agentes (y AGI) lo generen, verifiquen y transformen con precisión — no para tiparlo a mano como en 2015.

## Principio

Los humanos ya no son el autor principal del código. Lyn prioriza:

1. Gramática sin ambigüedad
2. AST/IR estable y serializable (JSON) como superficie de verdad
3. Contratos y efectos explícitos (camino a verificación)
4. Compilación a **binario nativo** (velocidad máxima)
5. Múltiples backends después (web/HTML/CSS, sistemas, cuántica…)

## Arquitectura (velocidad sin suicidio)

| Capa | Rol |
|------|-----|
| Fuente `.lyn` / IR JSON | Lo que la AI escribe y edita |
| `lync` (Rust) | Toolchain: lex → parse → check → codegen |
| Binario nativo / asm | Lo que corre en máquina (objetivo de velocidad) |
| Backends | HTML/CSS/JS, WASM, QPU sim… (roadmap) |

El toolchain **no** se escribe a mano en ensamblador: sería imposible de mantener. Lyn **compila a** código máquina. Asm solo en kernels calientes del runtime, si hace falta.

## Estado

**Lyn es el producto.** Apps (Zap Studio, dogfood CLIs, games) son drivers — [KERNEL.md](docs/KERNEL.md).

Agent contract P0: `--diagnose` / `--ir-envelope` / `--from-ir` + `tests/agent_contract.rs`. Progreso: [`docs/PROGRESS.md`](docs/PROGRESS.md).

```bash
cargo test -p lyn --test agent_contract
cargo run -p lync -- --ir-envelope examples/hello.lyn
cargo run -p lync -- --web /tmp/lyn_ui.html examples/web_ui.lyn
# Firefox: la página la construye Lyn, no HTML escrito a mano en el .lyn
```

## Docs

- [Kernel vs drivers](docs/KERNEL.md) — Lyn-first
- [AI-first](docs/ai-first.md) — loop diagnose/IR
- [Etapas](docs/STAGES.md) — pipeline y checklist
- [Post-v1 backlog](docs/POST_V1_BACKLOG.md)
- [TUI kit](docs/TUI.md)
- [Referencias](docs/REFERENCES.md)
- [VISION.md](docs/VISION.md)
- [Spec v0](docs/spec-v0.md)
