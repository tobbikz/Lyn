# Lang

Modules in `.lyn` that sit on the host calls. A program imports one with `i/name`.

| Area | Modules |
|---|---|
| Wire | `speak` `wire` `wirecat` `intent` `llm_gate` `fuse` `tl` `wr` `pl` `ag` `tr` |
| Core | `math` `str` `list` `rand` `clock` |
| Data | `sql` `xc` `stats` `ml` `tensor` `hf` |
| State | `mem` `worlds` `state` `prov` `quota` `lod` `scar` `degrade` `resource` `ns` `ph` `spine` `grow` `skill` `langslot` |
| Reserved | `bio` `med` `domains` `doors` `quantum` `speed` |

A call of a reserved name ends with `E330`. `bio.x` ended with `E330` and the words `does not exist yet: the name is reserved`.

The window and the terminal kits are in `std/`, not here.

**Lyn first.** What these modules need is written in `.lyn`. A new host call in assembly is made only for what `.lyn` cannot do, as small as it can be. See rule 2 of [CONTRIBUTING.md](../../CONTRIBUTING.md).
