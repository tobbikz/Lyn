# Agents

Same language as humans: one `.lyn` surface. Peers speak wire, not chat. `E540` below is the error for prose or Markdown sent as wire, or for a line that is not a `lyn_intent` envelope ([Errors](../ERRORS.md)).

```mermaid
flowchart LR
  Human[a person] --> Lyn[".lyn"]
  Peer[a peer] --> Wire["lyn harness"]
  Wire --> Intent[one lyn_intent line]
  Prose[Markdown or prose] --> Err[E540]
```

| Do | Do not |
|---|---|
| Author and edit `.lyn` and `lyn_ir` | Invent a second agent dialect, or revive verbose spaced text |
| Control peers with `lyn harness`, INTENT, and the outbox | Treat Markdown or prose as protocol. That ends with `E540` |
| Put app logic, fixes and new pieces in `.lyn`. Assembly only when rule 2 of CONTRIBUTING.md says it is necessary | Grow Rust, or another product surface, under `crates/` |
| Write probes, generators and temporary scripts in `.lyn`, also outside the repo | Write a `.py` file or run `python3 -c` to work on Lyn |
| Check what comes from outside before it gets to SQL, a command, or a path | Trust unsealed foreign power as verified |

**Writing Lyn.** `lyn try` gives the card of the language, runs many pieces in one call, finds functions and explains errors. See [TRY.md](../TRY.md).

## No product shortcuts

Product SSOT is `.lyn`. Lyn first: `.S` and HostCall only for what cannot be done in `.lyn`, and what can move from assembly to Lyn moves ([CONTRIBUTING.md](../../CONTRIBUTING.md), rule 2). Foreign power is a `TAINTED` kit only.

| Allowed | Forbidden |
|---|---|
| An OS or FFI shim marked `TAINTED`, with `.lyn` as the API | Shipping Lattice, Zap, or a product engine as Python, Node, or Rust SSOT to move faster |
| A thin native window shell, while the UI logic is Lyn | Growing Studio or DB logic in that shell as the real codebase |
| Track a gap with an issue | “We’ll rewrite to Lyn later” without an issue |

Filed: [#530](https://github.com/tobbikz/Lyn/issues/530). Desktop GUI toolkit: [#531](https://github.com/tobbikz/Lyn/issues/531). Banners in `kits.S`.

**TUI bar.** `std/tui.lyn` is the terminal library. The Lyn check and the Ratatui 0.30 screen comparison are in [TUI.md](../TUI.md).

**GUI own-UI bar.** Products paint every pixel on `gui.canvas` (`std/ui.lyn`). The host keeps hover, focus, scroll, and edit state. Window, letters, and pixels are Lyn too: no GTK, cairo, or other library. Linux and Windows; macOS waits for the runtime port. Runnable example: `lyn tests/gui/studio_app.lyn`. Bar and toolchain findings: [GUI_BAR.md](../GUI_BAR.md).
