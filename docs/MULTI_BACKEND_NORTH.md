# Multi-backend north (7 points)

Language-first bar after Zap dogfood. Apps (Zap) are drivers — [KERNEL.md](KERNEL.md).

Status **MET** (2026-12-05) = evidence exists in-tree; not “best of all worlds forever.”

| # | Point | Meaning | Evidence |
|---|--------|---------|----------|
| 1 | **No Lyn→C source** | Cranelift → machine code; `lyn_rt.c` thin link runtime only | [CODEGEN.md](CODEGEN.md) · `runtime/lyn_rt.c` |
| 2 | **One semantics, many backends** | eval ≡ vm ≡ native (AOT twin of JIT) | `crates/lyn/tests/agent_contract.rs` · corpus parity |
| 3 | **JIT + AOT** | Session speed vs linked binary | `--native` / `--emit-obj` / `--build` · CODEGEN |
| 4 | **Hot-patch / reload** | Mutate live fns without C pipeline rewrite | `lyn::hot` · `tests/aot_hot.rs` · `native_reload_swaps_output` |
| 5 | **Owned ABI** | Strings/heap/tasks under Lyn contract; FFI out when needed | [ABI.md](ABI.md) · [HOST_KITS.md](HOST_KITS.md) · `memory_abi_ub` |
| 6 | **Cranelift now, LLVM later** | Embed-friendly today; stronger opts optional later | CODEGEN.md |
| 7 | **First-class multi-backend + agent wire** | Honest map + compact `lyn_intent`/`lyn_ir` gate | this doc · [HARNESS.md](HARNESS.md) · `./scripts/wire_turn.sh` |

## Agent wire (same north)

Inter-agent default = **compact** `lyn_intent` / `lyn_ir` JSON — not free prose ([HARNESS.md](HARNESS.md), F-TL-15). Short kinds (`t.sum`, `t.sum.r`, `t.sum.a`). Harness outbox is compact (no pretty). Cursor chat may still speak NL; the **gate** is `lyn harness`.

```bash
lyn harness corpus/harness/inbox_intent.json
lyn --ir-envelope path.lyn
./scripts/wire_turn.sh   # A→B→A + compact ≤ prose budget
```

Verdict: wire works; compact short-key outbox **≤** short-prose on the sum toy (`wire_turn` ratio ~0.99); win = gateability + E540 + bytes.

**Near north (incl. Zap peer): 100%** — [NEAR_NORTH.md](NEAR_NORTH.md).
