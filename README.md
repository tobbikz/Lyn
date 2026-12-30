# Lyn

![A pond of Lyn turtles](docs/art/banner.svg)

Lyn is a language. You write a program in `.lyn` files: functions, records, enums, lists, maps, and closures. Each function becomes machine code the first time it is called. `lyn file.lyn` runs it. `lyn --check file.lyn` reads the types and the effects. `lyn --fmt file.lyn` puts the spaces in order. `lyn --aot file.lyn -o bin` writes one binary. `std/` holds the kits: files, text, archives, the network, and TLS.

## Glossary

- [Start](docs/start/README.md): Linux, Windows, and macOS, then a first project.
- [Core](docs/core/README.md): the commands, the folders, what `--check` reads, and what is still experimental.
- [Limits](docs/limits/README.md): the machines, a text, the recursion limit, and a value from outside.
- [Marks](docs/MARKS.md): Verified, Inferred, and Tainted.
- [Syntax](docs/SYNTAX.md): every form, with a tested example.
- [Kits](std/README.md): the optional kits in `std/`.
- [Art](docs/art/README.md): the banner, the palette, and the project picture.
- [Roadmap](docs/ROADMAP.md): domains and what is still open.
- [Profiles](docs/PROFILES.md): what `--check`, a run, and `--aot` keep.
- [Errors](docs/ERRORS.md): each `Exxx` that a program can print.
- [Benchmarks](docs/BENCHMARKS.md): Lyn, C, and Rust, with one picture of three bars.

![A terminal demo of real lyn commands](docs/art/check.gif)

---

## Agents

Same language as humans — one `.lyn` surface. Peers speak **wire**, not chat.

| Do | Don’t |
|----|--------|
| Author / edit `.lyn` + `lyn_ir` | Invent a second “agent dialect” or revive verbose/spaced |
| Control peers with `lyn harness` / INTENT / outbox | Treat Markdown or prose as protocol (→ **E540**) |
| Put app logic in `.lyn`; primitives in asm HostCall | Grow Rust (or other) product surfaces under `crates/` |
| Check what comes from outside before it gets to SQL, a command or a path | Trust unsealed foreign power as verified |

### No product shortcuts (harness law)

**Product SSOT is `.lyn`.** HostCall / `.S` are for primitives. Foreign power is **TAINTED** kits only.

| Allowed | Forbidden |
|---------|-----------|
| OS/FFI shim marked TAINTED; `.lyn` remains the API | Shipping Lattice/Zap/**product engines** as Python/Node/Rust *SSOT* “to move faster” |
| Thin native **window shell** (e.g. OS webview) while UI logic is Lyn | Growing Studio/DB logic in that shell as the real codebase |
| Track gaps with issues | “We’ll rewrite to Lyn later” without an issue |

Filed: [#530](https://github.com/tobbikz/Lyn/issues/530). Desktop GUI toolkit (P0): [#531](https://github.com/tobbikz/Lyn/issues/531). Banners in `kits.S`.

**TUI bar:** `std/tui.lyn` is the terminal library. The Lyn check and the Ratatui 0.30 screen comparison are in [`docs/TUI.md`](docs/TUI.md).

**GUI own-UI bar:** products paint every pixel on `gui.canvas` (`std/ui.lyn` kit); the host keeps hover/focus/scroll/edit state. Window, letters and pixels are Lyn too: no GTK, cairo or other library. Linux and Windows; macOS waits for the runtime port. Runnable example: `lyn examples/studio.lyn`. Bar + toolchain findings: [`docs/GUI_BAR.md`](docs/GUI_BAR.md).

---

## Contributions

**There is one way to run.** A function that cannot become machine code is an error with a number, not a slower way. A new piece of the language goes in `jit.S`.

| Do | Don’t |
|----|--------|
| Write it in `.lyn`; what needs a system call or speed, in assembly | Link, load, vendor or download the library of someone else |
| Ship each change with a test under `tests/` and a measure before and after | Bring back an interpreter “to compare” |
| Check what comes from outside before it gets to SQL, a command or a path | Claim support without a test |

---

Copyright © 2026 [Tomy G. Berrios](https://github.com/tobbikz). MIT — see [LICENSE](LICENSE).
