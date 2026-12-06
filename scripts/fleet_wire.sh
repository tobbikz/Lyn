#!/usr/bin/env bash
# Planetary H10 micro-fleet: Agent A → harness → Zap peer → harness → Agent B (F-PL-09).
# No markdown SSOT. Rejects prose mid-fleet (E540).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found (build: cargo build -p lync — or lyn make)" >&2
  exit 1
fi

FLEET="$ROOT/corpus/harness/fleet"
OUT="$FLEET/out"
mkdir -p "$OUT"
rm -f "$OUT"/*

echo "== fleet 1) Agent A chat.ping → harness =="
"$LYN" harness "$FLEET/a_ping.json" | tee "$OUT/a_gated.json" >/dev/null
grep -qE '"li"|"lyn_intent"' "$OUT/a_gated.json"
grep -q 'chat.ping' "$OUT/a_gated.json"

echo "== fleet 2) Zap-shaped peer handles gated A =="
export LYN_FLEET_IN="$OUT/a_gated.json"
"$LYN" "$ROOT/corpus/harness/fleet/zap_peer.lyn" | tee "$OUT/zap_raw.txt" >/dev/null
python3 - <<'PY'
from pathlib import Path
lines = [ln.strip() for ln in Path("corpus/harness/fleet/out/zap_raw.txt").read_text().splitlines() if ln.strip()]
assert lines, "zap produced no output"
reply = lines[-1]
assert "chat.pong" in reply, reply
Path("corpus/harness/fleet/out/zap_reply.json").write_text(reply)
print("zap_peer_ok", reply[:120])
PY

echo "== fleet 3) Zap reply → harness (re-gate) =="
"$LYN" harness "$OUT/zap_reply.json" | tee "$OUT/zap_gated.json" >/dev/null
grep -qE '"li"|"lyn_intent"|"harness"' "$OUT/zap_gated.json"

echo "== fleet 4) Agent B ack → harness =="
python3 - <<'PY' >"$OUT/b_ack.json"
import json
from pathlib import Path
z = json.loads(Path("corpus/harness/fleet/out/zap_gated.json").read_text())
# Prefer compact ack regardless of zap body shape.
out = {"li": 1, "k": "t.a", "c": 1, "r": "I", "b": "1", "f": 4}
print(json.dumps(out, separators=(",", ":")))
PY
"$LYN" harness "$OUT/b_ack.json" | tee "$OUT/b_gated.json" >/dev/null
grep -q '"k":"t.a"' "$OUT/b_gated.json"

echo "== fleet 5) Markdown mid-fleet must E540 =="
if "$LYN" harness "$FLEET/mid_markdown.txt" >"$OUT/mid_bad.out" 2>"$OUT/mid_bad.err"; then
  echo "E: markdown accepted in fleet" >&2
  exit 1
fi
if ! grep -q 'E540' "$OUT/mid_bad.err" 2>/dev/null && ! grep -q 'E540' "$OUT/mid_bad.out" 2>/dev/null; then
  cat "$OUT/mid_bad.err" "$OUT/mid_bad.out" >&2
  echo "E: expected E540" >&2
  exit 1
fi

echo "== fleet 6) peer count =="
python3 - <<'PY'
from pathlib import Path
peers = ["a_gated.json", "zap_gated.json", "b_gated.json"]
for p in peers:
    assert Path("corpus/harness/fleet/out", p).is_file(), p
print("peers=3", "graph=A→Zap→B", "markdown_ssot=no")
PY

echo "OK fleet_wire"
