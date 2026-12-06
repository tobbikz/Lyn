# Codegen / AOT path (F-TL-16 S10)

Lyn lowers programs with **Cranelift**, not by rewriting `lync` in C.

| Path | Entry | Link / runtime |
|------|--------|----------------|
| Tree-walk | `lyn` / `run_source` | interpreter |
| Bytecode VM | `--vm` | `compile` → `vm` |
| JIT native | `--native` | Cranelift JIT + `host` C ABI |
| AOT | `--emit-obj` / `--build` | Cranelift object + `runtime/lyn_rt.c` + `liblyn.a` |
| Machine asm listing | `--emit-asm` | objdump of AOT `.o` (not VM `--disasm`; not Lyn→C) — [LOW_LEVEL.md](LOW_LEVEL.md) |

Evidence bench (eval vs native):

```bash
lyn bench                     # default smoke
lyn bench corpus/hello.lyn --iters 10
cargo test -p lyn --lib perf_bench::
```

AOT is the ahead-of-time twin of `--native` (same ABI — [ABI.md](ABI.md)). LLVM is an allowed future backend; today’s measured path is Cranelift.

See also: [KERNEL_PERF.md](KERNEL_PERF.md) (F-TL-17), [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md) S10.
