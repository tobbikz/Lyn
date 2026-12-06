#!/usr/bin/env python3
"""F-PL-36 — stand-in LLM that emits Lyn compact (or prose if LYN_STUB_PROSE=1)."""
import json
import os
import sys

prompt = sys.stdin.read()
if os.environ.get("LYN_STUB_PROSE") == "1":
    print("Sure, here is a helpful paragraph.")
    sys.exit(0)
# Minimal valid chat.ping — real models use pack/llm-gate SYSTEM + GBNF.
out = {"li": 1, "k": "chat.ping", "c": 1.0, "r": "I", "b": "{}", "f": 8}
print(json.dumps(out, separators=(",", ":")))
