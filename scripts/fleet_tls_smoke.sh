#!/usr/bin/env bash
# F-PL-31 — H10 TLS multi-host: Lyn harness behind Python TLS peer (self-signed).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
PORT="${LYN_TLS_PORT:-17443}"
DIR=$(mktemp -d)
trap 'kill ${PID:-} 2>/dev/null || true; rm -rf "$DIR"' EXIT

openssl req -x509 -newkey rsa:2048 -keyout "$DIR/key.pem" -out "$DIR/cert.pem" \
  -days 1 -nodes -subj "/CN=lyn-fleet-tls" >/dev/null 2>&1

LYN_BIN="$LYN" PORT="$PORT" CERT="$DIR/cert.pem" KEY="$DIR/key.pem" python3 - <<'PY' >/dev/null &
import os, ssl, socket, subprocess, tempfile
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(os.environ["CERT"], os.environ["KEY"])
srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", port))
srv.listen(2)
ss = ctx.wrap_socket(srv, server_side=True)
ss.settimeout(20)

def once():
    conn, _ = ss.accept()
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

once()
once()
ss.close()
srv.close()
PY
PID=$!
sleep 0.3

echo "== tls 1) chat.ping over TLS =="
python3 - <<PY
import ssl, socket
ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE
raw = socket.create_connection(("127.0.0.1", $PORT), timeout=5)
s = ctx.wrap_socket(raw, server_hostname="lyn-fleet-tls")
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(8192).decode().strip()
s.close()
assert "chat.ping" in out or '"k"' in out, out
print("tls_ping_ok", out[:80])
PY

echo "== tls 2) prose rejected over TLS =="
python3 - <<PY
import ssl, socket
ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE
raw = socket.create_connection(("127.0.0.1", $PORT), timeout=5)
s = ctx.wrap_socket(raw, server_hostname="lyn-fleet-tls")
s.sendall(b"Sure, TLS prose.\n")
out = s.recv(8192).decode()
s.close()
assert "E540" in out, out
print("tls_reject_ok")
PY

wait "$PID" 2>/dev/null || true
echo "OK fleet_tls_smoke"
