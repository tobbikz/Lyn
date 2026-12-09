# Cuántica (etapa 9 — sim CPU)

Lyn trata la cuántica como **efecto + backend**, no como razón para reescribir el toolchain.

**Roadmap (normal → quantum-safe crypto):** [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md) (inventory + Phase A/B · WIP slices Q0–Q6).

## Estado actual

| Pieza | Rol |
|-------|-----|
| Efecto `quantum` | Obligatorio para `qalloc` / gates / `measure` (E301 si falta) |
| Tipo `Qubit` / dense `Q` | Handle opaco (runtime: qubit id `Int`) |
| Backend `sim` | State-vector CPU en `lyn::quantum` (default ≤ **3** qubits) |
| Cap policy | `LYN_QUANTUM_MAX_QUBITS` ∈ `{3,8,16,24}`; >16 needs `LYN_QUANTUM_ALLOW_LARGE=1` (2ⁿ amps) |
| CLI backends | **`lyn` / `--run` (eval), `--vm`, and `--native` all run** quantum corpus today |
| `--native` note | May use wave1→eval bridge for some shapes; still succeeds on quantum corpus |
| Backend `qpu` | Vision — HostCall kit later (TAINTED); no hardware claim |

Evidence (2026-12-09): `lyn test corpus/quantum.lyn`; `lyn test corpus/quantum_gates.lyn`; `lyn test corpus/quantum_golden.lyn`; `lyn test corpus/quantum_cap_bad.lyn` (E545); `./scripts/quantum_planetary_smoke.sh` OK.

## Builtins

```
qalloc() -> Qubit ! quantum
h/x/y/z/s/t(q: Qubit) -> Unit ! quantum
cnot(c,t) / cx(c,t) / cz(c,t) -> Unit ! quantum
quantum_reset() / quantum_barrier() -> Unit ! quantum
measure(q: Qubit) -> Int ! quantum
```

Errors: **E545** cap / memory guard · **E546** bad id / cnot·cx·cz args (control≠target).

Medición en el sim es **determinista** para tests: si P(|1⟩) > 0.5 → 1, si no → 0. Así `H|0⟩` (p=0.5) mide 0; `X|0⟩` mide 1.

## Ejemplo

Ver `examples/quantum.lyn`, `corpus/quantum.lyn`, `corpus/quantum_gates.lyn`, `corpus/quantum_golden.lyn` (Bell / GHZ / teleport sketch).

## No-goals actuales

- **Lyn is not an HSM / QKD product** — no key custody, no quantum key distribution appliance, no “secure enclave” claim from this sim
- Gates hardcodeados en el lexer
- Hardware QPU real en CI / “we have a quantum computer”
- Full FTQC stack in-kernel (see inventory later/batch 4)
- Self-modifying machine code “cuántico”
- Claiming medical/crypto product from this sim alone
- PQC that is only an HMAC rename

## Closed (Q0 + Q1 slice)

Q0 skeleton + honesty. Q1: `z`/`y`/`s`/`t`, `cnot`/`cx`, `cz`, `quantum_reset` / `quantum_barrier`, E545/E546, cap policy ladder, golden Bell/GHZ/teleport, deepened planetary smoke.
