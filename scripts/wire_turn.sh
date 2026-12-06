#!/usr/bin/env bash
# Real A→harness→B→harness wire smoke (F-TL-15). Compact short-key outbox.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found (build: cargo build -p lync)" >&2
  exit 1
fi

TURN="$ROOT/corpus/harness/turns"
OUT="$TURN/out"
mkdir -p "$OUT"
rm -f "$OUT"/*

echo "== 1) A task intent → harness =="
"$LYN" harness "$TURN/a1_task.json" | tee "$OUT/a1_gated.json" >/dev/null
grep -qE '"li"|"lyn_intent"' "$OUT/a1_gated.json"
grep -q 't.s' "$OUT/a1_gated.json"
python3 - <<'PY'
from pathlib import Path
t = Path("corpus/harness/turns/out/a1_gated.json").read_text()
assert "\n" not in t.strip(), "harness outbox must be compact (no pretty)"
assert '"k"' in t or '"kind"' in t
print("a1_compact_ok", len(t.encode()))
PY

echo "== 2) B must NOT answer markdown (E540) =="
if "$LYN" harness "$TURN/b1_bad_markdown.txt" >"$OUT/b1_bad.out" 2>"$OUT/b1_bad.err"; then
  echo "E: markdown was accepted" >&2
  exit 1
fi
if ! grep -q 'E540' "$OUT/b1_bad.err" 2>/dev/null && ! grep -q 'E540' "$OUT/b1_bad.out" 2>/dev/null; then
  cat "$OUT/b1_bad.err" "$OUT/b1_bad.out" >&2
  echo "E: expected E540 on markdown" >&2
  exit 1
fi

echo "== 3) B reply intent (computed from A body) =="
python3 - <<'PY' >"$OUT/b1_reply.json"
import json
from pathlib import Path
a = json.loads(Path("corpus/harness/turns/out/a1_gated.json").read_text())
raw = a.get("b") if "b" in a else a.get("body")
body = json.loads(raw)
if isinstance(body, list):
    *args, want = body
else:
    args = body.get("a") or body.get("args")
    want = body.get("w") if "w" in body else body.get("want")
got = sum(args)
assert got == want, (got, want)
# Dense body: got as bare decimal string (not JSON object).
out = {"li": 1, "k": "t.r", "c": 1, "r": "I", "b": str(got), "f": 8}
print(json.dumps(out, separators=(",", ":")))
PY
"$LYN" harness "$OUT/b1_reply.json" | tee "$OUT/b1_gated.json" >/dev/null
grep -q '"k":"t.r"' "$OUT/b1_gated.json"
python3 - <<'PY'
import json
from pathlib import Path
g = json.loads(Path("corpus/harness/turns/out/b1_gated.json").read_text())
raw = g.get("b") if "b" in g else g.get("body")
assert int(raw) == 15, raw
print("b1_body_ok", raw)
PY

echo "== 4) A ack from B reply (A←B→A close) =="
python3 - <<'PY' >"$OUT/a2_ack.json"
import json
from pathlib import Path
b = json.loads(Path("corpus/harness/turns/out/b1_gated.json").read_text())
raw = b.get("b") if "b" in b else b.get("body")
assert int(raw) == 15
out = {"li": 1, "k": "t.a", "c": 1, "r": "I", "b": "1", "f": 4}
print(json.dumps(out, separators=(",", ":")))
PY
"$LYN" harness "$OUT/a2_ack.json" | tee "$OUT/a2_gated.json" >/dev/null
grep -q '"k":"t.a"' "$OUT/a2_gated.json"

echo "== 5) lyn_ir envelope round-trip =="
TMP=$(mktemp --suffix=.lyn)
cat >"$TMP" <<'EOF'
m wire_ping
.f main()>U/io{print("pong")}
EOF
"$LYN" --ir-envelope "$TMP" >"$OUT/c1_ir.json"
rm -f "$TMP"
"$LYN" harness "$OUT/c1_ir.json" | tee "$OUT/c1_gated.json" >/dev/null
grep -q '"harness":"ok"' "$OUT/c1_gated.json"

echo "== 6) size vs prose (efficiency proxy) =="
python3 - <<'PY'
from pathlib import Path
prose = """Sure, I looked at the task. The numbers 7 and 8 sum to 15, which matches the wanted result. Hope that helps!"""
wire_bytes = sum(
    Path(p).stat().st_size
    for p in [
        "corpus/harness/turns/out/a1_gated.json",
        "corpus/harness/turns/out/b1_gated.json",
        "corpus/harness/turns/out/a2_gated.json",
    ]
)
prose3 = prose + "\nGot it, thanks — 15 is correct.\nAcknowledged."
ratio = wire_bytes / len(prose3.encode())
print(f"prose3_bytes={len(prose3.encode())}")
print(f"wire3_bytes={wire_bytes}")
print(f"ratio_wire_over_prose={ratio:.2f}")
print("machine_checkable=wire_yes prose_no")
print("markdown_rejected=yes")
# Prior pretty+long-key baseline was ~420B; compact short-key must beat prose.
assert wire_bytes <= len(prose3.encode()), f"compact wire must be ≤ prose (got {ratio:.2f})"
assert wire_bytes < 250, f"absolute compact budget (got {wire_bytes})"
print("compact_budget=ok")
PY

echo "OK wire_turn"
