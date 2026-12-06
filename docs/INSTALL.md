# Install Lyn (Linux · macOS · Windows)

Installs the `lyn` CLI (language + harness + kits). Zap is a separate product (`~/Projects/zap`).

## One-shot (Unix)

```bash
curl -fsSL https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.sh | bash
```

Puts the binary at `~/.local/bin/lyn` (override with `PREFIX` / `LYN_INSTALL_ROOT`).

```bash
export PATH="$HOME/.local/bin:$PATH"
lyn examples/hello.lyn   # if you cloned; or lyn --help
```

## One-shot (Windows PowerShell)

```powershell
irm https://raw.githubusercontent.com/tobbikz/lyn/main/scripts/install.ps1 -OutFile install-lyn.ps1
.\install-lyn.ps1
```

Installs to `%LOCALAPPDATA%\lyn\lyn.exe` and adds that dir to the user PATH.

## From a clone

```bash
# Linux / macOS
./scripts/install.sh
# or brand toolchain (already in-tree):
cargo build -p lync --bin lyn && ./target/debug/lyn make install
```

```powershell
# Windows
.\scripts\install.ps1
```

## What the installer does

1. **Try GitHub release asset** matching OS/arch (`lyn-linux-x86_64`, `lyn-linux-aarch64`, `lyn-darwin-arm64`, `lyn-darwin-x86_64`, `lyn-windows-x86_64.exe`).
2. If missing (no release yet): **`cargo build -p lync --bin lyn --release`** and copy into the install prefix.
3. Remote Unix pipe without a checkout: shallow-clone `main`, build, install, delete temp tree.

| Env | Effect |
|-----|--------|
| `PREFIX` / `LYN_INSTALL_ROOT` | Install root (default `~/.local` on Unix) |
| `LYN_ROOT` | Existing checkout to build from |
| `LYN_REPO` / `LYN_REF` | Clone URL / branch when no checkout |

## Requirements (source build)

- [Rust](https://rustup.rs/) (stable) + `cargo`
- Unix: `curl`, `git` (only for remote one-shot), `install`
- Windows: PowerShell 5+ / 7+

## Verify

```bash
lyn --help
lyn llm-gate smoke
./scripts/prefer_lyn_selfcheck.sh   # from a checkout
```

## Uninstall

```bash
rm -f ~/.local/bin/lyn
# Windows: remove %LOCALAPPDATA%\lyn and that PATH entry
```
