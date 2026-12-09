# Security notes — quantum / PQC (honesty)

Lyn’s CPU quantum sim is **not** a crypto product. Phase B PQC kits stay **TAINTED** until `verify_gate`.

## Hybrid TLS / fleet (inventory #97)

- Fleet peers today use classical TLS / mTLS ([FLEET_MULTIHOST.md](FLEET_MULTIHOST.md)).
- **Policy note:** prefer hybrid classical+PQC KEM when kits exist; until then label long-term keys as classical-only risk.
- Do not claim “quantum-safe fleet” from the state-vector sim alone.

## Side-channel non-goals (inventory #98)

Explicit non-goals for the in-tree sim / agent surface:

- Constant-time measure RNG against power/EM analysis
- Hardened HSM / PKCS#11 product path (kit door only, TAINTED)
- Timing-safe gate schedules as a security boundary
- Using `measure` as a CSPRNG without an entropy kit + `verify_gate`

## Fault-tolerance thresholds (inventory #141)

- In-kernel full FTQC / lattice surgery / magic-state factories are **non-goals near-term**.
- `surface_code_stub` / `shor9_stub` are **interfaces + educational sketches**, not threshold proofs.
- Batch3b mitigation/benchmark helpers (`quantum_zne` / `quantum_pec` / `quantum_dd` / `quantum_volume` / `quantum_rb` / `process_tomography_stub`) and `photonic_kit` / `annealer_kit` are **API shapes**, not calibrated HW or full mitigators.
- Do not advertise a logical-qubit OS from this sim.

See also [QUANTUM.md](QUANTUM.md) HSM/QKD non-goal.
