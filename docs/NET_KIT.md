# Net kit (F-PL-12)

Lyn-owned HTTP surface — **not** Zap-as-bar.

| Builtin | Effect | Behavior |
|---------|--------|----------|
| `http_get(url)` | `! net` / `/net` | `http(s)://` → **TAINTED** `Str` (F-PL-21); `verify_gate` / `epi_unwrap` to use |

```bash
./scripts/net_kit_smoke.sh          # local python http.server + corpus/net_kit.lyn
```

```lyn
f main()>U/io,net{
  body:=http_get("http://127.0.0.1:18771/probe.txt")
  print(body)
}
```

**Customs:** net bodies are TAINTED like `py_call` (F-PL-21).

Evidence: `crates/lyn/src/host.rs` · `corpus/net_kit.lyn` · [HOST_KITS.md](HOST_KITS.md).
