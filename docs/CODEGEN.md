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

## AOT surface — honest matrix (#47)

AOT (`--emit-obj` / `--build` / `--emit-asm`) **fails closed** with a clean
`compile error: for/return not in AOT yet` on constructs it cannot lower —
unlike `--native`, which silently bridges some of them to eval (#40).

Today's AOT surface (re-verify before every tag):

| Construct | AOT status |
|-----------|------------|
| Int arithmetic, `str_int`, `print` | lowers (Str statics still broken — empty output, #37) |
| `str_concat` / `str_len` / `str_slice` | missing AOT builtins — #38 |
| `for` / explicit `return` | hard error `for/return not in AOT yet` |
| recursion via dense `^` | hard error (same family) |
| `--native` parity | NOT met — silent eval bridge (#40); verbose recursion miscompiles (#35) |

**Tag/README rule:** never claim "native/AOT parity" until #35/#37/#38/#40 move;
agents planning to ship ELFs need this matrix first.
Related: [ABI.md](ABI.md) · [LOW_LEVEL.md](LOW_LEVEL.md) · F-PL-10.
