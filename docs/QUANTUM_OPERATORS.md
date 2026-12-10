# Quantum operators (Lyn sim)

Honesty table for the CPU state-vector surface. Not a claim of HW gate fidelity.

| Op | Arity | Notes |
|----|-------|-------|
| `qalloc` | 0 | handle `Qubit` / Int id |
| `h` `x` `y` `z` `s` `t` | 1 | single-qubit |
| `rx` `ry` `rz` | 1 + Float | rotations (radians) |
| `cnot`/`cx` `cz` | 2 | entangling |
| `swap` | 2 | |
| `toffoli`/`ccx` | 3 | |
| `measure` / `measure_shots` | 1 (+shots) | collapse / histogram |
| `quantum_barrier` | 0 | tooling noop |
| `quantum_reset` / `quantum_reset_qubit` | 0/1 | world / soft reset |
| Noise | various | `depolarize` · damp · SPAM · T1/T2 · idle |
| Circ/QASM | — | `quantum_circ` · `quantum_qasm_*` |
| Compile hints | — | schedule · commute · basis_native |

Caps: default ≤3 qubits; ladder 8/16/24 + `LYN_QUANTUM_ALLOW_LARGE`. Dump: `LYN_QUANTUM_DUMP_MAX` (default 64 amps).

See [QUANTUM.md](QUANTUM.md) · [SECURITY_QUANTUM.md](SECURITY_QUANTUM.md).
