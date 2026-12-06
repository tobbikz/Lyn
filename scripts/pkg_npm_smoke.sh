#!/usr/bin/env bash
# End-to-end `lyn pkg add npm:…` + require from vendor (Lyn branded UX).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
PKG="${1:-is-number}"
out="$("$LYN" pkg add "npm:$PKG" 2>&1)"
echo "$out" | tee /tmp/lyn_pkg_npm_out.txt | rg -q "ok.*npm:$PKG|ok.*$PKG" || {
  echo "pkg_npm_brand_fail" >&2
  echo "$out" >&2
  exit 1
}
echo "$out" | rg -q "lyn pkg" || {
  echo "pkg_npm_banner_fail" >&2
  exit 1
}
test -d "$ROOT/.lyn-vendor/npm/node_modules/$PKG" || {
  # scoped / nested layout: check node_modules exists and resolve
  test -d "$ROOT/.lyn-vendor/npm/node_modules" || {
    echo "pkg_npm_vendor_missing" >&2
    exit 1
  }
}
NODE_PATH="$ROOT/.lyn-vendor/npm/node_modules" node -e "require(process.argv[1]); console.log('npm_require_ok', process.argv[1])" "$PKG"
echo "pkg_npm_ok $PKG"
