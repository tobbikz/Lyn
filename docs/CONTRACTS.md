# Contracts + budgets (F-AG-04 / F-HF-04)

Pre/postconditions and step budgets on functions. Enforced on **check + tree-walk eval** (`lyn` / `lyn test`). VM/native do not lower contracts yet (use eval for contract dogfood).

## Syntax

After effects, before the body:

```
f name(args)>Ret/effects@pre{bool}@post{bool}@fuel{N}{ body }
```

| Clause | Meaning |
|--------|---------|
| `@pre{e}` | `e` must be `Bool` and **true** at entry (params in scope) |
| `@post{e}` | `e` must be `Bool` and **true** after return; may use **`ret`** |
| `@fuel{N}` | at most `N` statements in this frame (incl. loop iters); else **E504** |

Order of `@pre` / `@post` / `@fuel` is free; each at most once.

## Errors

| Code | When |
|------|------|
| **E503** | `@pre` / `@post` false or non-Bool at runtime |
| **E504** | fuel exhausted |
| **E300** | `@pre`/`@post` not Bool at check |

## Example

```lyn
m contracts
f abs(x:I)>I@pre{x!=0}@post{ret>0}@fuel{32}{
  ?x<0{^0-x}:{^x}
}
```

Corpus: `corpus/contracts.lyn`.

## Capabilities note

Effects (`/io`, `/fs`, …) remain the capability gate (declare-to-pay). `@fuel` is the **budget** half of F-HF-04; process-wide hard quotas: [QUOTA.md](QUOTA.md) (F-AG-10); sandbox: [SANDBOX.md](SANDBOX.md) (F-AG-11).
