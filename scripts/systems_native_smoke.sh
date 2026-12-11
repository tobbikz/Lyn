#!/usr/bin/env bash
# F-PL-10 — Lyn systems path: object + machine asm listing + linked binary (lyn_rt.c).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
if [[ ! -x "$LYN" ]]; then
  LYN="$(command -v lyn || true)"
fi
if [[ -z "${LYN}" || ! -x "$LYN" ]]; then
  echo "E: lyn binary not found" >&2
  exit 1
fi

# F-ASM-23 — --emit-obj/--emit-asm/--build were Rust-AOT (Cranelift) surface,
# removed with crates/lyn in F-ASM-99. Skip honestly until C-native emit lands
# (F-ASM-24). planetary_smoke/planetary_lite_smoke invoke this file.
probe="$("$LYN" --emit-obj 2>&1 || true)"
if printf '%s' "$probe" | grep -q 'lyn_cli_min: C entry'; then
  echo "SKIP systems_native_smoke: --emit-obj/--emit-asm/--build removed with crates/lyn (F-ASM-99); planned return F-ASM-24"
  echo "OK systems_native_smoke (skipped)"
  exit 0
fi

SRC="${1:-examples/hello.lyn}"
OUT="${TMPDIR:-/tmp}/lyn_systems_$$"
mkdir -p "$OUT"
trap 'rm -rf "$OUT"' EXIT

echo "== 1) emit-obj =="
"$LYN" --emit-obj "$OUT/hello.o" "$SRC"
file "$OUT/hello.o" | grep -qiE 'ELF|Mach-O|COFF|relocatable|object'

echo "== 2) emit-asm (machine listing) =="
"$LYN" --emit-asm "$OUT/hello.s" "$SRC"
test -s "$OUT/hello.s"
grep -q 'lyn --emit-asm' "$OUT/hello.s"
# Expect at least one typical x86_64 / aarch64 mnemonic or section header from objdump
grep -qiE 'Disassembly|mov|ret|blr|ldr|add|sub|lyn_main' "$OUT/hello.s"
test -s "$OUT/hello.o"  # sibling object kept for listing

echo "== 3) --build links lyn_rt.c / host =="
"$LYN" --build "$OUT/hello" "$SRC"
file "$OUT/hello" | grep -qiE 'ELF|executable|Mach-O'
nm -g "$OUT/hello" | tee "$OUT/syms.txt" >/dev/null
grep -q ' lyn_main$' "$OUT/syms.txt" || grep -q 'T lyn_main' "$OUT/syms.txt"
grep -q 'lyn_print' "$OUT/syms.txt"
grep -q 'lyn_box_str' "$OUT/syms.txt"
strings "$OUT/hello" | grep -F 'hello from lyn' >/dev/null
# #37: the built binary must print Str literals/vars itself (was silently
# empty before static literals were registered via `lyn_cstr_trust`).
# No flush workaround: output is flushed at process exit (rc=0).
"$OUT/hello" > "$OUT/aot.out"
grep -qF 'hello from lyn' "$OUT/aot.out"
# JIT path cross-checks print semantics
"$LYN" --native "$SRC" | tee "$OUT/native.out" >/dev/null
grep -qi hello "$OUT/native.out"

echo "== 4) disasm is VM (distinct from emit-asm) =="
"$LYN" --disasm "$SRC" | tee "$OUT/vm_disasm.txt" >/dev/null
grep -qE 'Constant|SetLocal|Print|Return' "$OUT/vm_disasm.txt"

echo "OK systems_native_smoke"
