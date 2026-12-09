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
| Metering | Gate+alloc+measure+reset burn hard `quota` when set (pair with `@fuel`) |
| CLI backends | **`lyn` / `--run` (eval), `--vm`** run quantum corpus; `--native` on basic `quantum.lyn` |
| Backend `qpu` | Vision — HostCall kit later (TAINTED); no hardware claim |

Evidence: `lyn test` on `corpus/quantum*.lyn`; `./scripts/quantum_planetary_smoke.sh`.

## Builtins

```
qalloc() -> Qubit ! quantum
h/x/y/z/s/t(q) -> Unit ! quantum
rx/ry/rz(q, theta: Float) -> Unit ! quantum
cnot/cx(c,t) / cz(c,t) / swap(a,b) -> Unit ! quantum
toffoli/ccx(c1,c2,t) -> Unit ! quantum
quantum_reset() / quantum_barrier() -> Unit ! quantum
measure(q) -> Int ! quantum
measure_shots(q, n) -> List[Int] ! quantum   # deterministic today (identical shots)
quantum_gate_count() / quantum_depth() -> Int ! quantum  # sequential depth = gate count
```

Errors: **E545** cap / memory / shots guard · **E546** bad id / arity · **E505** when quota burned by quantum ops.

Medición **determinista** para tests: P(|1⟩) > 0.5 → 1, si no → 0.

## Ejemplo / dogfood

`examples/quantum.lyn` · `corpus/quantum.lyn` · `quantum_gates` · `quantum_golden` · `quantum_q1b` · `quantum_bell` · `quantum_dj` · `quantum_grover` · `quantum_qft` · `quantum_cap_bad` · `quantum_quota_bad`.

## No-goals actuales

- **Lyn is not an HSM / QKD product** — no key custody, no QKD appliance, no secure-enclave claim from this sim
- Gates hardcodeados en el lexer
- Hardware QPU real en CI / “we have a quantum computer”
- Full FTQC stack in-kernel
- Claiming medical/crypto product from this sim alone
- PQC that is only an HMAC rename

## Closed slices

Q0 skeleton + honesty. Q1 gates (`z`/`cnot`/…). Q1b: `rx/ry/rz`, `swap`/`toffoli`, introspect, `measure_shots`, quota burns, mid-circuit measure, Bell/DJ/Grover/QFT dogfood.
