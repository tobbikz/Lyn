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
```

F-PL-25 is **real multi-host** (separate container network namespaces). F-PL-31 adds TLS transport (self-signed smoke). Org/cloud fleets at scale remain open on [PLANETARY.md](PLANETARY.md).
