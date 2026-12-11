# front — language pipeline (Wave 1)

**Prefer:** `x86_64/fe.S` (asm, built with libc). Authoring SSOT: `../../bootstrap/lyn.c` → regenerate:

```bash
cc -O2 -S -o src/front/x86_64/fe.S bootstrap/lyn.c
```

| Surface | Status |
|---------|--------|
| Spaced / compact / verbose | live |
| Control / imports / Speak | live |
| Records `r` / enums `e` | live |
| Contracts `@pre @post @fuel` | live |
| `--fmt` | live (skeleton) |
| Bytecode | live (expr subset) |

Waves: `Lyn-vault/docs/WAVE_RECOVERY.md`
