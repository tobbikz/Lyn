# front — complete language pipeline

| Surface | Status |
|---------|--------|
| Spaced-dense | live |
| Compact (`m/name`) | live |
| Verbose (`module`/`fn`/`let`/`if`/`while`) | live |
| Control `?` `@` `#` `%` | live |
| Imports → `src/lang/*.lyn` | live |
| Speak `wire_out` | live |
| Bytecode compile/VM | live (expr subset) |

SSOT implementation: `Lyn-vault/bootstrap/lyn.c`  
Build: `$LYN_VAULT/scripts/build_lyn_fs.sh`  
Smoke: `$LYN_VAULT/scripts/full_lang_smoke.sh`
