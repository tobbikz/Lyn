# Cuántica (etapa 9 — sim CPU)

Lyn trata la cuántica como **efecto + backend**, no como razón para reescribir el toolchain.

**Roadmap:** [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md). FEATURES: **F-QU-01…F-QU-10** · **F-TR-PQC-01**.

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

Kits: `qpu_submit` / `vendor_sim` / `ibm_quantum` / `aws_braket` / `azure_quantum` → `Tainted[Str]`.

Noise / Circ / QASM: `quantum_noisy` · `depolarize` / `amplitude_damp` / `phase_damp` · `quantum_spam` · `quantum_t1_t2` / `quantum_idle` · `quantum_circ` · `quantum_qasm` / `quantum_qasm_ingest` · `quantum_width`.

Topology / jobs: `quantum_coupling` · `quantum_route` · `quantum_optimize` · `syndrome_zz` · `quantum_cost` · `quantum_job_*` · `lyn quantum doctor|helpers`.

Compile hints: `quantum_schedule` · `quantum_commute_optimize` · `quantum_basis_native` · `vqe_qaoa` (TAINTED). Golden pack: `pack/quantum-golden.json`. Security: [SECURITY_QUANTUM.md](SECURITY_QUANTUM.md).

Batch3b sketches: `quantum_network_stub` · `photonic_kit` / `annealer_kit` (TAINTED) · `quantum_pulse` · `quantum_zne` / `quantum_pec` / `quantum_dd` · `quantum_volume` / `quantum_rb` · `process_tomography_stub`.

Inventory table (`INVENTORY_STUBS` / F-QU-09–10): decoder/cirq/ionq · tomography/Hamiltonian/trotter/ansatz · polyglot kits · GPU/MPS/distributed · FT sketches · demos · batch4 (QAOA/VQE/compile/shadows…) · `quantum_bench_wall`.

Phase B: effect `crypto` + `pqc_*` / `measure_entropy` (TAINTED) · [QUANTUM_OPERATORS.md](QUANTUM_OPERATORS.md) · dump cap `LYN_QUANTUM_DUMP_MAX`.

Errors: **E545** cap/memory/shots · **E546** bad id/args · **E505** quota on quantum ops.

## Agent / grammar

- `lyn --grammar gbnf-quantum` — dense GBNF + quantum fragment
- `lyn quantum status` — backend/qubits/fidelity/native-bridge JSON

## North star

Destination = **real QPU** ([#459](https://github.com/tobbikz/Lyn/issues/459)) **and** **complete PQC** ([#460](https://github.com/tobbikz/Lyn/issues/460)) — Brain `lyn.quantum.north-star`. Inventory/F-QU stubs are interim; closing issues ≠ end-state. See [QUANTUM_ROADMAP.md](QUANTUM_ROADMAP.md).

## No-goals (today / honesty)

- **Not an HSM / QKD product**
- No real QPU claim in CI without kit evidence (HW path is the #459 bar)
- PQC ≠ HMAC rename

## Evidence

`./scripts/quantum_planetary_smoke.sh` · corpus `quantum_*.lyn` · `cargo test -p lyn --lib quantum`
