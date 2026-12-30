# What `--check`, a run, and `--aot` keep

There is no `dev`, `audit` or `release` profile. The three commands below are what the tools do today. Measured with the binary of `main` 5ea408a.

| | `--check` | `lyn FILE` | `--aot`, then the binary |
|---|---|---|---|
| marks (`E340`) | checked | checked | checked before the binary is written |
| `@pre` `@post` | not run | run | run by the binary |
| `@fuel` | not run | run | run by the binary |

`lyn --check` of a program whose `main` calls `cap(-1)` under `@pre{n>=0}` printed `check ok` and exited 0. The same file run with `lyn` and with the `--aot` binary ended with `E503: precondition failed`.

`lyn --check` of the fuel program printed `check ok`. The run and the `--aot` binary ended with `E504: fuel exhausted`.

`lyn --check`, `lyn FILE` and `lyn --aot` of a program that passes `infer("/tmp/x")` to `read_file` each ended with `E340`. `--aot` wrote no binary.

The language server is #725. Packages are #839 and the manifest is #714. This page does not open a second one of those.
