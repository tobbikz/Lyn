# Lyn Calc

## Interactive (you type)

1. Open **Windows Terminal** (real TTY — not the Cursor output panel alone).  
2. Run:

```powershell
cd $env:USERPROFILE\Documents\lyn
.\target\debug\lyn.exe apps\calc\main.lyn
```

If `cargo build` is currently broken mid-feature, that `target\debug\lyn.exe` is still the last good binary. After a clean build you can also:

```powershell
cargo run -p lync --bin lyn -- apps\calc\main.lyn
```

Keys: `0-9` `+` `-` `*` `/` `=` · `c` clear · `q` quit. You should see `LYN CALC` on an alternate screen.

## Smoke (no keyboard)

```powershell
$env:LYN_TUI="dump"
.\target\debug\lyn.exe apps\calc\smoke.lyn
# expect: calc_result=46
```

## Note

Lyn has **no Win32 HWND / WinUI kit** yet. What you run is a **TUI inside Windows Terminal** (text UI), not a classic `.exe` window with buttons. That is why it does not look like Calculator.exe.

If you previously only saw `Lyn · theme nord` + `q quit`, that was a bug: `tui_theme` hid `tui_put`. Fixed — you should see `LYN CALC`, display, and keypad rows.
