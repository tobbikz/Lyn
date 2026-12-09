# Cuántica (etapa 9 — sim CPU)

Lyn trata la cuántica como **efecto + backend**, no como razón para reescribir el toolchain.

**Roadmap (normal → quantum-safe crypto):** [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md) (~50-item inventory · Phase A/B · WIP slices Q0–Q6).

## Estado actual

| Pieza | Rol |
|-------|-----|
| Efecto `quantum` | Obligatorio para `qalloc` / `h` / `x` / `measure` |
| Tipo `Qubit` | Handle opaco (en runtime: entero de qubit id) |
| Backend `sim` | State-vector CPU en `lyn::quantum` (≤ 3 qubits) |
| CLI | Solo `lync --run` (tree-walk). VM/native rechazan quantum. |
| Backend `qpu` | Visión — emit/submit a hardware cuando exista API |

## Builtins

```
qalloc() -> Qubit ! quantum
h(q: Qubit) -> Unit ! quantum
x(q: Qubit) -> Unit ! quantum
measure(q: Qubit) -> Int ! quantum
```

Medición en el sim es **determinista** para tests: si P(|1⟩) > 0.5 → 1, si no → 0. Así `H|0⟩` (p=0.5) mide 0.

## Ejemplo

Ver `examples/quantum.lyn` y `corpus/quantum.lyn`.

## No-goals actuales

- Gates hardcodeados en el lexer
- Hardware real en CI
- Quantum en VM/native/web
- Self-modifying machine code “cuántico”
