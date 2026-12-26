# front — language FE (asm SSOT)

**In repo / only source:** `x86_64/fe.S` (and later other arches).

No C authoring. Do **not** revive `Lyn-vault/bootstrap/lyn.c`.

```bash
lyn build
```

Further FE work: patch `fe.S` directly, or self-host in `.lyn` — never a new `.c` frontend.
