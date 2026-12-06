#!/usr/bin/env bash
# F-PL-40 — H10 Unix domain socket JSONL peer → lyn harness.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
SOCK="${LYN_UDS_PATH:-/tmp/lyn_fleet_uds_$$.sock}"
rm -f "$SOCK"
trap 'kill ${PID:-} 2>/dev/null || true; rm -f "$SOCK"' EXIT

LYN_BIN="$LYN" SOCK="$SOCK" python3 - <<'PY' >/dev/null &
import os, socket, subprocess, tempfile
lyn = os.environ["LYN_BIN"]
path = os.environ["SOCK"]
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
srv.bind(path)
srv.listen(2)
srv.settimeout(20)

def once():
    conn, _ = srv.accept()
    conn.settimeout(10)
    buf = b""
    while b"\n" not in buf:
        chunk = conn.recv(4096)
        if not chunk:
            break
        buf += chunk
    line = buf.split(b"\n", 1)[0]
    with tempfile.NamedTemporaryFile("wb", delete=False, suffix=".json") as f:
        f.write(line)
        pth = f.name
    p = subprocess.run([lyn, "harness", pth], capture_output=True, text=True)
    try:
        os.remove(pth)
    except OSError:
        pass
    msg = (p.stdout if p.returncode == 0 else (p.stderr or p.stdout or "E540")).strip()
    conn.sendall(msg.encode() + b"\n")
    conn.close()

once()
once()
srv.close()
PY
PID=$!
sleep 0.2

echo "== uds chat.ping =="
SOCK="$SOCK" python3 - <<'PY'
import os, socket
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.settimeout(5)
s.connect(os.environ["SOCK"])
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(8192).decode().strip()
s.close()
assert "chat.ping" in out, out
print("uds_ping_ok")
PY

echo "== uds prose E540 =="
SOCK="$SOCK" python3 - <<'PY'
import os, socket
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.settimeout(5)
s.connect(os.environ["SOCK"])
s.sendall(b"Sure, UDS prose.\n")
out = s.recv(8192).decode()
s.close()
assert "E540" in out, out
print("uds_reject_ok")
PY

wait "$PID" 2>/dev/null || true
echo "OK fleet_uds_smoke"
