# Lyn QA campaign — 2026-12 (OpenCode + Cursor closeout)

**Purpose:** historical briefing that drove the README/backend honesty work and inventory push.  
**Status:** Campaign **superseded for tagging** by **`v0.2.0` language era** ([NEXT_LANGUAGE.md](NEXT_LANGUAGE.md) · README matrix). P0 backend issues `#35`/`#37`/`#38`/`#40`/`#47` are **closed**; domain inventory board emptied. Residual AOT recursion honesty → **F-LANG-01**.  
**Sources:** OpenCode session `ses_da7663e6fffeebGFL8hzi3PVb7` (“Lyn QA”) + Cursor follow-on rounds (corpus/backends/capability).

---

## 1. Executive verdict

| Axis | Verdict |
|------|---------|
| **Authoring (eval)** | Strong enough to dogfood real TUI apps (arcade) + full `corpus/` green |
| **VM** | Fast path OK for pure compute; **contracts lie** (`@pre/@post/@fuel` ignored) while **quotas work** |
| **`--native`** | Often **not native** (silent eval bridge); true Cranelift path **breaks recursion** |
| **AOT `--build`** | Narrow surface; honest errors for control flow; Str print/concat broken/missing |
| **Effects / customs** | Net/effects mostly real; **OS file builtins mis-tagged as `/io` only** (capability hole) |
| **Wire / harness** | E540 rejects prose; diagnose **`.code` still E500** |
| **Evidence bar** | `lyn test corpus/` **71/71**; `examples/` **35/37** (structural — `#34`) |
| **Product honesty** | Kits/docs drift (`browser=planned`, QUANTUM.md “VM rejects”) — fix before tag marketing |

**Tag gate recommendation:** do **not** market “native/AOT parity” or “capability OS” until `#35/#37/#38/#39/#40/#45` move. Safe to tag as **AI-first eval + kits + wire** with explicit backend matrix below.

---

## 2. OpenCode session metrics

| Field | Value |
|-------|--------|
| Session | `ses_da7663e6fffeebGFL8hzi3PVb7` |
| Title | Lyn QA |
| Agent / model | `build` / Ollama `qwen4-ablit` |
| Outcome | `succeeded` |
| Messages | 143 (user 5 · assistant 132 · idle 4 · synthetic 1 · compaction 1) |
| Tokens | in 137 986 · out 144 596 · cache read 6 504 634 |
| Cost | 0 (local) |
| Tooling | shell ×114 · write/edit ×63 |
| Scratch | `/tmp/opencode/lynqa/` (~78 artifacts) |
| Dogfood app | `~/Projects/arcade` (not a git repo yet) |

### OpenCode phases

1. **Arcade dogfood** — snake / life / matrix + reel + interactive hub (`play(scripted:I)`).
2. **Syntax/runtime gotchas** → issues `#23`–`#29`.
3. **Round 2** — maps/enums/closures/JSON/stress/tooling → `#30`–`#38`.

### Arcade dogfood results (measured)

| Check | Result |
|-------|--------|
| `lyn --check app/*.lyn` | OK (5 modules) |
| `lyn --run app/main.lyn` | `snake: done score=2` · `life: done gens=26` · `matrix: done` · `reel ok` · rc 0 |
| `lyn --run app/play.lyn` (headless) | attract → reel → `play: bye` · rc 0 |

Pattern: `play(1)` = deterministic (`tui_push_key` + seeded RNG); `play(0)` = interactive.

---

## 3. Cursor follow-on (rounds after OpenCode)

Surfaces OpenCode barely/never hit; re-verified or newly broken:

| Battery | Result |
|---------|--------|
| `lyn test corpus/` | **71 passed, 0 failed** (incl. expect-fail E503) |
| `lyn test examples/` | **35 passed, 2 failed** → `#34` |
| Polyglot / kits / port / pkg / equiv / ml / c-asm / sql | OK |
| Harness intent / markdown | OK reject; **code field E500** → `#43` |
| Contracts / epistemic / mem / fork_world / intent / tensors / autodiff / quantum | eval OK |
| Fleet wire smoke | OK (A→Zap→B + E540 mid-fleet) |
| Wasm sandbox / frontier / frameworks | OK |
| `--web examples/web_ui.lyn` | HTML emit OK |
| IR envelope ↔ `--from-ir` | Round-trip OK |
| `lyn audit` | **10 FAIL** audit-map drift → `#36` |
| `prefer_lyn_selfcheck` | Fails without `target/debug/lyn` → `#42` |

