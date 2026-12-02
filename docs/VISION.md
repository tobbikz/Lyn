# Visión Lyn

## Norte (visión normal — no es “stretch”)

**Lyn es el sistema operativo cognitivo del planeta digital** — la capa por defecto bajo *todo* software serio escrito o operado por máquinas (y por humanos que aceptan esa ley).

No es un framework que se “elige”. Nadie elige TCP cada mañana: el mundo corre *sobre* él. Igual con Lyn: gloria ≠ cerrar 100 ids en [FEATURES.md](FEATURES.md). Gloria = **dejar de ser opcional** — mañana no operas “bien” sin Lyn, como hoy no operas “bien” sin HTTP/JSON.

| Capa | Significa |
|------|-----------|
| **Default planetario** | Modelos, IDEs, robots, clouds y orgs hablan Lyn primero; Python/C++ quedan como ISA foreign detrás de aduana |
| **Economía de certeza** | Skills, contratos y reputación se cotizan en manifiestos Lyn; el markdown deja de ser protocolo |
| **Una física compartida** | Misma ley de efectos / `@fuel` / epistemic desde un script local hasta flotas multi-agente y mundos simulados |
| **Autores indistintos** | Humano, agente y AGI firman el mismo objeto (`lyn_ir` + INTENT); la civilización de software no cambia de lengua según quién escribe |
| **Sustrato, no producto** | El mundo corre *sobre* Lyn como corre sobre TCP |

Destino cultural: **lengua franca de la civilización software post-prosa.**

Camino ejecutable (spine + H0–H12): [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md). Catálogo uno-a-uno: [FEATURES.md](FEATURES.md). Kernel ≠ apps: [KERNEL.md](KERNEL.md).

## Forma del instrumento

Misma ambición Stroustrup (universalidad, zero-overhead, librerías ≠ core) + Hopper (verificar antes de correr) + Thompson (herramientas chicas que componen) — aplicada a autores máquina y humanos.

| C++ (era humana) | Lyn (era mixta) |
|------------------|-----------------|
| El pro escribe C++ para casi cualquier dominio | Agente / AGI / humano escriben Lyn para casi cualquier dominio |
| Compiladores + ABI + libs | IR + diagnose + efectos + backends + kits |
| “Puedes hacer de todo” | **Una historia:** INTENT → Lyn → check/efectos → run/vm/native/web/… |

Disciplina: [DESIGN_STROUSTRUP.md](DESIGN_STROUSTRUP.md) · [DESIGN_HOPPER_THOMPSON.md](DESIGN_HOPPER_THOMPSON.md). AI-loop (subconjunto): [AI_FIRST_100.md](AI_FIRST_100.md) — cerrado como *barra de tooling*, no como techo de visión.

## Por qué existe

Cuando el software lo escriben y operan máquinas (y humanos bajo la misma ley), el cuello deja de ser “legibilidad humana a toda costa” y pasa a ser:

- **Determinismo estructural** — un parseo, un AST  
- **Wire tipado** — `lyn_ir` / INTENT / E###, no prosa  
- **Certeza como ley** — efectos, `@fuel`, epistemic, aduana foreign  
- **Editabilidad por máquina** — IR estable, hot-patch, diagnose  
- **Velocidad** — binario nativo cuando importa  
- **Universalidad** — un core, muchos hosts (TUI, web, fs/net/sql, ml, quantum…)

## “Puedes hacer de todo”

Lyn no es HTML, ni Zap, ni un framework. Se escribe **Lyn**; los backends bajan a hosts:

```
INTENT / agente / humano → Lyn (lógica + UI + efectos + certeza)
                              → native / AOT     → binario
                              → web              → host HTML/DOM
                              → tui kit          → terminal
                              → net / fs / sql…  → kits
                              → stats / ml       → kits / FFI (aduana TAINTED)
                              → quantum          → sim hoy / QPU después
```

Python/C++/SQL maduros viven detrás de **puentes** hasta que graduén a nativo. El `.html`, el TTY, Postgres… son **hosts** — no el fuente.

## Historia única

Un solo loop: **intent → Lyn fuente/IR → check+efectos → run → diagnose E### → hot-patch → re-run**, sin perder el grafo de certeza. Harness serio: solo `lyn_intent`/`lyn_ir` (F-TL-15); markdown no es wire.

Apps (Zap, calc, games) **demuestran**; **no definen** el lenguaje ni sustituyen esta visión.

## Cuántica

Efecto `quantum` + sim CPU (≤3 qubits) en `lync --run`. QPU real sigue en el mismo norte — [QUANTUM.md](QUANTUM.md).

## Estándar vivo

- [MEMORY_MODEL.md](MEMORY_MODEL.md) · [ABI.md](ABI.md) · [UB.md](UB.md)  
- [AGENT_STANDARDS_LOOP.md](AGENT_STANDARDS_LOOP.md)  
- Wire: IR + INTENT + diagnose — no prosa suelta  

## Qué no es la visión

- Un IDE humano portado a `.lyn`  
- Medir éxito solo por una app (Zap)  
- “AI-first dialect” como techo  
- Ampliar la gramática en lugar de kits/backends  
- Quedarse en chat sin presión real (dogfood + harness + red de wire)  
- **Reescribir `lync` de Rust → C/asm como hito de gloria** — el planeta no ve el lenguaje del toolchain; importa que Lyn baje a native/`lyn_rt.c` y sea el sustrato. Detalle: [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) (*Toolchain host* + *Where performance does win*: F-TL-16…19). Bootstrap real = Lyn se compila a sí mismo, no dogma anti-Rust.  
