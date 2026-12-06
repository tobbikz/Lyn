# Skill manifests (F-TL-10 S5)

Agents query packages by **guarantees** (effects / `@pre` shape), not README prose.

| CLI | Meaning |
|-----|---------|
| `lyn pkg manifest` | JSON catalog (`lyn_skill_manifest: 1`) |
| `lyn pkg query --effect ml` | names with that effect |
| `lyn pkg query --pre tensor_rank` | names whose `@pre` contains needle |
| `lyn pkg query --file corpus/skills_manifest.json --effect fs` | load file then query |

Schema: `SkillManifestFile` in `crates/lyn/src/skill.rs`. Demo seed when no `--file`.

```bash
lyn pkg manifest
lyn pkg query --effect ml
lyn pkg query --pre tensor_rank
```
