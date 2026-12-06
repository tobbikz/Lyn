# Lyn `apps/`

First-party Lyn applications that ship beside the language runtime.

| App | Role | Entry |
|-----|------|-------|
| **[zap/](zap/)** | Database Studio (Explorer · Structure · Console · Results) | `lyn apps/zap/main.lyn` |
| **[calc/](calc/)** | Small sample app | `lyn apps/calc/main.lyn` |

## Conventions

```text
apps/<name>/
├── lyn.toml          # name + version
├── main.lyn          # entry
├── README.md         # how to run · ownership (mirrors only; Zap SSOT has none)
├── *.lyn             # product modules (flat import graph)
├── <domain>/         # optional packs (e.g. ide_db/**/*.sql)
└── qa/               # local probes (_*.lyn · qa_*.lyn) — not the product surface
```

| Rule | Why |
|------|-----|
| One app = one folder under `apps/` | Discoverable for `lyn run <app>` later |
| `lyn.toml` pins name/version | Tooling + releases |
| Flat `.lyn` modules next to `main.lyn` | Lyn `i module` imports stay simple |
| SQL / assets under a domain subfolder | Keep packs out of the import root |
| `qa_*.lyn` / `_*.lyn` stay in the **product SSOT** when heavy | Mirror stays lean |

```mermaid
flowchart LR
  subgraph lyn_repo [github.com/tobbikz/lyn]
    RT[crates/lyn · lync · lyn-tui]
    APPS[apps/*]
  end
  subgraph zap_repo [github.com/tobbikz/zap]
    SSOT["app/**/*.lyn product SSOT"]
  end
  RT --> APPS
  SSOT -.->|sync mirror| APPS
  APPS -->|lyn apps/zap/main.lyn| RT
  SSOT -->|lyn …/zap/app/main.lyn| RT
```

**Zap ownership:** product SSOT is always [`tobbikz/zap`](https://github.com/tobbikz/zap) → `app/`.  
`apps/zap/` here is an optional mirror for `lyn apps/zap/…` and releases — update it from the Zap repo; do not invent product behavior only in the mirror.
