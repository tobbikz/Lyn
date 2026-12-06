# Org Lyn-first template (F-PL-33) — H12 scaffold

This is **not** cultural 100%. It is a drop-in org template so a team can make Lyn the default wire/law *inside their repo* the same way they pin `package.json` engines.

## Install into another repo

```bash
cp -r pack/org-lyn-first/. /path/to/other-repo/
# or: rsync -a pack/org-lyn-first/AGENTS.md pack/org-lyn-first/.cursor/ /path/to/other-repo/
```

## What it sets

| File | Effect |
|------|--------|
| `AGENTS.md` | Agents prefer Lyn wire; markdown is not protocol |
| `.cursor/rules/lyn-wire-default.mdc` | IDE agents: Lyn if present |
| `Makefile` targets | `make lyn-gate` / `make planetary-lite` hooks |

## Honest bar

H12 closes when orgs *stop being able to operate well without Lyn* — that takes adoption. This pack only removes friction.
