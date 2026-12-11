#!/usr/bin/env bash
# Resolve asm suffix for this host (F-ASM-100).
case "$(uname -m)" in
  x86_64|amd64) echo x86_64 ;;
  aarch64|arm64) echo aarch64 ;;
  *) echo "E: unsupported arch $(uname -m)" >&2; exit 1 ;;
esac
