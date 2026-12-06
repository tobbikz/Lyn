# Zap (Lyn mirror)

Keyboard-first Database Studio. **Language: [Lyn](https://github.com/tobbikz/lyn).**

| | |
|--|--|
| **Product SSOT** | [`github.com/tobbikz/zap`](https://github.com/tobbikz/zap) → `app/` |
| **This folder** | Optional mirror under Lyn `apps/zap/` — keep in sync with SSOT |
| **Runtime** | `lyn` / `lync` + `lyn-tui` (this repo) |

```bash
# preferred — product SSOT
lyn ~/Projects/zap/app/main.lyn

# mirror (this tree)
lyn apps/zap/main.lyn
lyn --check apps/zap/main.lyn
LYN_TUI=dump lyn apps/zap/main.lyn
```

`lyn.toml` → name `zap` / **2.0.0**. Config: `~/.config/zap/datasources.toml`.

```mermaid
flowchart TB
  SSOT["zap repo · app/ SSOT"] -->|sync| MIRROR["lyn repo · apps/zap"]
  SSOT --> RUN[lyn binary]
  MIRROR --> RUN
  RUN --> TUI[lyn-tui]
  RUN --> OS[process_cli → psql/mysql/…]
```

Surfaces: Home → Studio (`1` Explorer · `2` Structure · `3` Console · `4` Results).  
Full docs: [Zap README](https://github.com/tobbikz/zap#readme). Apps conventions: [`../README.md`](../README.md).

Do not treat this mirror as the place to invent product behavior. Change SSOT first, then sync.
