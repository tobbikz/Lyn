#!/usr/bin/env bash
# Kept for old callers: the test runner is `lyn qa` (src/host/x86_64/qa.S).
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export LYN_ROOT="${LYN_ROOT:-$ROOT}"
exec "${LYN:-$ROOT/target/debug/lyn}" qa ${1:+-k "$1"} "$ROOT/tests"
