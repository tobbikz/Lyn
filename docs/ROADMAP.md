# Roadmap

Domain tables moved from the README opening.

### Domains — pick up work here

**%** = depth toward a usable vertical (not “language core done”). A name that is reserved and gives an error is not depth. Anyone (or you) can own a row.

#### Supported (core closed — ship / dogfood)

| Domain | What works today | Still open (optional deepen) |
|--------|------------------|------------------------------|
| **Language / systems** | Parse · check · effects · every function as machine code (`jit.S`) · own C library, assembler and linker · `fmt --compact` | macOS |
| **Agents / AI↔AI wire** | Harness · INTENT · E540 · fleets | More fleet recipes / peer kits |
| **What comes from outside** | It is marked by itself, an answer of an AI too, and gets to no path, SQL, command, page or address without a verifier · [ready ones](docs/VERIFY.md) in `std/verify.lyn` · [an agent](examples/agent.lyn) | What is sent to the network |
| **ML / tensors / AD** | `Ten` · grad/VJP · rewrite twins (`F-ML-03e`) | Auto rewriter **F-ML-04** |
| **Quantum + PQC (local)** | CPU simulator of up to 3 qubits · ciphers in `std/pqc.lyn`, without outside review | QPU HW / HSM → [#459](https://github.com/tobbikz/Lyn/issues/459)/[#460](https://github.com/tobbikz/Lyn/issues/460) |

#### Names that are reserved (0% each — need domain owners)

| Domain | An effect that is only said; no function yet | What's left to develop |
|--------|----------------|------------------------|
| **Biotech** | effect `bio` | Real pipelines |
| **Medicine / clinical** | effect `medic` | Clinical workflows · **not** a medical device |
| **Climate / energy** | effect `climate` | Weather/carbon models · data kits |
| **Robotics / control** | effect `robotics` | ROS2/sim/e-stop · control loops |
| **Finance** | effect `finance` | Paper-first ledgers · market adapters |
| **Law / regtech** | effect `law` | Filing/check helpers · **not** legal advice |

#### Planned (not started — issues ready)

| Domain | Status | Track |
|--------|--------|-------|
| **Crypto / smart contracts / chain** | **0%** | [#499](https://github.com/tobbikz/Lyn/issues/499) |
| **JEPA / world-models** | **0%** | [#505](https://github.com/tobbikz/Lyn/issues/505) |
| **Future stubs** (15) | **0%** | space · edu · manuf · logistics · materials · ag · mobility · semi · cyber-def · identity · ocean · sim · media · a11y · science-ops |

```mermaid
flowchart LR
  Intent[INTENT / human / agent] --> Src[".lyn + lyn_ir"]
  Src --> Check[check · effects · E###]
  Check --> Run{lower}
  Run --> AutoAOT["lyn FILE · machine code in the process"]
  Run --> AOT["--aot · one file"]
  Run --> Hosts[web · tui · kits]
  Check -.-> Diagnose[diagnose · hot-patch]
  Diagnose -.-> Src
```

```mermaid
timeline
  title Domains — supported → reserved → planned
  section Supported
    Language core : live
    Agents wire : live
    ML AD : F-ML-03e live
    Quantum PQC local : 06c+07b live
  section Reserved — need owners
    Biotech Medicine Climate : 0% each
    Robotics Finance Law : 0% each
  section Planned
    Crypto chain : 0% #499
    JEPA : 0% #505
    F-ML-04 · QPU HW/HSM : open
    Future 15 : 0%
```

---

