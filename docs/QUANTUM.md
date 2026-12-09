# Cuántica (etapa 9 — sim CPU)

Lyn trata la cuántica como **efecto + backend**, no como razón para reescribir el toolchain.

**Roadmap:** [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md). FEATURES: **F-QU-01…F-QU-05**.

## Estado actual

| Pieza | Rol |
|-------|-----|
| Efecto `quantum` | Obligatorio para gates / measure (E301 si falta) |
| Backend `sim` | State-vector CPU (default ≤ **3** qubits; cap ladder 3/8/16/24) |
| CLI | `lyn quantum status\|dump\|bloch\|kits` |
| `--native` | **Eval bridge** for extended quantum gates (not Cranelift-lowered) — honesty notice in status JSON |
| QPU / vendor | HostCall stubs `qpu_submit` / `vendor_sim` → **TAINTED** (no hardware claim) |

## Builtins (core)

```
qalloc / h x y z s t / rx ry rz / cnot cx cz swap toffoli ccx
quantum_reset / quantum_barrier
measure / measure_shots / measure_inferred  → Inferred[Int]
quantum_gate_count / quantum_depth / quantum_fidelity
quantum_dump / quantum_bloch → JSON Str
```

Kits: `qpu_submit(Str)` · `vendor_sim(backend, circuit)` → `Tainted[Str]`.

Errors: **E545** cap/memory/shots · **E546** bad id/args · **E505** quota on quantum ops.

## Agent / grammar

- `lyn --grammar gbnf-quantum` — dense GBNF + quantum fragment
- `lyn quantum status` — backend/qubits/fidelity/native-bridge JSON

## No-goals

- **Not an HSM / QKD product**
- No real QPU in CI
- PQC ≠ HMAC rename

## Evidence

`./scripts/quantum_planetary_smoke.sh` · corpus `quantum_*.lyn` · `cargo test -p lyn --lib quantum`
