# Show / public post briefing (anti-flank)

Use this when posting Reddit / Show HN / X. **Goalpost honesty:** early AI-first language for agents — not “production OS” / not “quantum computer” / not “faster GPUs.”

## One-paragraph lead (paste)

> **EVERYTHING RUNS WITH LYN.** Lyn is the layer underneath — one shared physics for programs, peers, fleets, and hosts: wire · effects · certainty · memory · compute · execution. Prose → **E540**. Kits → **TAINTED** until `verify_gate`. Evidence: `lyn audit` · `./scripts/show_30s.sh` · [VISION.md](VISION.md).

## Do say

- Agents write Lyn; humans can read it; wire ≠ Markdown
- Call / port / lower doors — no mythic transpile
- Measured gates: E301 / E540 / TAINTED · `scripts/show_30s.sh`
- Throughput = **machine-checkable + fewer retries**; bytes secondary (`ratio < 0.5` vs chatty prose in KPI pack)

## Do not say / do not title

- “Quantum language” / “post-quantum crypto ready” / real QPU claims
- “Mojo” (let critics; answer: not PyTorch; ML via kits)
- “Native/AOT parity with full language” / “drop-in for everyone”
- Decoder tokens/s wins

## 60-second repro

```bash
# after install or: cargo build -p lync --bin lyn
lyn --version
lyn examples/hello.lyn
./scripts/show_30s.sh
./scripts/agent_throughput_bench.sh   # JSON: e540 + ratio_lt_0_5
```

## Visual KPI paste (posts)

```bash
lyn demo                               # cwd-independent (after lyn make install)
# or from checkout:
lyn examples/show_demo/main.lyn        # Lyn TUI (black) · n/p · q/Esc
LYN_TUI=dump lyn examples/show_demo/smoke.lyn
./scripts/lyngrep.sh needle path
```

- **App:** [`examples/show_demo/main.lyn`](../examples/show_demo/main.lyn) — `tui_*` kit chrome. `lyn demo` resolves via `$LYN_ROOT` → checkout walk → `~/.local/share/lyn` → `~/Projects/lyn`. Non-TTY exits after scoreboard (no hang). KPI figures = last measured `dense_token_kpi` + `agent_throughput`.
- **Copy SSOT:** [`examples/show_demo/PRODUCT_DIGEST.md`](../examples/show_demo/PRODUCT_DIGEST.md)


## If asked about quantum / PQC

> CPU state-vector sim + HostCall kit doors (TAINTED). Real QPU path and complete PQC are north-star issues — not this release’s marketing surface.

## Links

- Release: GitHub `v1.0.0`+
- Matrix: [README](../README.md) · [CODEGEN.md](CODEGEN.md)
- Next: [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md)
