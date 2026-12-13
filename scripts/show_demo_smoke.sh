#!/usr/bin/env bash
# F-PUB-01/23 — show demo gate, C era. The Rust TUI dump path (smoke.lyn +
# tui_* builtins under LYN_TUI=dump) died with crates/lyn (F-ASM-99).
# Gate: `lyn demo` static C dump (demo_c) — no Rust, no tty.
# Runtime TUI demo of examples/show_demo/smoke.lyn → planned F-ASM-25.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$(./scripts/resolve_lyn.sh)}"
export LYN_ROOT="$ROOT"
out="$("$LYN" demo)"
echo "$out" | grep -q 'C frontend'
echo "$out" | grep -q 'show_demo'
echo "OK show_demo_smoke"
