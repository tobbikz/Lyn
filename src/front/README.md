# front — language FE (asm SSOT)

**In repo / only source:** `x86_64/fe.S` (and later other arches).

No C authoring. Do **not** revive `Lyn-vault/bootstrap/lyn.c`.

```bash
"$LYN_VAULT/scripts/build_lyn_fs.sh"
```

Further FE work: patch `fe.S` directly, or self-host in `.lyn` — never a new `.c` frontend.
