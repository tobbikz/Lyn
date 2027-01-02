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

`lyn --check examples/error_precondition.lyn` printed `failed cap` and `proved cap`, and exited 1. The call is `cap(-1)`, and `@pre{n>=0}` is false. `lyn examples/error_precondition.lyn` ended with exit 1:

```text
lyn: E503: precondition failed in cap (in fn error_precondition.cap) at examples/error_precondition.lyn:5
  called from error_precondition.main at examples/error_precondition.lyn:8
```

`lyn --aot examples/error_precondition.lyn -o /tmp/error_precondition_bin` wrote the binary. The binary ended with the same `E503`.

`lyn --check examples/error_fuel.lyn` printed `check ok` and exited 0. `lyn examples/error_fuel.lyn` ended with exit 1:

```text
lyn: E504: fuel exhausted (in fn error_fuel.spin) at examples/error_fuel.lyn:6
  called from error_fuel.main at examples/error_fuel.lyn:10
```

`lyn --aot examples/error_fuel.lyn -o /tmp/error_fuel_bin` wrote the binary. The binary ended with the same `E504`.

`lyn --check examples/error_unverified_taint.lyn`, `lyn examples/error_unverified_taint.lyn`, and `lyn --aot examples/error_unverified_taint.lyn -o /tmp/error_unverified_taint_bin` each ended with `E340` and exit 1. `--aot` wrote no binary.

```text
lyn: E340: `read_file` takes a path, and here it gets what `infer` guesses in error_unverified_taint.main at examples/error_unverified_taint.lyn:4: a function that looks at it first, and whose head says >V[S,path], can let it in (in fn error_unverified_taint.main) at examples/error_unverified_taint.lyn:4
```

The language server (`lyn lsp`) is #725. Packages are #839 and the manifest is #714. This page does not open a second one of those.
