# Codegen / backends (F-TL-16+)

Lyn **lowers itself** with Cranelift (and related paths). It does **not** claim Lyn→C source transpile. Toolchain host today is Rust (`lync`); glory is Lyn as substrate + native/`lyn_rt.c`, not rewriting the compiler for ideology ([VISION.md](VISION.md) · [WAVE_SPECTRUM_E2E.md](WAVE_SPECTRUM_E2E.md)).

## Backend matrix

| Path | Entry | Role | Honesty |
|------|--------|------|---------|
| **eval** | `lyn` / `--run` | Reference interpreter — full language + kits | Full surface |
| **VM** | `--vm` · `--disasm` | Bytecode fast path | Core compute; re-verify contracts on your corpus |
| **native** | `--native` | Cranelift JIT + host C ABI | `lyn test … --parity` → eval ≡ vm ≡ native; gaps **skip** or #40 bridge notice |
| **AOT** | `--emit-obj` · `--emit-asm` · `--build <out> <file>` | Cranelift object + `runtime/lyn_rt.c` + `liblyn.a` | **Narrow** surface; unsupported → fail-closed **E400** + hint (F-LANG-02) |
| **web** | `--web <out.html>` | HTML/DOM host emit | Separate lower — not native ELF |

```bash
lyn bench                              # eval vs native smoke
lyn bench corpus/hello.lyn --iters 10
lyn test corpus/native_rec.lyn --parity
lyn --build /tmp/hi corpus/hello.lyn && /tmp/hi
cargo test -p lyn --lib perf_bench::
cargo test -p lyn --test aot_hot
```

AOT is the ahead-of-time twin of `--native` (same ABI — [ABI.md](ABI.md)). LLVM is an allowed future backend; today’s measured path is Cranelift.

See also: [KERNEL_PERF.md](KERNEL_PERF.md) · [LOW_LEVEL.md](LOW_LEVEL.md) · [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md).

## AOT surface — honest matrix

AOT **fails closed** on constructs it cannot lower (unlike `--native`, which may bridge with a stderr notice — #40).

| Construct | AOT status |
|-----------|------------|
| Int arithmetic, `str_int`, `print` | lowers (#37 Str `.rodata` + `lyn_cstr_trust`) |
| `str_concat` / `str_len` / `str_slice` | lowers — host ABI parity with `--native` (#38) |
| `wrapping_add` / `wrapping_sub` / `wrapping_mul` | lowers via `lyn_kernel_i64_*` (**F-ASM-02**; mul = hand asm) |
| record literals / field access / ctor+record patterns | lowers |
| unsupported builtin (`str_format`, `json_*`, …) | honest **E400** + hint → use `--run`/`--vm`/`--native` |
| `for` / explicit `return` | fail-closed `for/return not in AOT yet` |
| recursion via dense `^` | fail-closed (same family) |
| self-recursion (dense-if tail, `corpus/native_rec.lyn`) | **`--native` + AOT OK** (F-LANG-01) · `scripts/aot_native_rec_smoke.sh` |

**Rule:** do not market “AOT ≡ full language.” Parity bar for agents is **eval ≡ vm ≡ native**; AOT is a measured narrow lower.
