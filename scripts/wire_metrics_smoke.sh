#!/usr/bin/env bash
# F-PL-32 — wire turn metrics: bytes, E540 count, accept count (JSON artifact).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VAULT="$("$ROOT/scripts/lyn_vault.sh")"
PACK="$VAULT/pack"
cd "$ROOT"
export LYN="${LYN:-$ROOT/target/debug/lyn}"
export LYN_WIRE_METRICS_OUT="${LYN_WIRE_METRICS_OUT:-$PACK/wire-metrics.json}"

python3 - <<'PY'
import json, subprocess, os, time
lyn = os.environ["LYN"]
path = os.environ["LYN_WIRE_METRICS_OUT"]
cases = [
    ("accept", '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}'),
    ("accept", '{"li":1,"k":"t.a","c":1,"r":"I","b":"1","f":4}'),
    ("reject", "Sure, here is markdown 15"),
    ("reject", '{"hello":"not-lyn"}'),
]
accepted = 0
rejected = 0
bytes_in = 0
bytes_out = 0
t0 = time.time()
details = []
for expect, raw in cases:
    bytes_in += len(raw.encode())
    p = subprocess.run([lyn, "llm-gate", "check", "-"], input=raw, text=True, capture_output=True)
    ok = p.returncode == 0
    out = (p.stdout or "").strip()
    err = (p.stderr or "").strip()
    if ok:
        accepted += 1
        bytes_out += len(out.encode())
        details.append({"expect": expect, "ok": 1, "out_bytes": len(out.encode())})
    else:
        rejected += 1
        details.append({"expect": expect, "ok": 0, "e540": "E540" in err or "E540" in out})
        assert expect == "reject", (expect, err, out)
        assert "E540" in err or "E540" in out
    if expect == "accept":
        assert ok, (err, out)
ms = int((time.time() - t0) * 1000)
report = {
    "lyn_wire_metrics": 1,
    "id": "F-PL-32",
    "accepted": accepted,
    "rejected_e540": rejected,
    "bytes_in": bytes_in,
    "bytes_out": bytes_out,
    "ms": ms,
    "details": details,
}
open(path, "w").write(json.dumps(report, indent=2) + "\n")
assert accepted == 2 and rejected == 2
print(json.dumps({"ok": 1, "path": path, "accepted": accepted, "rejected_e540": rejected}))
PY
echo "OK wire_metrics_smoke"
