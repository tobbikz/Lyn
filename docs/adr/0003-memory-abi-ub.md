# ADR 0003 — Memory model, ABI, and UB as living standards

## Status

Accepted

## Context

Industrial maturity needs peinado de memoria/ABI/UB. Lyn’s audience is agents; human committee speed is the wrong bottleneck.

## Decision

1. Maintain [MEMORY_MODEL.md](../MEMORY_MODEL.md), [ABI.md](../ABI.md), [UB.md](../UB.md) as SSOT.  
2. Prefer **defined errors** over undefined behavior.  
3. Drive progress via [AGENT_STANDARDS_LOOP.md](../AGENT_STANDARDS_LOOP.md) + dogfood.  
4. Known native `/0` gap is tracked in UB.md until parity with eval/vm.

## Consequences

Standards work is continuous; Zap dogfood feeds the loop but does not replace it.
