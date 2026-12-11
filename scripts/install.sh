#!/usr/bin/env bash
# Install Lyn on Linux / macOS → ~/.local/bin/lyn (override with LYN_INSTALL_ROOT / PREFIX).
# F-ASM-13: prefers C+asm CLI (runtime/lyn_cli_min.c); no cargo / no crates/lync.
set -euo pipefail

PREFIX="${LYN_INSTALL_ROOT:-${PREFIX:-$HOME/.local}}"
export LYN_INSTALL_ROOT="$PREFIX"
BIN_DIR="$PREFIX/bin"
mkdir -p "$BIN_DIR"
DEST="$BIN_DIR/lyn"
REPO="${LYN_REPO:-https://github.com/tobbikz/lyn.git}"
REF="${LYN_REF:-main}"

os="$(uname -s)"
arch="$(uname -m)"
case "${os}-${arch}" in
  Linux-x86_64|Linux-amd64) asset="lyn-linux-x86_64" ;;
  Linux-aarch64|Linux-arm64) asset="lyn-linux-aarch64" ;;
  Darwin-x86_64) asset="lyn-darwin-x86_64" ;;
  Darwin-arm64) asset="lyn-darwin-arm64" ;;
  *) asset="" ;;
esac

download_release() {
  [[ -n "$asset" ]] || return 1
  local url="https://github.com/tobbikz/lyn/releases/latest/download/${asset}"
  local tmp
  tmp="$(mktemp)"
  if curl -fsSL --retry 3 -o "$tmp" "$url" 2>/dev/null; then
    if [[ ! -s "$tmp" ]] || file "$tmp" 2>/dev/null | grep -qi 'HTML\|ASCII text'; then
      rm -f "$tmp"
      return 1
    fi
    install -m 755 "$tmp" "$DEST"
    rm -f "$tmp"
    return 0
  fi
  rm -f "$tmp"
  return 1
}

resolve_root() {
  if [[ -n "${LYN_ROOT:-}" && -f "$LYN_ROOT/runtime/lyn_cli_min.c" ]]; then
    echo "$LYN_ROOT"
    return
  fi
  local here
  here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." 2>/dev/null && pwd || true)"
  if [[ -n "$here" && -f "$here/runtime/lyn_cli_min.c" ]]; then
    echo "$here"
    return
  fi
  if [[ -f "$PWD/runtime/lyn_cli_min.c" ]]; then
    echo "$PWD"
    return
  fi
  echo ""
}

build_from_source() {
  local root="$1"
  echo "→ building C+asm CLI from $root …"
  if ! command -v cc >/dev/null 2>&1; then
    echo "E: cc not found (need a C compiler for runtime/lyn_cli_min.c)" >&2
    exit 1
  fi
  export LYN_ROOT="$root"
  bash "$root/scripts/install_lyn_c.sh"
}

if download_release; then
  echo "→ installed: $DEST (GitHub release)"
else
  echo "→ release binary unavailable; using C+asm source build…"
  ROOT="$(resolve_root)"
  CLEANUP=""
  if [[ -z "$ROOT" ]]; then
    TMP="$(mktemp -d)"
    CLEANUP="$TMP"
    echo "→ cloning $REPO ($REF) …"
    git clone --depth 1 --branch "$REF" "$REPO" "$TMP/lyn"
    ROOT="$TMP/lyn"
  fi
  build_from_source "$ROOT"
  echo "→ installed: $DEST"
  [[ -n "$CLEANUP" ]] && rm -rf "$CLEANUP"
fi

if ! command -v lyn >/dev/null 2>&1; then
  case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "tip: export PATH=\"$BIN_DIR:\$PATH\"" ;;
  esac
fi
"$DEST" --version 2>/dev/null || true
echo "OK install"
