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
| Int arithmetic, `str_int`, `print` | lowers — Str literals/vars print correctly (#37 fixed: `.rodata` statics are registered via the `lyn_cstr_trust` host ABI so provenance guards accept them) |
| `str_concat` / `str_len` / `str_slice` | lowers — same host ABI as `--native`, char-based semantics with eval/VM parity (#38) |
| record literals / field access / ctor+record patterns | lowers (static names registered via `lyn_cstr_trust`, #37) |
| unsupported builtin (e.g. `str_format`, `json_*`, `random_*`) | honest `E400`: "`X` is not supported by the AOT backend (supported: …) — use --run/--vm/--native" (#38) |
| `for` / explicit `return` | hard error `for/return not in AOT yet` |
| recursion via dense `^` | hard error (same family) |
| self-recursion (dense-if tail, e.g. `corpus/native_rec.lyn`) | **`--native` OK** (parity green). **AOT `--build` may emit a binary that SIGSEGVs** — not ship-ready; **F-LANG-01** must fail-closed or match native before marketing |
| `--native` parity | `lyn test --parity` runs **all three** backends and diffs stdout (#35): eval ≡ vm ≡ native. Self-recursion miscompiles fixed (tail-value dense-if/match bodies return the branch value). Native gaps (builtins the codegen does not lower yet) are reported as honest `skip`s, never false greens; wave1-feature modules bridge to eval with the #40 stderr notice. |

**Tag/README rule (v0.2.0):** #35/#37/#38/#47 closed for JIT/parity + AOT Str/print surface;
#40 bridge notice keeps remaining eval fallbacks honest. **Do not** claim AOT≡native until
**F-LANG-01** closes recursion AOT (fail-closed or parity). Agents shipping ELFs need this matrix first.
Related: [ABI.md](ABI.md) · [LOW_LEVEL.md](LOW_LEVEL.md) · [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · F-PL-10.
