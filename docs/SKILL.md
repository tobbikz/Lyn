# Skill registry (F-PH-02)

In-process capability registry: register + query “have skill X?”.

| Builtin | Sketch |
|---------|--------|
| `skill_register(name, version, caps)` | caps = comma-separated ids |
| `skill_has(name)` | → `B` |
| `skill_version(name)` | → `Option[Str]` |
| `skill_caps(name)` | → `Str` |
| `skill_len()` | → count |

Corpus: `corpus/skill.lyn`. Gaps: semver compare, pack ABI, hot synthesis (F-PH-01).