### Backend matrix (repro 2026-12-09)

| Probe | eval | `--vm` | `--native` | `--build` AOT |
|-------|------|--------|------------|---------------|
| `print("hi")` | OK | OK | OK (often eval bridge) | **silent empty stdout** `#37` |
| `print(str_int(42))` | OK | OK | OK | OK |
| `str_concat` | OK | OK | OK | **E400 undefined** `#38` |
| Dense rec `down` with `^` | OK | OK | OK (**eval bridge**) `#40` | **E400 for/return not in AOT** `#47` |
| Verbose `fn fact` recursion | OK | OK | **`unbox_int`** `#35` | N/A / fail |
| `@post` fail / `@fuel{1}` | E503/E504 | **success wrong value** `#39` | E503/E504 if bridged | N/A |
| `quota_set` blow | E505 | **E505** (enforced!) `#46` | E505 if bridged | N/A |
| `http_get` without `/net` | E301 | E301 | E301 | — |
| `read_file_soft` with only `/io` | **reads file** `#45` | same | same | — |
| `corpus/quantum.lyn` | OK | OK | OK | — (docs lied `#44`) |

### Perf / stress numbers (keep for README honesty)

| Measurement | Value | Issue |
|-------------|-------|-------|
| Recursion abort | ~1000 OK / ~2000 crash (raw Rust abort) | `#30` |
| `fact(20)` | `2432902008176640000` | |
| `fact(21)` | `-4249290049419214848` silent wrap | `#31` |
| Persistent `push` rebuild | n=1000 → **13 ms**; 5000 → **488 ms**; 10000 → **1787 ms** (O(n²) smell) | `#28` |
| Unicode | `str_len("hola 🌿 mundo")` = 12; `str_slice` codepoint-aware | OK |
| `lyn bench` trivial | `native_faster_x ≈ 1.00` (bridge≈eval) | `#40` |
| `parallel-compile` 2 units | ~1.03× | OK smoke |
| `ir-cache` | miss then hit | OK |

---

## 4. Hard-won authoring rules (dogfood SSOT)

Steal into README “Authoring for agents” / cheat-sheet:

1. **Compact preferred:** `m/name`, `.f/…`, `?c{}:{}/`, `@(cond){…}` loops (not `w{`).
2. **`:=` binds once; `=` assigns** — rebind → E300 “duplicate binding” (message weak — `#29`).
3. **Empty lists:** `:List[T]` on **every** occurrence, including reassignment (`xs=[]:List[I]`).
4. **No** `%`, `&&`/`||`, unary `-` / negative literals → use `0-N` and nested `?` (`#25`/`#26`).
5. **`^` before dense `#match`** → E200; drop `^` or reshape (`#24`).
6. **`x==Variant{…}`** — `{` eaten as record lit (`#32`).
7. Lists **persistent**; no `list_set`/`pop`/`slice` (`#28`).
8. `str_concat` is **2-arg** (nest for more).
9. TUI: `tui_push_key`/`poll` only after `tui_open`; `tui_close`→`tui_open` OK in-process.
10. `sleep_ms` / `now_ms` need **`async`**; `random_int` needs **`io`**.
11. Foreign kit results are **TAINTED** — `print` won’t take them until `epi_unwrap` / `verify_gate`.
12. Diagnose: E200 has **offset only**; E300/E500 often **no position** (`#23`).

---

## 5. Issue board (campaign `#23`–`#47`)

**25 open** from this campaign · labels ≈ bug 17 · enhancement 5 · documentation 3.

### P0 — trust / backends (block “native/AOT ready” tag claims)

