# Roadmap

What Lyn aims at, what works today, and what is still open. Status is described in words and by the code that exists, never by an unproved percentage.

## North star

Lyn is not a framework you “pick.” Nobody picks TCP every morning: the world runs *on* it. Same bar here — leave optionality until serious software is written and operated **on** Lyn.

| Layer | Means | Today |
|-------|--------|---|
| **Universal default** | Models, IDEs, robots, clouds, orgs speak Lyn first; bridges fade — Lyn replaces dual stacks | Lyn and [Zap](https://github.com/tobbikz/Zap) are written in it; nobody else that we know of |
| **Certainty economy** | Skills, contracts, reputation trade in Lyn manifests | one skill, no signature |
| **One shared physics** | Same effects / `@fuel` / epistemic law — script → fleets → worlds | Effects are checked. What comes from outside cannot get to a path, SQL or a command without a verifier |
| **Indistinguishable authors** | Human, agent, AGI sign the same object (`lyn_ir` + INTENT) | The same object, yes. There is no signature |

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

## Domains

A domain moves forward only when it has real code and tests; a reserved name that gives an error is not progress. Anyone can own a row.

### Supported (core closed — ship / dogfood)

| Domain | What works today | Still open (optional deepen) |
|--------|------------------|------------------------------|
| **Language / systems** | Parse · check · effects · every function as machine code (`jit.S`) · own C library, assembler and linker · `fmt --compact` | macOS |
| **Agents / AI↔AI wire** | Harness · INTENT · E540 · fleets | More fleet recipes / peer kits |
| **What comes from outside** | It is marked by itself, an answer of an AI too, and gets to no path, SQL, command, page or address without a verifier · [ready ones](VERIFY.md) in `std/verify.lyn` · [an agent](../examples/agent.lyn) | What is sent to the network |
| **ML / tensors / AD** | `Ten` · grad/VJP · rewrite twins (`F-ML-03e`) | Auto rewriter **F-ML-04** |
| **Quantum + PQC (local)** | CPU simulator of up to 3 qubits · ciphers in `std/pqc.lyn`, without outside review | QPU HW / HSM → [#459](https://github.com/tobbikz/Lyn/issues/459)/[#460](https://github.com/tobbikz/Lyn/issues/460) |

### Names that are reserved (need domain owners)

| Domain | An effect that is only said; no function yet | What's left to develop |
|--------|----------------|------------------------|
| **Biotech** | effect `bio` | Real pipelines |
| **Medicine / clinical** | effect `medic` | Clinical workflows · **not** a medical device |
| **Climate / energy** | effect `climate` | Weather/carbon models · data kits |
| **Robotics / control** | effect `robotics` | ROS2/sim/e-stop · control loops |
| **Finance** | effect `finance` | Paper-first ledgers · market adapters |
| **Law / regtech** | effect `law` | Filing/check helpers · **not** legal advice |

### Planned (not started — issues ready)

| Domain | Status | Track |
|--------|--------|-------|
| **Crypto / smart contracts / chain** | not started | [#499](https://github.com/tobbikz/Lyn/issues/499) |
| **JEPA / world-models** | not started | [#505](https://github.com/tobbikz/Lyn/issues/505) |
| **Future stubs** (15) | reserved names only | space · edu · manuf · logistics · materials · ag · mobility · semi · cyber-def · identity · ocean · sim · media · a11y · science-ops |

```mermaid
timeline
  title Domains — supported → reserved → planned
  section Supported
    Language core : live
    Agents wire : live
    ML AD : F-ML-03e live
    Quantum PQC local : 06c+07b live
  section Reserved — need owners
    Biotech Medicine Climate : reserved
    Robotics Finance Law : reserved
  section Planned
    Crypto chain : #499
    JEPA : #505
    F-ML-04 · QPU HW/HSM : open
    Future 15 : reserved
```
