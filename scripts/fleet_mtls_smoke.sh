#!/usr/bin/env bash
# F-PL-38 — H10 mTLS: server requires client cert; Lyn harness behind TLS.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
PORT="${LYN_MTLS_PORT:-17444}"
DIR=$(mktemp -d)
trap 'kill ${PID:-} 2>/dev/null || true; rm -rf "$DIR"' EXIT

cat >"$DIR/ca.ext" <<'EOF'
basicConstraints=critical,CA:TRUE
keyUsage=critical,keyCertSign,cRLSign
subjectKeyIdentifier=hash
EOF
cat >"$DIR/leaf.ext" <<'EOF'
basicConstraints=CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth,clientAuth
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid,issuer
EOF

openssl req -newkey rsa:2048 -nodes -keyout "$DIR/ca.key" -out "$DIR/ca.csr" \
  -subj "/CN=lyn-mtls-ca" >/dev/null 2>&1
openssl x509 -req -in "$DIR/ca.csr" -signkey "$DIR/ca.key" -out "$DIR/ca.pem" \
  -days 1 -extfile "$DIR/ca.ext" >/dev/null 2>&1

openssl req -newkey rsa:2048 -nodes -keyout "$DIR/server.key" -out "$DIR/server.csr" \
  -subj "/CN=lyn-mtls-server" >/dev/null 2>&1
openssl x509 -req -in "$DIR/server.csr" -CA "$DIR/ca.pem" -CAkey "$DIR/ca.key" \
  -CAcreateserial -out "$DIR/server.pem" -days 1 -extfile "$DIR/leaf.ext" >/dev/null 2>&1

openssl req -newkey rsa:2048 -nodes -keyout "$DIR/client.key" -out "$DIR/client.csr" \
  -subj "/CN=lyn-mtls-client" >/dev/null 2>&1
openssl x509 -req -in "$DIR/client.csr" -CA "$DIR/ca.pem" -CAkey "$DIR/ca.key" \
  -CAcreateserial -out "$DIR/client.pem" -days 1 -extfile "$DIR/leaf.ext" >/dev/null 2>&1

LYN_BIN="$LYN" PORT="$PORT" CA="$DIR/ca.pem" CERT="$DIR/server.pem" KEY="$DIR/server.key" \
python3 - <<'PY' >/dev/null &
import os, ssl, socket, subprocess, tempfile
port = int(os.environ["PORT"])
lyn = os.environ["LYN_BIN"]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.verify_mode = ssl.CERT_REQUIRED
ctx.load_cert_chain(os.environ["CERT"], os.environ["KEY"])
ctx.load_verify_locations(os.environ["CA"])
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
sleep 0.4

echo "== mtls 1) client cert + chat.ping =="
CA="$DIR/ca.pem" CERT="$DIR/client.pem" KEY="$DIR/client.key" PORT="$PORT" python3 - <<'PY'
import os, ssl, socket
ctx = ssl.create_default_context(cafile=os.environ["CA"])
ctx.check_hostname = False
ctx.load_cert_chain(os.environ["CERT"], os.environ["KEY"])
raw = socket.create_connection(("127.0.0.1", int(os.environ["PORT"])), timeout=5)
s = ctx.wrap_socket(raw, server_hostname="lyn-mtls-server")
s.sendall(b'{"li":1,"k":"chat.ping","c":1,"r":"I","b":"{}","f":8}\n')
out = s.recv(8192).decode().strip()
s.close()
assert "chat.ping" in out, out
print("mtls_ping_ok")
PY

echo "== mtls 2) prose E540 =="
CA="$DIR/ca.pem" CERT="$DIR/client.pem" KEY="$DIR/client.key" PORT="$PORT" python3 - <<'PY'
import os, ssl, socket
ctx = ssl.create_default_context(cafile=os.environ["CA"])
ctx.check_hostname = False
ctx.load_cert_chain(os.environ["CERT"], os.environ["KEY"])
raw = socket.create_connection(("127.0.0.1", int(os.environ["PORT"])), timeout=5)
s = ctx.wrap_socket(raw, server_hostname="lyn-mtls-server")
s.sendall(b"Sure, mTLS prose.\n")
out = s.recv(8192).decode()
s.close()
assert "E540" in out, out
print("mtls_reject_ok")
PY

wait "$PID" 2>/dev/null || true
echo "OK fleet_mtls_smoke"
