# cli

Binary entrypoints.

| File | Binary | Notes |
|------|--------|-------|
| `x86_64/fs.S` | `lyn` | Freestanding (`--version`, `--safe-check`, mini print) |
| `x86_64/cli_min.S` | `lyn-hosted` | Hosted frontend (libc) until freestanding I/O lands |

Build: `$LYN_VAULT/scripts/build_lyn_fs.sh`.
