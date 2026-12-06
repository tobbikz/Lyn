#!/usr/bin/env bash
# F-PL-17 — H10: Zap as TCP peer (multi-host graph includes product wire).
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

PORT_Z="${LYN_FLEET_PORT_Z:-17422}"
trap 'kill ${PID_Z:-} 2>/dev/null || true' EXIT

echo "== zap-tcp 1) Zap peer listen =="
LYN_BIN="$LYN" ROOT="$ROOT" PORT="$PORT_Z" python3 - <<'PY' >/dev/null &
import os, socket, subprocess, tempfile
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
root = os.environ["ROOT"]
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
# Gate first (LLM/host law), then Zap product handle.
with tempfile.NamedTemporaryFile("wb", delete=False, suffix=".json") as f:
    f.write(line)
    gated_in = f.name
g = subprocess.run([lyn, "harness", gated_in], capture_output=True, text=True)
os.remove(gated_in)
if g.returncode != 0:
    conn.sendall(((g.stderr or g.stdout or "E540").strip()).encode() + b"\n")
    conn.close(); srv.close(); raise SystemExit(0)
with tempfile.NamedTemporaryFile("w", delete=False, suffix=".json") as f:
    f.write(g.stdout.strip())
    path = f.name
env = os.environ.copy()
env["LYN_FLEET_IN"] = path
z = subprocess.run([lyn, f"{root}/corpus/harness/fleet/zap_peer.lyn"], capture_output=True, text=True, env=env)
os.remove(path)
out = (z.stdout or "").strip().splitlines()
reply = out[-1] if out else ""
if z.returncode != 0 or not reply:
    conn.sendall(((z.stderr or "E542:zap").strip()).encode() + b"\n")
else:
    # Re-gate Zap outbox
    with tempfile.NamedTemporaryFile("w", delete=False, suffix=".json") as f:
        f.write(reply)
        rp = f.name
    g2 = subprocess.run([lyn, "harness", rp], capture_output=True, text=True)
    os.remove(rp)
    if g2.returncode != 0:
        conn.sendall(((g2.stderr or reply).strip()).encode() + b"\n")
    else:
        conn.sendall(g2.stdout.strip().encode() + b"\n")
conn.close()
srv.close()
PY
PID_Z=$!
sleep 0.25

echo "== zap-tcp 2) client chat.ping → Zap over TCP =="
python3 - <<PY
import socket
s = socket.create_connection(("127.0.0.1", $PORT_Z), timeout=8)
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(8192).decode().strip()
s.close()
assert "chat.pong" in out, out
print("zap_tcp_ok", out[:120])
PY

wait "$PID_Z" 2>/dev/null || true
echo "OK fleet_zap_tcp"
