# std — optional kits

| Module | Role |
|--------|------|
| `tui` | Terminal UI (`! tui`) |
| `str` | `letter(s,i)` — the number of the letter at byte i; `i_str` / `print_i` — safe int printing (#524) |
| `fs` | `ensure_dir` and path helpers (#526) |
| `gui` | **Desktop GUI** own-drawn canvas primitives — [#531](https://github.com/tobbikz/Lyn/issues/531) · [GUI_BAR.md](../docs/GUI_BAR.md) |
| `ui` | Own-drawn kit: title bar, buttons, field, tabs, rows, popup, status (eval only; see GUI_BAR toolchain notes) |
| `verify` | Verifiers that are ready, for what comes from outside — [VERIFY.md](../docs/VERIFY.md) |
| `ai` | A question to a model of language; its answer is `Inf` |
| `cli` | Typed `print_result` JSONL (#529) |

Language core → [`../src/lang/`](../src/lang/).  
Product law: [#530](https://github.com/tobbikz/Lyn/issues/530) — no Python/Rust product SSOT.
