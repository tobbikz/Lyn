# Fuzz the parser and the checker (#793)

`lyn fuzz [N]` is written in Lyn. It runs the known cases in `corpus/fuzz`, then damaged programs, with `--check` and with a run. An error is fine. Signal 11 and a hang are not. `N` is how many extra programs to add. A bad `N` ends with `fuzz: N is a number`.

`lyn fuzz 8` printed:

```text
fuzz ok
```

A second run printed `fuzz ok` again. Three runs of `lyn fuzz 8` took 214344, 224823 and 234071 microseconds.

The corpus cases:

| File | What it is |
|---|---|
| `half_fn.lyn` | a function with no name |
| `fuel_bad.lyn` | `@fuel` that is not one number |
| `strlen_int.lyn` | `str_len` of an integer |
| `label_unwrap_int.lyn` | `label_unwrap` of an integer |
| `mem_acl_int.lyn` | `mem_acl` of an integer |
| `td_full_int.lyn` | `td_full` of integers |

On `main` `41dc531` those cases no longer signal 11. `half_fn.lyn` printed `a name has to be here, and there is the end of the file`. `td_full_int.lyn` printed `Ten[5, 5, 5, 5, 5]` and ended with 0. `lyn fuzz` on that `main` printed the usage and ended with 2.

`tests/dogfood/fuzz_check.lyn` runs `lyn fuzz 8` twice.
