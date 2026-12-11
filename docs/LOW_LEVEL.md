# Low-level: C, assembly, native (honest)

**Question:** ¿Puedo escribir Lyn y que *corra* C o ensamblador, como hoy con Python (`py_call`)?

| Pedido | Respuesta |
|--------|-----------|
| **¿Polyglot C/asm (como `py_call`)?** | **Sí** — `c_eval` / `asm_eval` (F-PL-11): escribes C o asm *desde Lyn*, `cc` compila/corre, resultado **TAINTED**. |
| **¿Transpilar Lyn → fuente `.c` automática?** | **No** (barra: *No Lyn→C source*). Tú pones el C; Lyn no lo inventa como backend. |
| **¿Bajar Lyn mismo a máquina / binario?** | **Sí** — Cranelift JIT/AOT → `.o` / ejecutable (`--emit-obj` / `--build`). |
| **¿Ver el asm del programa Lyn?** | **Sí** — `lyn --emit-asm out.s` (listing del objeto AOT). `--disasm` = bytecode VM. |
| **¿Runtime C?** | `runtime/lyn_rt.c` se enlaza en `--build`; kernels medidos F-TL-17. |

Dos puertas distintas:

```
A) Polyglot (como Python):   .lyn  --c_eval/asm_eval-->  cc/gas  -->  TAINTED
B) Native lower (el propio Lyn): .lyn  --Cranelift-->  ELF/.s listing
```

## Paths

```bash
lyn --native examples/hello.lyn          # JIT Cranelift
lyn --emit-obj /tmp/h.o examples/hello.lyn
lyn --emit-asm /tmp/h.s examples/hello.lyn   # machine listing (+ .o sibling)
lyn --build /tmp/h examples/hello.lyn        # link lyn_rt.c + liblyn.a → ELF
/tmp/h
```

Pipeline:

```
.lyn  →  check/IR  →  Cranelift  →  ELF .o  →  (objdump) .s listing
                              ↘  cc + lyn_rt.c + liblyn.a  →  binary
```

Evidence: [CODEGEN.md](CODEGEN.md) · [MULTI_BACKEND_NORTH.md](MULTI_BACKEND_NORTH.md) · `./scripts/systems_native_smoke.sh` · **F-PL-10**.

**Note:** `--build` proves ELF + `lyn_main` / `lyn_print` / string data linked; print I/O on the AOT binary is still thinner than `--native` (JIT) — smoke checks symbols + JIT print.

**Toolchain → asm (north-star):** [ASM_MIGRATION.md](ASM_MIGRATION.md) · [ASM_BOOTSTRAP.md](ASM_BOOTSTRAP.md).  
Kernels/ABI in `runtime/`; hello C lexer (**F-ASM-04**). Not “Rust already gone.”
