# Ecosystem / frameworks-as-kits (F-PL-02)

Lyn does not vendor every framework. The ecosystem surface is:

1. **Polyglot kits** — `py_call` / `js_eval` / `sh_eval` / `html_write` / `css_write` ([POLYGLOT.md](POLYGLOT.md))
2. **Host kits** — OS/SQL/TUI via ADR 0005 (`process_cli`, Zap)
3. **Pkg / skills** — `lyn pkg` manifests ([PKG_SKILLS.md](PKG_SKILLS.md))
4. **Registry listing** — `lyn kits` → JSON map of polyglot entrypoints

```bash
lyn kits
```

**Done AC (this id):** machine-readable kit map + docs linking frameworks → polyglot call sites. Deep package index remains continuous hygiene.

Evidence: `polyglot::kit_ecosystem_json` · `lync kits` · this doc.
