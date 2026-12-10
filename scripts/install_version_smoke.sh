#!/usr/bin/env bash
# F-PUB-01 — binary --version matches workspace Cargo.toml (anti-stale PATH).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -z "${LYN:-}" ]]; then
  if [[ -x "$ROOT/target/debug/lyn" ]]; then
    LYN="$ROOT/target/debug/lyn"
  elif [[ -x "$ROOT/target/release/lyn" ]]; then
    LYN="$ROOT/target/release/lyn"
  else
    LYN="$(command -v lyn 2>/dev/null || true)"
  fi
fi
[[ -x "${LYN:-}" ]] || { echo "E: lyn missing" >&2; exit 1; }

want=$(awk '
  $0 == "[workspace.package]" { inpkg=1; next }
  inpkg && /^\[/ { exit }
  inpkg && $1 == "version" {
    gsub(/"/, "", $3); print $3; exit
  }
' Cargo.toml)
got=$("$LYN" --version | awk '{print $2}')
test -n "$want"
test "$got" = "$want"
echo "install_version_smoke_ok want=$want got=$got"
echo "OK install_version_smoke"
