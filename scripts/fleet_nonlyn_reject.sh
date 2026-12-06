#!/usr/bin/env bash
# F-PL-23 — H10 law: non-Lyn peers (no li/k wire) are rejected at the gate.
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

PORT="${LYN_FLEET_PORT_N:-17423}"
trap 'kill ${PID:-} 2>/dev/null || true' EXIT

LYN_BIN="$LYN" PORT="$PORT" python3 - <<'PY' >/dev/null &
import os, socket, subprocess, tempfile
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", port))
srv.listen(2)
srv.settimeout(20)

def once():
    conn, _ = srv.accept()
    conn.settimeout(8)
    buf = b""
    while b"\n" not in buf:
        chunk = conn.recv(4096)
        if not chunk:
            break
        buf += chunk
    line = buf.split(b"\n", 1)[0]
    with tempfile.NamedTemporaryFile("wb", delete=False, suffix=".json") as f:
        f.write(line)
        path = f.name
    p = subprocess.run([lyn, "harness", path], capture_output=True, text=True)
    try:
        os.remove(path)
    except OSError:
        pass
    msg = (p.stderr or p.stdout or "E540").strip()
    conn.sendall(msg.encode() + b"\n")
    conn.close()
    return p.returncode

# First peer: foreign/non-Lyn JSON (no li/k) → must fail
rc1 = once()
# Second: valid wire → must pass
rc2 = once()
srv.close()
raise SystemExit(0 if rc1 != 0 and rc2 == 0 else 1)
PY
PID=$!
sleep 0.25

echo "== nonlyn 1) foreign JSON without lyn_intent =="
python3 - <<PY
import socket
s = socket.create_connection(("127.0.0.1", $PORT), timeout=5)
s.sendall(b'{"hello":"world","agent":"not-lyn"}\n')
out = s.recv(4096).decode()
s.close()
assert "E540" in out, out
print("nonlyn_reject_ok", out[:80].replace("\n"," "))
PY

echo "== nonlyn 2) Lyn wire still accepted =="
python3 - <<PY
import socket
s = socket.create_connection(("127.0.0.1", $PORT), timeout=5)
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(4096).decode()
s.close()
assert "chat.ping" in out or '"k"' in out, out
print("lyn_peer_ok", out[:80])
PY

wait "$PID"
echo "OK fleet_nonlyn_reject"
