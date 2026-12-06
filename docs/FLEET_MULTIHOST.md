# Multi-host fleet wire (F-PL-14) — H10 scaffold

Beyond same-machine inbox files: **JSONL over TCP** between peer processes; each peer gates with `lyn harness`.

```bash
./scripts/fleet_multihost.sh
```

| AC | Evidence |
|----|----------|
| ≥2 peer processes | ports `17420` / `17421` |
| Transport | TCP JSONL (not only `/tmp/*.jsonl`) |
| Accept wire | `chat.ping` → harness OK |
| Reject prose | markdown → E540 |

```bash
./scripts/fleet_zap_tcp.sh        # F-PL-17 — Zap product peer on TCP
./scripts/fleet_nonlyn_reject.sh  # F-PL-23 — non-Lyn JSON peer → E540; Lyn wire still OK
./scripts/fleet_docker_smoke.sh   # F-PL-25 — two real containers on docker bridge
./scripts/fleet_tls_smoke.sh      # F-PL-31 — TLS (self-signed) JSONL peer + harness gate
./scripts/fleet_tls_mesh_smoke.sh # F-PL-35 — TLS mesh A/B/C (≥3 peers)
./scripts/fleet_http_wire_smoke.sh # F-PL-37 — HTTP POST /wire|/v1/wire → harness
./scripts/fleet_mtls_smoke.sh     # F-PL-38 — mTLS (client cert required)
./scripts/fleet_uds_smoke.sh      # F-PL-40 — Unix domain socket JSONL peer
```

F-PL-25 is **real multi-host** (separate container network namespaces). F-PL-31…40 cover TLS/mesh/HTTP/mTLS/UDS. Org/cloud fleets at scale remain open on [PLANETARY.md](PLANETARY.md).
