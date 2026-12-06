#!/usr/bin/env bash
# F-PL-14 — H10 micro multi-host: two TCP peers (simulated hosts) + lyn harness gate.
# Not localhost inbox files only — JSONL over TCP between processes.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi

PORT_A="${LYN_FLEET_PORT_A:-17420}"
PORT_B="${LYN_FLEET_PORT_B:-17421}"
OUT=$(mktemp -d)
trap 'kill ${PID_A:-} ${PID_B:-} 2>/dev/null || true; rm -rf "$OUT"' EXIT

# Each "host" = TCP line server: read JSON line → lyn harness → write gated line back.
start_host() {
  local port="$1" name="$2"
  LYN_BIN="$LYN" PORT="$port" NAME="$name" python3 - <<'PY' >/dev/null &
import os, socket, subprocess
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
name = os.environ["NAME"]
srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", port))
srv.listen(1)
srv.settimeout(15)
conn, _ = srv.accept()
conn.settimeout(10)
buf = b""
while b"\n" not in buf:
    chunk = conn.recv(4096)
    if not chunk:
        break
    buf += chunk
line = buf.split(b"\n", 1)[0]
path = f"/tmp/lyn_fleet_{name}_{port}.json"
open(path, "wb").write(line)
p = subprocess.run([lyn, "harness", path], capture_output=True, text=True)
try:
    os.remove(path)
except OSError:
    pass
err = (p.stderr or "").strip()
out = (p.stdout or "").strip()
if p.returncode != 0:
    msg = err if "E540" in err else (err or out or "E540")
    conn.sendall(msg.encode() + b"\n")
else:
    conn.sendall(out.encode() + b"\n")
conn.close()
srv.close()
PY
  echo $!
}

echo "== multihost 1) start peers A/B =="
PID_A=$(start_host "$PORT_A" a)
PID_B=$(start_host "$PORT_B" b)
sleep 0.2

echo "== multihost 2) client → host A (chat.ping) =="
python3 - <<PY
import json, socket
s = socket.create_connection(("127.0.0.1", $PORT_A), timeout=5)
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(4096).decode().strip()
s.close()
assert "chat.ping" in out or '"k"' in out, out
open("$OUT/a_out.json","w").write(out)
print("A_ok", out[:100])
PY

echo "== multihost 3) client → host B (markdown must fail path) =="
python3 - <<PY
import socket
s = socket.create_connection(("127.0.0.1", $PORT_B), timeout=5)
s.sendall(b"Sure, host B is fine in prose.\n")
out = s.recv(4096).decode().strip()
s.close()
assert "E540" in out, out
print("B_reject_ok", out[:80])
PY

wait "$PID_A" 2>/dev/null || true
# B may still be waiting if we connected — already done
kill "$PID_B" 2>/dev/null || true

echo "peers=2 transport=tcp jsonl=1 markdown_ssot=no"
echo "OK fleet_multihost"