| # | Title |
|---|--------|
| [#35](https://github.com/tobbikz/Lyn/issues/35) | `--native` recursion miscompile + parity never tests native |
| [#40](https://github.com/tobbikz/Lyn/issues/40) | `--native` silent eval fallback |
| [#39](https://github.com/tobbikz/Lyn/issues/39) | `--vm` ignores `@pre/@post/@fuel` |
| [#46](https://github.com/tobbikz/Lyn/issues/46) | VM quotas vs fuel asymmetry |
| [#37](https://github.com/tobbikz/Lyn/issues/37) | AOT Str print silent empty |
| [#38](https://github.com/tobbikz/Lyn/issues/38) | AOT missing `str_concat`/`str_len`/`str_slice` |
| [#45](https://github.com/tobbikz/Lyn/issues/45) | OS kit file ops only `/io` (capability hole) |
| [#30](https://github.com/tobbikz/Lyn/issues/30) | Deep recursion → Rust abort |

### P1 — tooling / honesty

| # | Title |
|---|--------|
| [#34](https://github.com/tobbikz/Lyn/issues/34) | `lyn test examples/` structural fails |
| [#36](https://github.com/tobbikz/Lyn/issues/36) | `lyn audit` map vs FEATURES |
| [#41](https://github.com/tobbikz/Lyn/issues/41) | kits `browser=planned` vs live |
| [#42](https://github.com/tobbikz/Lyn/issues/42) | prefer_lyn_selfcheck PATH |
| [#43](https://github.com/tobbikz/Lyn/issues/43) | E500 wraps E540 |
| [#44](https://github.com/tobbikz/Lyn/issues/44) | QUANTUM.md stale |
| [#47](https://github.com/tobbikz/Lyn/issues/47) | Document AOT surface (`for/return not in AOT yet`) |
| [#23](https://github.com/tobbikz/Lyn/issues/23) | Diagnostics lack line:col |

### P2 — language ergonomics (dogfood tax)

| # | Title |
|---|--------|
| [#24](https://github.com/tobbikz/Lyn/issues/24)–[#29](https://github.com/tobbikz/Lyn/issues/29) | parser/sugar/lists/diagnostics |
| [#31](https://github.com/tobbikz/Lyn/issues/31)–[#33](https://github.com/tobbikz/Lyn/issues/33) | overflow / enum ambiguity / map docs |
| [#32](https://github.com/tobbikz/Lyn/issues/32) | Variant `{` record ambiguity |

---

## 6. What worked (ship in README “live proof”)

Keep these as **positive** tag bullets (with evidence paths):

- Compact + `lyn outline` / `locate` + GBNF (`lyn --grammar`)
- Effects E301 for missing `/net` (http); sandbox corpus green
- Epistemic lattice + `verify_gate`; TAINTED blocks `print` until unwrap
- INTENT harness rejects markdown (message E540); fleet A→Zap→B smoke
- Polyglot: `py_call` / `c_eval` / `asm_eval` / sql / frameworks / browser_eval (ui_planetary)
- `lyn port` Python→IR; `lyn pkg` manifests; `lyn equiv`
- Tensors + autodiff + tool_streams corpus
- Quantum **CPU sim** ≤3 qubits (`corpus/quantum.lyn`) — all backends currently run it
- Eval≡VM parity on successful corpus (`lyn test --parity`); IR round-trip
- Arcade: non-trivial TUI product surface outside Zap

---

## 7. README / tag rewrite checklist (use this doc)

When rearming README + cutting the next tag:

1. **Lead with AI-first eval + wire + kits** — not “native everywhere.”
2. Paste **backend matrix** (§3) — eval / vm / native / AOT honesty.
3. Paste **authoring rules** (§4) — reduces agent thrash.
4. Link **FEATURES.md** + this campaign + open P0 issues — goalpost honesty.
5. Fix doc/kit lies before marketing: `#41`, `#44`, `#36`, `#47`.
6. Dogfood cite: `~/Projects/arcade` + Zap as separate product.
7. Install note: `prefer_lyn_selfcheck` / planetary scripts need PATH/`$LYN` (`#42`).
8. **Do not claim** universal transpile; keep call/port/emit doors.

Suggested tag narrative (until P0 fixed):

> Lyn *vNext* — AI-first language: compact + `lyn_ir`, effects, epistemic customs, polyglot kits, inter-agent harness. Native/AOT are **preview** (see QA campaign matrix).

---

## 8. Next program: Quantum to the max

QA analysis is closed. **Next vertical slice = quantum** (WIP=1).

### Current (evidence)

| Piece | Today |
|-------|--------|
| Effect `quantum` | Live |
| Ops | `qalloc` / `h` / `x` / `measure` |
| Backend | CPU state-vector sim ≤ **3 qubits** |
| Corpus | `corpus/quantum.lyn`, `examples/quantum.lyn` |
| Docs | [QUANTUM.md](QUANTUM.md) — **stale on VM/native** (`#44`) |

### Proposed close-one-by-one (Shape Up appetite)

| Slice | AC (named) | Notes |
|-------|------------|-------|
| **Q0** | Fix `#44` — docs match reality (VM has ops; native may bridge) | Honesty first |
| **Q1** | Expand sim: more gates (`z`,`cnot`, `rz`/phase), qubit cap raise with fuel/`@fuel` guard | Still CPU sim |
| **Q2** | Deterministic + optional stochastic measure modes; corpus golden vectors | Testability |
| **Q3** | `lyn quantum` / diagnose surface (qubit count, amp dump, E### on cap) | Agent loop |
| **Q4** | Epistemic: measurement results enter as **Inferred/Tainted** until gate | Align customs |
| **Q5** | Kit frontier sketch for real QPU/API (TAINTED) — no fake “we have hardware” | Polyglot-shaped |
| **Q6** | Planetary smoke + FEATURES ids flipped `live` with audit rows | Tag-ready |

Non-goals until Q5+: self-modifying “quantum asm”, silent hardware claims, rewriting `lync` off Rust for quantum.

---

## 9. Reproduction commands (quick)

```bash
# green spine
lyn test corpus/
lyn test corpus/spectrum_e2e.lyn --parity
lyn harness corpus/harness/inbox_markdown.txt   # E540 (code field still E500)
lyn --run corpus/quantum.lyn && lyn --vm corpus/quantum.lyn

# known red / honesty
lyn test examples/                              # 2 structural fails
lyn audit                                       # audit map misses
lyn --native /tmp/…/verbose_fact.lyn            # #35 when not bridged
lyn --build /tmp/out /tmp/…/print_str.lyn && /tmp/out   # empty #37

# dogfood
lyn ~/Projects/arcade/app/main.lyn
```

---

## 10. Artifact index

| Path | Role |
|------|------|
| This file | Campaign SSOT for README/tag/quantum next |
| OpenCode session | `ses_da7663e6fffeebGFL8hzi3PVb7` |
| Scratch (ephemeral) | `/tmp/opencode/lynqa/`, `/tmp/lynqa2/`, `/tmp/lynqa3/` |
| Arcade | `~/Projects/arcade/` |
| Issue range | https://github.com/tobbikz/Lyn/issues/23 … /47 |

**Campaign closed for analysis.** Engineering next: pick **Q0** (or a P0 backend fix) as the single WIP=1 slice — default recommendation after this doc: **start Quantum max at Q0→Q1**.

---

## 11. Residual OpenCode QA — round 3 (2026-12-09)

Exhaustive follow-up sweep after the closeout above. Method: WIP=1, bands A–F, one command per band with evidence logged before moving on. HEADs: `2657cb1` → `e93a067` (delta = docs-only merge #461; code identical). Evidence: `/tmp/opencode/lynqa/` (`A_*.log`, `bandaB_full.log`, `xcfuzz_results.txt`, `bandD/`, `bandE/`, `bandF/f.log`, `final_corpus_test.log`).

### 11.1 Band results

| Band | Command | Result | Issues |
|------|---------|--------|--------|
| A | `scripts/*smoke*.sh` (24 scripts) | 20/24 green; llm_gate×4 incl. live ollama daemon; net/polyglot/systems/airflow/planetary green | 4 red → **#462** (quantum_reset E302), **#463** (ANSI when piped) |
| B | `cargo test -p lyn --no-fail-fast` @`2657cb1` | 215 passed / 2 failed | `aot_hot`=#37 (commented); `zap_app::sql_soft_error_no_panic` → **#464**; misleading "undefined name" → **#465** |
| C | 0-arg fuzz of all 76 `batch_xc.rs` builtins + boundary probes | 20 legit getters run, 56 clean E300, **0 panics**; boundary/overwrite probes rc=0 | pure-`>U` mutator bypasses effects → **#466** (enhancement) |
| D | corpus surfaces + real hardware + adversarial probes | device(4)/vulkan(radeon ICD)/ftp(MAGIC=LYNT) all live; `vendor_compute_add([1,2],[3,4])=[4,6]` on real ICD; `lyn port` .rs/.cpp honest stubs; C kernel bench green; wasm_sandbox/frontier/py_lib tests green; `pkg add pip:selenium` ✓; adversarial 0-panic (E527/E511/downgrade-denied correct) | audit log ephemeral → **#467**; **F-PL-05 `browser_eval` verified live on real Firefox** (`dom="hi-lyn"`, `js="2"`) — works, zero CI coverage (noted, not filed); minor: `vendor_compute_add` says "Int elems" when given Floats (requirement, not a diagnostic) |
| E | effect-gate matrix + harness + wire fuzz (12 adversarial cases via `lyn llm-gate check -`) | taint gate correct: `print(js_eval(…))` → E300, `epi_unwrap` path ✓; `cli_run` gated by `io` ✓; fuzz 12/12 clean, 0 panics, 100KB OK; harness re-confirmed: rc=1, `.code` still E500 wrapping E540 | **#43** re-confirmed; **#45** extended+commented (`io` is a grab-bag: fs reads/writes/mkdir + process spawn all gated by `io`; declaring `/fs` alone is not enough) |
| F | backend honesty matrix: 5 programs × `--run/--vm/--native/--build/--emit-asm` + `lyn bench` + `lyn test corpus/` | see 11.2 | **#35/#37/#39/#40/#45/#46/#465** re-confirmed+commented; **#462** scale-up commented |

### 11.2 Band F matrix verdicts

| program | --run | --vm | --native | --build | notes |
|---------|-------|------|----------|---------|-------|
| verbose recursion `fn down` (#35 repro) | ✓ | ✓ | ✗ `str_int: not Int` | binary runs **empty** | #35 + #37 re-confirmed |
| dense `^` recursion `fact` (#40 repro) | ✓ 120 | ✓ 120 | ✓ 120 (eval bridge) | `for/return not in AOT yet` | #40 bridge + #47 family |
| `@pre/@post/@fuel` contract | ✗ E503 (correct) | ✗ **prints 1** | ✗ E503 ✓ | AOT fail | **#39 re-confirmed: VM ignores contracts**; native enforces (improved) |
| `quota_set(2)` blow | E505 | E505 | E505 | `for/return not in AOT yet` (!) | #46 enforced ✓; misleading AOT msg → **#465 2nd instance** |
| plain `print("hello-str")` | ✓ | ✓ | ✓ | rc=0, 234MB binary, **empty output** | #37 re-confirmed |

`lyn bench`: **`native_faster_x = 0.19`** (native ~5× slower than eval; doc §matrix previously recorded ≈1.00) → commented on #40.

### 11.3 New issues filed (round 3)

| # | One-liner |
|---|-----------|
| [#462](https://github.com/tobbikz/Lyn/issues/462) | Quantum family missing from checker — `lyn test corpus/` = 71 pass / **24 fail, all quantum** (`quantum_reset`×21, `ibm_quantum`, `qpu_submit`, `shor9_stub`); 5 expect-fail tests fail for the wrong reason |
| [#463](https://github.com/tobbikz/Lyn/issues/463) | ANSI emitted when piped (`lyn pkg add`) breaks repo's own `pkg_npm_smoke`; TTY gate + `NO_COLOR` proposed |
| [#464](https://github.com/tobbikz/Lyn/issues/464) | `zap_app::sql_soft_error_no_panic` red: Zap kit API drift (`result.query_error()` gone) |
| [#465](https://github.com/tobbikz/Lyn/issues/465) | Misleading diagnostics: "undefined name `<module>`" for missing member; AOT blames `for/return` on quota-only programs |
| [#466](https://github.com/tobbikz/Lyn/issues/466) | Enhancement: pure-`>U` XC mutators bypass the effect system (`batch::check_ty` registers types only; docs silent) |
| [#467](https://github.com/tobbikz/Lyn/issues/467) | Audit log (F-TR-04) is `thread_local!` in-memory: hash chain vanishes across processes, invisible to spawned tasks (same pattern as #445) |

### 11.4 FEATURES live-smoke verdicts (honest)

- **F-PL-05 `browser_eval`: live ✓** — real Firefox E2E (DOM read + JS eval), but **zero CI coverage**; add a smoke or mark as manual.
- **F-ML-24 vendor compute: live ✓** — real Vulkan ICD arithmetic; only wart = the "Int elems" message.
- Kernel C bench, device/ftp/vendor hardware paths, wire fuzz (F-PL-34), taint gates: **green**.
- **F-TR-04 audit: works in-process only** → #467; do not market as durable.
- **Not green (do not tag as parity):** native recursion #35, VM contracts #39, AOT #37/#47, corpus quantum #462, `cargo test` red ×2 (#37, #464).

### 11.5 Residual verdict (2026-12-09)

Nothing is at "100%": `cargo test -p lyn` is red (2 fails: #37, #464); `lyn test corpus/` is red (24 fails: all #462); `--native` miscompiles recursion (#35) and runs 0.19× eval on the built-in bench (#40); `--vm` ignores `@pre/@post` (#39); AOT emits empty-output binaries (#37) and lacks for/return (#47) with misleading errors (#465); `io` capability over-grants fs/process (#45); audit is ephemeral (#467). Safe claims today: AI-first eval, kits, wire/harness (with #43 caveat), polyglot incl. live browser_eval, real-hardware vendor/device/ftp paths.
