# Low-level: C, assembly, native (honest)

**Question:** ¿Lyn puede crear código de bajo nivel como ensamblador o C?

| Pedido | Respuesta |
|--------|-----------|
| **¿Transpilar Lyn → fuente `.c`?** | **No** (barra multi-backend: *No Lyn→C source*). |
| **¿Bajar a código máquina / binario?** | **Sí** — Cranelift JIT/AOT → `.o` / ejecutable. |
| **¿Ver ensamblador?** | **Sí** — `lyn --emit-asm out.s` (listing máquina del objeto AOT). `--disasm` es bytecode VM, no asm CPU. |
| **¿Usar C?** | **Sí, como runtime/foreign** — `runtime/lyn_rt.c` se *enlaza* en `--build`; kernels medidos en C (`lyn_kernels.c`); FFI/kits C/C++ detrás de aduana. |
| **¿Escribir asm a mano como producto?** | Solo hot kernels medidos (F-TL-17) — no reescribir `lync` en asm. |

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
