#!/usr/bin/env bash
# #49 — agent-throughput KPI pack (byte proxies, one JSON doc on stdout).
#
# Raw decoder tok/s belongs to the inference runtime (vLLM/GPU/quantization)
# — see README FAQ. What Lyn controls is *effective* agent throughput:
#   wire_bytes / prose_bytes / ratio   compact 3-turn wire vs markdown prose
#                                      (canonical like-for-like: wire_turn.sh)
#   e540_markdown_rejected             harness rejects non-wire replies
#   compact_budget_ok                  absolute compact budget holds
# Regression bar: ratio < 0.5 vs chatty 3-turn prose + e540_markdown_rejected.
# Primary FAQ claim = machine-checkable + fewer retries — bytes are secondary.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OUT="$(mktemp)"
trap 'rm -f "$OUT"' EXIT
if bash scripts/wire_turn.sh >"$OUT" 2>&1; then
  wire_ok=1
else
  wire_ok=0
fi

WIRE_OUT="$OUT" WIRE_OK="$wire_ok" python3 - <<'PY'
import json, os, re
txt = open(os.environ["WIRE_OUT"], encoding="utf8", errors="replace").read()
def num(key):
    m = re.search(rf"^{key}=(\d+)$", txt, re.M)
    return int(m.group(1)) if m else None
def ratio():
    m = re.search(r"^ratio_wire_over_prose=([\d.]+)$", txt, re.M)
    return float(m.group(1)) if m else None
wire = num("wire3_bytes")
prose = num("prose3_bytes")
r = ratio()
ok = os.environ["WIRE_OK"] == "1"
ratio_ok = r is not None and r < 0.5
e540 = "markdown_rejected=yes" in txt
print(json.dumps({
    "metric_pack": "agent_throughput_v1",
    "note": "PRIMARY: machine-checkable wire + E540 rejects invalid replies (fewer retries). SECONDARY: byte ratio vs chatty prose. Decoder tok/s is NOT a Lyn claim.",
    "source": "scripts/wire_turn.sh (canonical 3-turn compact-wire protocol)",
    "wire_bytes": wire,
    "prose_bytes": prose,
    "ratio_wire_over_prose": r,
    "ratio_lt_0_5": ratio_ok,
    "compact_budget_ok": "compact_budget=ok" in txt,
    "e540_markdown_rejected": e540,
    "wire_turn_ok": ok,
}, indent=2))
raise SystemExit(0 if ok and ratio_ok and e540 else 1)
PY