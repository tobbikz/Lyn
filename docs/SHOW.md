# Show / public post briefing (anti-flank)

Use this when posting Reddit / Show HN / X. **Goalpost honesty:** early AI-first language for agents — not “production OS” / not “quantum computer” / not “faster GPUs.”

## One-paragraph lead (paste)

> **EVERYTHING RUNS WITH LYN** — substrate under programs, peers, and hosts (wire, effects, certainty, compute, execution). Not an AI-only tool; not Markdown-as-protocol. Compact Lyn / `lyn_ir`; prose → **E540**. Kits → **TAINTED** until `verify_gate`. Native/AOT real but narrow. Zap = dogfood. Evidence: `lyn audit` · `./scripts/show_30s.sh` · [VISION.md](VISION.md).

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

## If asked about quantum / PQC

> CPU state-vector sim + HostCall kit doors (TAINTED). Real QPU path and complete PQC are north-star issues — not this release’s marketing surface.

## Links

- Release: GitHub `v0.3.0`+
- Matrix: [README](../README.md) · [CODEGEN.md](CODEGEN.md)
- Next: [NEXT_LANGUAGE.md](NEXT_LANGUAGE.md)
