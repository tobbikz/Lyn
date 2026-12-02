# Visión Lyn

## Norte

**Lyn es un lenguaje al estilo Stroustrup — el mejor instrumento para AI, AGI y agents — con el que se pueda hacer de todo**, como C++ en el mundo humano: sistemas, apps, UI, datos, red, nativo, web, simulación… **un solo lenguaje, muchos targets.**

No es un clon de C++ en sintaxis. Es la **misma ambición de universalidad y disciplina** (compatibilidad, zero-overhead, librerías ≠ core, evolucionar con rigor), aplicada a un autor que es **máquina**.

| C++ (humano) | Lyn (máquina) |
|--------------|---------------|
| El pro escribe C++ para casi cualquier dominio | El agente/AGI escribe Lyn para casi cualquier dominio |
| Compiladores + ABI + libs | IR + diagnose + efectos + backends + kits |
| “Puedes hacer de todo” sin cambiar de lenguaje | **Una historia:** intent → Lyn → check/efectos → run/vm/native/web/… |

Barra de producto AI-first: [AI_FIRST_100.md](AI_FIRST_100.md). Disciplina: [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md). Kernel ≠ apps: [KERNEL.md](KERNEL.md).

## Por qué existe

Cuando el autor del software es una AI (y eventualmente AGI), el cuello de botella deja de ser “legibilidad humana a toda costa” y pasa a ser:

- **Determinismo estructural** — un parseo, un AST
- **Editabilidad por máquina** — IR JSON estable, diffs estructurales
- **Verificabilidad** — tipos, efectos, contratos que la AI puede probar
- **Velocidad de ejecución** — bajar a binario nativo
- **Universalidad por backends** — un core, muchos targets (apps, web, TUI, sistemas, cuántica)

## “Puedes hacer de todo”

Lyn no es HTML, ni Zap, ni un framework. La AI escribe **Lyn**; los backends bajan a hosts:

```
intent AI/AGI → Lyn (lógica + UI + efectos)
                    → native / AOT     → binario
                    → web              → host HTML/DOM
                    → tui kit          → terminal
                    → net / fs / sql…  → kits (librerías)
                    → quantum          → sim hoy / QPU después
```

El `.html`, el TTY, `lyn_rt.c`, Postgres… son **hosts**, como el runtime de C++ — no el fuente.

## Historia única (por qué una AI lo elige)

Un solo loop: **intent → Lyn fuente/IR → check+efectos → run/vm/native/web → diagnose E### → hot-patch → re-run**, sin que la AI escriba HTML/CSS/JS a mano ni pierda el grafo de efectos. Opcional: **REA bridge** (`! rea`) para Evidence desde artefactos shipped → reconstrucción en Lyn.

Apps (Zap, dogfood, games) **demuestran** la universalidad; **no definen** el lenguaje.

## Cuántica

Efecto `quantum` + sim CPU (≤3 qubits) en `lync --run`. QPU real sigue en visión — [QUANTUM.md](QUANTUM.md).

## Estándar vivo (memoria / ABI / UB)

C++ peinó décadas de committee. Lyn peina con **agentes** + dogfood:

- [MEMORY_MODEL.md](MEMORY_MODEL.md) · [ABI.md](ABI.md) · [UB.md](UB.md)
- Loop: [AGENT_STANDARDS_LOOP.md](AGENT_STANDARDS_LOOP.md)
- Wire futuro entre agentes: IR + diagnose, no prosa suelta

## Qué no es la visión

- Un IDE humano portado a `.lyn`
- Medir éxito solo por una app (Zap)
- Ampliar la gramática en lugar de kits/backends
- Sustituir presión real (Zap/apps) solo con chat
