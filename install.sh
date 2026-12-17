#!/usr/bin/env bash
# One-shot Lyn install (Linux · macOS · Windows Git Bash/WSL).
# Prefers GitHub release asset; else builds from LYN_ROOT via Lyn-vault scripts.
set -euo pipefail

PREFIX="${LYN_INSTALL_ROOT:-${PREFIX:-$HOME/.local}}"
BIN_DIR="$PREFIX/bin"
mkdir -p "$BIN_DIR"
DEST="$BIN_DIR/lyn"
REPO="${LYN_REPO:-https://github.com/tobbikz/Lyn.git}"
REF="${LYN_REF:-main}"

os="$(uname -s 2>/dev/null || echo unknown)"
arch="$(uname -m 2>/dev/null || echo unknown)"
case "$os" in
  MINGW*|MSYS*|CYGWIN*)
    asset="lyn-windows-x86_64.exe"
    DEST="$BIN_DIR/lyn.exe"
    ;;
  *)
    case "${os}-${arch}" in
      Linux-x86_64|Linux-amd64) asset="lyn-linux-x86_64" ;;
      Linux-aarch64|Linux-arm64) asset="lyn-linux-aarch64" ;;
      Darwin-x86_64) asset="lyn-darwin-x86_64" ;;
      Darwin-arm64) asset="lyn-darwin-arm64" ;;
      *) asset="" ;;
    esac
    ;;
esac

download_release() {
  [[ -n "$asset" ]] || return 1
  local url="https://github.com/tobbikz/Lyn/releases/latest/download/${asset}"
  local tmp
  tmp="$(mktemp)"
  if curl -fsSL --retry 3 -o "$tmp" "$url" 2>/dev/null; then
    if [[ ! -s "$tmp" ]] || file "$tmp" 2>/dev/null | grep -qi 'HTML\|ASCII text'; then
      rm -f "$tmp"
      return 1
    fi
    install -m 755 "$tmp" "$DEST" 2>/dev/null || cp -f "$tmp" "$DEST" && chmod 755 "$DEST"
    rm -f "$tmp"
    return 0
  fi
  rm -f "$tmp"
  return 1
}

resolve_root() {
  local c
  for c in "${LYN_ROOT:-}" "$HOME/Projects/lyn" "$HOME/Projects/Lyn" "$PWD"; do
    [[ -n "$c" && -f "$c/src/front/x86_64/fe.S" ]] && { echo "$c"; return; }
  done
  echo ""
}

build_from_source() {
  local root="$1"
  local vault="${LYN_VAULT:-$HOME/Projects/Lyn-vault}"
  echo "→ building from $root …"
  if [[ -f "$vault/scripts/build_lyn_fs.sh" ]]; then
    export LYN_ROOT="$root" LYN_VAULT="$vault"
    bash "$vault/scripts/build_lyn_fs.sh" "$root/target/debug/lyn"
    install -m 755 "$root/target/debug/lyn" "$DEST" 2>/dev/null || cp -f "$root/target/debug/lyn" "$DEST"
  else
    echo "E: set LYN_VAULT to a Lyn-vault checkout (needs scripts/build_lyn_fs.sh)" >&2
    exit 1
  fi
}

if download_release; then
  echo "→ installed: $DEST (GitHub release)"
else
  echo "→ release unavailable; building from source…"
  ROOT="$(resolve_root)"
  CLEANUP=""
  if [[ -z "$ROOT" ]]; then
    TMP="$(mktemp -d)"
    CLEANUP="$TMP"
    git clone --depth 1 --branch "$REF" "$REPO" "$TMP/lyn"
    ROOT="$TMP/lyn"
  fi
  build_from_source "$ROOT"
  [[ -n "$CLEANUP" ]] && rm -rf "$CLEANUP"
  echo "→ installed: $DEST"
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "tip: export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
"$DEST" --version 2>/dev/null || true
echo "OK install"
