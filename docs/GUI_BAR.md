# lyn-gui — bars

**Issue:** [#531](https://github.com/tobbikz/Lyn/issues/531) (P0)  
**Law:** [#530](https://github.com/tobbikz/Lyn/issues/530) — product authoring = `.lyn`; host = C/GTK primitives.

## v1 bar (DONE)

Zap-class **minimum**: desktop window on Linux, GTK CSS styles/animations, headless smoke.

| ID | Item | Status |
|----|------|--------|
| G1–G10 | window · events · widgets · layout · style · animate · dump · std · smoke · stubs | **DONE** |

## Studio bar (v2) — real IDE shell

**Studio complete** = can compose a DataGrip/DBeaver-class **chrome** on Linux: menubar, toolbar, tabs, split panes, object tree, grid, status/progress, dialogs, and a **drained event queue** from a **persistent session** (stdin or UNIX socket).

Not claimed: shipping Zap Studio app itself, or production macOS/Windows pixels (stubs remain).

| ID | Item | Status |
|----|------|--------|
| S1 | Menubar · menu · menu_item | **DONE** |
| S2 | Toolbar · tool_button | **DONE** |
| S3 | Notebook · tab (page box) | **DONE** |
| S4 | Paned split · paned_box start/end | **DONE** |
| S5 | Tree (hierarchical) · tree_add | **DONE** |
| S6 | Check · combo · progress · status | **DONE** |
| S7 | Alert · file_open · file_save (dump-safe) | **DONE** |
| S8 | Event queue (`clicked`/`changed`/`selected`/`activated`) via `poll` | **DONE** |
| S9 | Persistent session: stdin JSONL **or** `--serve SOCK` | **DONE** |
| S10 | `std/gui.lyn` Studio API + `LYN_GUI_SOCK` | **DONE** |
| S11 | `scripts/gui_studio_smoke.sh` | **DONE** |
| S12 | Direct HostCalls in `gui.S` (symbols reserved; CLI/socket is Studio door) | **PARTIAL** |

## Style / animation

GTK CSS: `gui.style` · `gui.animate` / `add_class` (unchanged from v1).

## Build / smoke

```bash
./scripts/build_gui.sh
./scripts/gui_smoke.sh         # v1
./scripts/gui_studio_smoke.sh  # Studio chrome
```

Session:

```bash
# one process, many ops
LYN_GUI=dump target/lyn_gui_cli < ops.jsonl

# socket (product path for .lyn)
LYN_GUI=dump target/lyn_gui_cli --serve /tmp/lyn_gui.sock &
printf '%s\n' '{"op":"version"}' | target/lyn_gui_cli --send /tmp/lyn_gui.sock
```
