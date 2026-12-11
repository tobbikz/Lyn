# front — language FE (asm in-tree)

**In repo:** `x86_64/fe.S` only (F-ASM-100).

**Authoring (not in git):** `~/Projects/Lyn-vault/bootstrap/lyn.c`

```bash
cc -O2 -S -o src/front/x86_64/fe.S "$LYN_VAULT/bootstrap/lyn.c"
"$LYN_VAULT/scripts/build_lyn_fs.sh"
```
