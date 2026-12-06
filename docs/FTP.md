# Foreign Tool Protocol (F-HF-24)

Binary frames — no JSON tax:

`LYNT` + u16 ver + u16 name_len + name + u32 body_len + body

| Fn | Role |
|----|------|
| `ftp_magic()` | `"LYNT"` |
| `ftp_pack(name, body)` | → `List[Int]` bytes |
| `ftp_unpack(bytes)` | → `List[Str]` `[name, body]` |

```bash
cargo test -p lyn --lib ftp::
```

E528 on bad frames. Evidence: `crates/lyn/src/ftp.rs`.
