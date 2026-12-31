# Roadmap

What works today, and what is still open. The pages named here carry the measured lines.

## What works today

Lyn runs on x86_64, on Linux and on Windows. [Start](start/README.md) has the install. [Limits](limits/README.md) has the machines, a text, and the recursion limit.

| Area | Today |
|---|---|
| Language | A `.lyn` file is parsed, checked, and run as machine code. `--check` reads the types and the effects. `--aot` writes one binary. [Core](core/README.md) |
| Marks | A text from outside gets to no path, SQL, command, page or address without a verifier. [Marks](MARKS.md) |
| Contracts | A failed `@pre` or `@post` ends with `E503`. A function over its `@fuel` ends with `E504`. [Profiles](PROFILES.md) |
| Errors | Each `Exxx` that a program can print. [Errors](ERRORS.md) |
| Kits | Files, text, archives, the network, TLS, and the other modules in `std/`. [Kits](../std/README.md) |
| Wire | `lyn harness` reads one `lyn_intent` line. Prose ends with `E540`. |
| Speed | Lyn is faster than C `-O3` in 35 of 35, measured on 2026-12-23 with `LYN_MEMO=0`. [Benchmarks](BENCHMARKS.md) |

```mermaid
flowchart LR
  File[".lyn"] --> Check["--check"]
  File --> Run["lyn FILE"]
  File --> Aot["--aot"]
  Check --> Seen[check ok, or an error]
  Run --> Code[machine code in the process]
  Aot --> Bin[one binary]
```

## Still open

macOS is planned. There is nothing to install yet.

**Lyn first.** New work goes in `.lyn`, and the compiler and the runtime move from assembly to Lyn one piece at a time, with the same results and no slower program. What moves and in which order is in [ASSEMBLY.md](ASSEMBLY.md) and [#863](https://github.com/tobbikz/Lyn/issues/863), the rule in [CONTRIBUTING.md](../CONTRIBUTING.md).

| Domain | What is there | Still open |
|---|---|---|
| Language | Parse, check, effects, machine code, own assembler and linker | macOS. The compiler in Lyn ([#863](https://github.com/tobbikz/Lyn/issues/863)) |
| Agents | Harness, `lyn_intent`, `E540` | More fleet recipes |
| What comes from outside | Marks and the ready verifiers in `std/verify.lyn` | What is sent to the network |
| ML | `Ten`, grad | Auto rewriter F-ML-04 |
| Quantum and PQC | Up to 3 qubits on the CPU. Ciphers in `std/pqc.lyn`, without outside review | QPU hardware and HSM |
| Skills | One skill can be kept. Nothing checks what it needs, and nothing runs it | A skill that runs |

### Names that are reserved

These effects are only said. No function yet: a name of theirs ends with `E330`, so nobody can take it for something that works. The owner decided on 2026-12-31
to keep the names of medicine, law, finance and biotech that way (#862). One of them comes back with a user, an example and tests, and gets a row in
[USES.md](USES.md).

| Domain | Effect | Left to develop |
|---|---|---|
| Biotech | `bio` | Real pipelines |
| Medicine / clinical | `medic` | Clinical workflows. This is not a medical device |
| Climate / energy | `climate` | Weather and carbon models |
| Robotics / control | `robotics` | Control loops |
| Finance | `finance` | Ledgers |
| Law / regtech | `law` | Filing helpers. This is not legal advice |

### Planned

| Domain | Track |
|---|---|
| Crypto / smart contracts / chain | [#499](https://github.com/tobbikz/Lyn/issues/499) |
| JEPA / world-models | [#505](https://github.com/tobbikz/Lyn/issues/505) |
| Future stubs (15) | space, edu, manuf, logistics, materials, ag, mobility, semi, cyber-def, identity, ocean, sim, media, a11y, science-ops |

## Issues

Open issues on 2026-12-29: 342. A number can sit under more than one tag. An issue with no `p0` to `p5` is under no priority. The live list is [the open issues](https://github.com/tobbikz/Lyn/issues).

### By priority

| Priority | Open |
|---|---|
| `p0` | 39 |
| `p1` | 83 |
| `p2` | 43 |
| `p3` | 3 |
| `p4` | 12 |
| `p5` | 3 |
| no priority | 159 |

### By tag

| Tag | Open |
|---|---|
| `feature` | 130 |
| `low` | 124 |
| `parked` | 116 |
| `inspired` | 84 |
| `p1` | 83 |
| `p2` | 43 |
| `p0` | 39 |
| `performance` | 36 |
| `tooling` | 35 |
| `epic` | 32 |
| `domain` | 31 |
| `language` | 26 |
| `later` | 25 |
| `runtime` | 24 |
| `platform` | 22 |
| `gap` | 22 |
| `security` | 20 |
| `documentation` | 17 |
| `testing` | 16 |
| `library` | 15 |
| `needs-human` | 14 |
| `vision` | 13 |
| `p4` | 12 |
| `web` | 11 |
| `bug` | 10 |
| `adoption` | 9 |
| `dogfood` | 9 |
| `gui` | 8 |
| `active` | 6 |
| `credibility` | 5 |
| `honesty` | 4 |
| `soundness` | 4 |
| `p3` | 3 |
| `p5` | 3 |
| `epistemic` | 2 |
| `not-language` | 2 |
| `packages` | 2 |
| `domains` | 1 |
| `high` | 1 |
| `policy` | 1 |
| `quantum` | 1 |
| `question` | 1 |
