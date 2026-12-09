# Cuántica (etapa 9 — sim CPU)

Lyn trata la cuántica como **efecto + backend**, no como razón para reescribir el toolchain.

**Roadmap (normal → quantum-safe crypto):** [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md) (inventory + Phase A/B · WIP slices Q0–Q6).

## Estado actual

| Pieza | Rol |
|-------|-----|
| Efecto `quantum` | Obligatorio para `qalloc` / `h` / `x` / `measure` (E301 si falta) |
| Tipo `Qubit` / dense `Q` | Handle opaco (runtime: qubit id `Int`) |
| Backend `sim` | State-vector CPU en `lyn::quantum` (≤ **3** qubits) |
| CLI backends | **`lyn` / `--run` (eval), `--vm`, and `--native` all run** `corpus/quantum.lyn` today |
| `--native` note | May use wave1→eval bridge for some shapes; still succeeds on quantum corpus |
| Backend `qpu` | Vision — HostCall kit later (TAINTED); no hardware claim |

Evidence (2026-12-09): `lyn test corpus/quantum.lyn`; `lyn --vm` / `lyn --native` → `quantum ok`; `./scripts/quantum_planetary_smoke.sh` OK.

## Builtins

```
qalloc() -> Qubit ! quantum
h(q: Qubit) -> Unit ! quantum
x(q: Qubit) -> Unit ! quantum
measure(q: Qubit) -> Int ! quantum
```

Medición en el sim es **determinista** para tests: si P(|1⟩) > 0.5 → 1, si no → 0. Así `H|0⟩` (p=0.5) mide 0; `X|0⟩` mide 1.

## Ejemplo

Ver `examples/quantum.lyn` y `corpus/quantum.lyn`.

## No-goals actuales

- Gates hardcodeados en el lexer
- Hardware QPU real en CI / “we have a quantum computer”
- Full FTQC stack in-kernel (see inventory later/batch 4)
- Self-modifying machine code “cuántico”
- Claiming medical/crypto product from this sim alone

## Closed today (Q0 + skeleton)

Docs honesty + shipped skeleton tracked as GitHub issues (effect, `Qubit`, `qalloc`, `h`/`x`, `measure`, CPU sim, eval path, non-goal HSM). Next engineering: Q1 gates (`z`/`cnot`) — see roadmap.
