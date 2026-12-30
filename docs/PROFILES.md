# What `--check`, a run, and `--aot` keep

There is no `dev`, `audit` or `release` profile. The three commands below are what the tools do today. Measured with the binary built from this tree.

```mermaid
flowchart LR
  File[a .lyn file] --> Check["lyn --check"]
  File --> Run["lyn FILE"]
  File --> Aot["lyn --aot"]
  Check --> Seen[check ok, or an error]
  Run --> Code[machine code in the process]
  Aot --> Bin[one binary, or no binary]
```

| | `--check` | `lyn FILE` | `--aot`, then the binary |
|---|---|---|---|
| marks (`E340`) | checked | checked | checked before the binary is written |
| `@pre` `@post` | `proved`, `failed`, or `checked at run time` when the text decides it | run | run by the binary |
| `@fuel` | not run | run | run by the binary |

`--check` never runs the program.

`lyn --check examples/pre_fail.lyn` printed `failed cap` and `proved cap`, and exited 1. The call is `cap(-1)`, and `@pre{n>=0}` is false. `lyn examples/pre_fail.lyn` ended with exit 1:

```text
lyn: E503: precondition failed in cap (in fn pre_fail.cap) at examples/pre_fail.lyn:2
  called from pre_fail.main at examples/pre_fail.lyn:3
```

`lyn --aot examples/pre_fail.lyn -o /tmp/pre_fail_bin` wrote the binary. The binary ended with the same `E503`.

`lyn --check examples/fuel_fail.lyn` printed `check ok` and exited 0. `lyn examples/fuel_fail.lyn` ended with exit 1:

```text
lyn: E504: fuel exhausted (in fn fuel_fail.spin) at examples/fuel_fail.lyn:2
  called from fuel_fail.main at examples/fuel_fail.lyn:3
```

`lyn --aot examples/fuel_fail.lyn -o /tmp/fuel_fail_bin` wrote the binary. The binary ended with the same `E504`.

`lyn --check examples/profile_mark.lyn`, `lyn examples/profile_mark.lyn`, and `lyn --aot examples/profile_mark.lyn -o /tmp/profile_mark_bin` each ended with `E340` and exit 1. `--aot` wrote no binary.

```text
lyn: E340: `read_file` takes a path, and here it gets what `infer` guesses in profile_mark.main at examples/profile_mark.lyn:3: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn profile_mark.main) at examples/profile_mark.lyn:3
```

The language server is #725. Packages are #839 and the manifest is #714. This page does not open a second one of those.
