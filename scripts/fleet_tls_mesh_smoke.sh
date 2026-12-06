#!/usr/bin/env bash
# F-PL-35 — H10 TLS mesh: 3 peers (A/B/C), each gates with lyn harness.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
BASE="${LYN_TLS_MESH_BASE:-17450}"
DIR=$(mktemp -d)
trap 'kill ${PIDS[@]:-} 2>/dev/null || true; rm -rf "$DIR"' EXIT
PIDS=()

openssl req -x509 -newkey rsa:2048 -keyout "$DIR/key.pem" -out "$DIR/cert.pem" \
  -days 1 -nodes -subj "/CN=lyn-tls-mesh" >/dev/null 2>&1

start_peer() {
  local port=$1
  LYN_BIN="$LYN" PORT="$port" CERT="$DIR/cert.pem" KEY="$DIR/key.pem" python3 - <<'PY' >/dev/null &
import os, ssl, socket, subprocess, tempfile
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(os.environ["CERT"], os.environ["KEY"])
srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", port))
srv.listen(4)
ss = ctx.wrap_socket(srv, server_side=True)
ss.settimeout(60)
while True:
    try:
        conn, _ = ss.accept()
    except Exception:
        break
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
        path = f.name
    p = subprocess.run([lyn, "harness", path], capture_output=True, text=True)
    try:
        os.remove(path)
    except OSError:
        pass
    msg = (p.stdout if p.returncode == 0 else (p.stderr or p.stdout or "E540")).strip()
    conn.sendall(msg.encode() + b"\n")
    conn.close()
ss.close()
srv.close()
PY
  PIDS+=($!)
}

PA=$((BASE))
PB=$((BASE + 1))
PC=$((BASE + 2))
start_peer "$PA"
start_peer "$PB"
start_peer "$PC"
sleep 0.35

tls_send() {
  local port=$1
  local payload=$2
  PORT="$port" PAYLOAD="$payload" python3 - <<'PY'
import os, ssl, socket
ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE
raw = socket.create_connection(("127.0.0.1", int(os.environ["PORT"])), timeout=5)
s = ctx.wrap_socket(raw, server_hostname="lyn-tls-mesh")
s.sendall(os.environ["PAYLOAD"].encode() + b"\n")
out = s.recv(8192).decode().strip()
s.close()
print(out)
PY
}

echo "== mesh A chat.ping =="
out=$(tls_send "$PA" '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}')
echo "$out" | grep -q chat.ping

echo "== mesh B t.a =="
out=$(tls_send "$PB" '{"li":1,"k":"t.a","c":1,"r":"I","b":"1","f":4}')
echo "$out" | grep -q '"k"'

echo "== mesh C prose E540 =="
out=$(tls_send "$PC" 'Sure, mesh prose.')
echo "$out" | grep -q E540

echo "== mesh A still accepts after C =="
out=$(tls_send "$PA" '{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}')
echo "$out" | grep -q chat.ping

echo "peers=3 transport=tls jsonl=1 markdown_ssot=no"
echo "OK fleet_tls_mesh_smoke"
