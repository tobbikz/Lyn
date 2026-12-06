# ADR 0008 — Build our own `browser_eval` (F-PL-05)

## Status

**Accepted — P0 live (2026-12-05).** `browser_eval(html, js)` via Firefox headless + geckodriver + selenium (`lyn pkg add pip:selenium`). Lyn owns the kit API; engine is Firefox under HostCall.

## Context

`html_eval` / `css_eval` parse documents. They are **not** a browser (no layout, paint, page JS, navigation). Agents need a Lyn-native call: `browser_eval(html_or_url, actions_json) → TAINTED JSON`.

## Decision

1. **Authoring surface:** Lyn only — `browser_eval` HostCall kit (ADR 0005), TAINTED → `verify_gate`.
2. **Engine under the kit (phased):**
   - **P0:** Firefox headless via our default browser (`~/.local/bin/firefox`) + CDP/Marionette driver in Rust (thin).
   - **P1:** Optional Chromium if present.
   - **P2:** If drivers are too heavy, a **Lyn-owned minimal browser subset** (DOM + layout lite + JS via existing `js_eval`/`deno_eval`) — still behind the same `browser_eval` API.
3. **Non-goal:** rewriting Firefox/Chromium inside Lyn source.

## Consequences

- F-PL-05 stays `planned` until P0 AC green: open page/string → run JS snippet → return JSON.
- Gaps doc points here; no fake `live` for parser-as-browser.

## AC (P0 closed)

- `browser_eval("<html>…<p id=a>hi</p>…", "document.getElementById('a').textContent")` → `"hi"`.
- Caps: `run_capped` 60s.
- Evidence: `polyglot` smoke + `scripts/polyglot_real_smoke.sh` · FEATURES `live`.

P1+: Chromium optional; P2 minimal Lyn DOM still open.
