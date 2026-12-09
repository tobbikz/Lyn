# Lyn domain portfolio

# Lyn domain portfolio

Inventories are **issue-tracked**. `live` needs corpus/smoke (WIP=1). Kits **TAINTED** until `verify_gate`.

**Harness:** AGENTS thin → always **Brain first**. Dogfood QA loop SSOT = Brain `harness.opencode-dogfood-qa-fix` (+ on-demand playbook). Not duplicated in OpenCode AGENTS.

## WIP order (engineering)

1. **Quantum** — execute Q0→Q6 + PQC kits against batches 1–4 (**inventory frozen** after batch 4)
2. **Biotech** — epic [#171](https://github.com/tobbikz/Lyn/issues/171)
3. **Medicine** — epic [#172](https://github.com/tobbikz/Lyn/issues/172)
4. **Full QA** — residual smokes + QA campaign gaps ([QA_CAMPAIGN_2026-12.md](QA_CAMPAIGN_2026-12.md))
5. Then deepen **climate / robotics / finance / law**

**Law / regtech (leyes):** epic [#386](https://github.com/tobbikz/Lyn/issues/386) — queued after finance (or when prioritized).

## Epics

| Domain | Epic | Inventory |
|--------|------|-----------|
| AI↔AI wire | [#169](https://github.com/tobbikz/Lyn/issues/169) | #173–#182 |
| Portfolio | [#170](https://github.com/tobbikz/Lyn/issues/170) | this doc |
| Quantum A/B | [#51](https://github.com/tobbikz/Lyn/issues/51)/[#52](https://github.com/tobbikz/Lyn/issues/52) | batches 1–4 |
| Quantum tracker | [#53](https://github.com/tobbikz/Lyn/issues/53) · escape [#283](https://github.com/tobbikz/Lyn/issues/283) | freeze |
| Biotech | [#171](https://github.com/tobbikz/Lyn/issues/171) | #183–#207 |
| Medicine | [#172](https://github.com/tobbikz/Lyn/issues/172) | #208–#232 |
| Climate / energy | [#285](https://github.com/tobbikz/Lyn/issues/285) | #288–#302 |
| Robotics / control | [#286](https://github.com/tobbikz/Lyn/issues/286) | #303–#318 |
| Finance | [#287](https://github.com/tobbikz/Lyn/issues/287) | #319–#334 |
| Law / legal-regtech | [#386](https://github.com/tobbikz/Lyn/issues/386) | #388–#404 |
| Future domains | [#408](https://github.com/tobbikz/Lyn/issues/408) | #425–#439 stubs |

Wire stimulus: [Disclose.tv framing](https://x.com/disclosetv/status/2130327331847966955).

## Quantum batches

| Batch | Inventory | Issues |
|-------|-----------|--------|
| 1 | #1–62 | #54–#115 |
| 2 | #63–112 | #117–#167 |
| 3 | #113–162 | #233–#282 |
| 4 (freeze) | #163–212 | #335–#384 |

## Climate batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for climate pipelines | [#288](https://github.com/tobbikz/Lyn/issues/288) |
| 2 | Weather API kit (Open-Meteo/etc) TAINTED | [#289](https://github.com/tobbikz/Lyn/issues/289) |
| 3 | NetCDF / GRIB ingest kit | [#290](https://github.com/tobbikz/Lyn/issues/290) |
| 4 | Time-series carbon intensity ingest | [#291](https://github.com/tobbikz/Lyn/issues/291) |
| 5 | Grid load / demand forecast tabular kit | [#292](https://github.com/tobbikz/Lyn/issues/292) |
| 6 | Renewables plant telemetry schema INTENT | [#293](https://github.com/tobbikz/Lyn/issues/293) |
| 7 | Carbon accounting ledger mem + audit | [#294](https://github.com/tobbikz/Lyn/issues/294) |
| 8 | Satellite/raster metadata kit (no full GIS in-kernel) | [#295](https://github.com/tobbikz/Lyn/issues/295) |
| 9 | Climate scenario YAML→Lyn contracts | [#296](https://github.com/tobbikz/Lyn/issues/296) |
| 10 | Energy market price feed kit | [#297](https://github.com/tobbikz/Lyn/issues/297) |
| 11 | Air quality / emissions sensor stream | [#298](https://github.com/tobbikz/Lyn/issues/298) |
| 12 | Corpus: weather fetch smoke (synthetic) | [#299](https://github.com/tobbikz/Lyn/issues/299) |
| 13 | lyn kits lists climate | [#300](https://github.com/tobbikz/Lyn/issues/300) |
| 14 | FEATURES F-CL-* planned rows | [#301](https://github.com/tobbikz/Lyn/issues/301) |
| 15 | SECURITY_CLIMATE.md non-goals | [#302](https://github.com/tobbikz/Lyn/issues/302) |

## Robotics batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for robots (motion gated) | [#303](https://github.com/tobbikz/Lyn/issues/303) |
| 2 | ROS2 bridge kit (TAINTED) | [#304](https://github.com/tobbikz/Lyn/issues/304) |
| 3 | Joint state / twist message types | [#305](https://github.com/tobbikz/Lyn/issues/305) |
| 4 | URDF/Xacro metadata ingest | [#306](https://github.com/tobbikz/Lyn/issues/306) |
| 5 | Sim (Gazebo/Isaac) kit door | [#307](https://github.com/tobbikz/Lyn/issues/307) |
| 6 | Serial/USB actuator kit (sandbox) | [#308](https://github.com/tobbikz/Lyn/issues/308) |
| 7 | Camera/depth frame stub (TAINTED) | [#309](https://github.com/tobbikz/Lyn/issues/309) |
| 8 | PID / simple controller in .lyn dogfood | [#310](https://github.com/tobbikz/Lyn/issues/310) |
| 9 | Trajectory INTENT kind + fuel budget | [#311](https://github.com/tobbikz/Lyn/issues/311) |
| 10 | E-stop / constitution hard interrupt | [#312](https://github.com/tobbikz/Lyn/issues/312) |
| 11 | SLAM result ingest (map JSON) | [#313](https://github.com/tobbikz/Lyn/issues/313) |
| 12 | Multi-robot fleet UDS/TCP peers | [#314](https://github.com/tobbikz/Lyn/issues/314) |
| 13 | Corpus: dry-run motion plan smoke | [#315](https://github.com/tobbikz/Lyn/issues/315) |
| 14 | lyn kits lists robotics | [#316](https://github.com/tobbikz/Lyn/issues/316) |
| 15 | FEATURES F-ROB-* planned rows | [#317](https://github.com/tobbikz/Lyn/issues/317) |
| 16 | SECURITY_ROBOTICS.md — no unsupervised weapons | [#318](https://github.com/tobbikz/Lyn/issues/318) |

## Finance batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for money-touching calls | [#319](https://github.com/tobbikz/Lyn/issues/319) |
| 2 | Market data OHLC kit (TAINTED) | [#320](https://github.com/tobbikz/Lyn/issues/320) |
| 3 | Order ticket schema INTENT (paper first) | [#321](https://github.com/tobbikz/Lyn/issues/321) |
| 4 | Paper trading ledger mem + audit | [#322](https://github.com/tobbikz/Lyn/issues/322) |
| 5 | Risk limits as @pre/@post contracts | [#323](https://github.com/tobbikz/Lyn/issues/323) |
| 6 | PnL / NAV report emit | [#324](https://github.com/tobbikz/Lyn/issues/324) |
| 7 | FX rate feed kit | [#325](https://github.com/tobbikz/Lyn/issues/325) |
| 8 | Portfolio positions JSON schema | [#326](https://github.com/tobbikz/Lyn/issues/326) |
| 9 | Broker REST kit stub (read-only default) | [#327](https://github.com/tobbikz/Lyn/issues/327) |
| 10 | Settlement / confirmations audit chain | [#328](https://github.com/tobbikz/Lyn/issues/328) |
| 11 | SECRET labels on account ids | [#329](https://github.com/tobbikz/Lyn/issues/329) |
| 12 | Kill-switch degrade_route on risk breach | [#330](https://github.com/tobbikz/Lyn/issues/330) |
| 13 | Corpus: paper order smoke | [#331](https://github.com/tobbikz/Lyn/issues/331) |
| 14 | lyn kits lists finance | [#332](https://github.com/tobbikz/Lyn/issues/332) |
| 15 | FEATURES F-FIN-* planned rows | [#333](https://github.com/tobbikz/Lyn/issues/333) |
| 16 | SECURITY_FINANCE.md — no unlicensed brokerage claim | [#334](https://github.com/tobbikz/Lyn/issues/334) |



## Future domains (stubs)

Epic [#408](https://github.com/tobbikz/Lyn/issues/408) — expand inventories later.

| Slug | Issue | Sketch |
|------|-------|--------|
| `space` | [#425](https://github.com/tobbikz/Lyn/issues/425) | Space / orbital — TT&C, satops, mission planning kits |
| `education` | [#426](https://github.com/tobbikz/Lyn/issues/426) | Education — tutor agents, curriculum contracts, assessment wire |
| `manufacturing` | [#427](https://github.com/tobbikz/Lyn/issues/427) | Manufacturing / IIoT — MES, digital twin, PLC bridges |
| `logistics` | [#428](https://github.com/tobbikz/Lyn/issues/428) | Logistics / supply chain — track-trace, routing, ETA agents |
| `materials` | [#429](https://github.com/tobbikz/Lyn/issues/429) | Materials / chemistry — DFT/MD kits, lab ELN beyond bio |
| `agriculture` | [#430](https://github.com/tobbikz/Lyn/issues/430) | Agriculture / food — ag-sensors, yield models, cold chain |
| `mobility` | [#431](https://github.com/tobbikz/Lyn/issues/431) | Mobility / smart city — transit, EV fleets, curb agents |
| `semiconductors` | [#432](https://github.com/tobbikz/Lyn/issues/432) | Semiconductors / EDA — design-flow kits, fab data TAINTED |
| `cyber-defense` | [#433](https://github.com/tobbikz/Lyn/issues/433) | Cyber defense — detect/respond playbooks (defensive only) |
| `identity` | [#434](https://github.com/tobbikz/Lyn/issues/434) | Identity / reputation — agent identity, attestations, SSI kits |
| `ocean` | [#435](https://github.com/tobbikz/Lyn/issues/435) | Ocean / blue economy — maritime, ports, ocean sensing |
| `simulation` | [#436](https://github.com/tobbikz/Lyn/issues/436) | General digital twin / multiphysics orchestration |
| `media` | [#437](https://github.com/tobbikz/Lyn/issues/437) | Media pipelines — render/edit farms as kits (rights-aware) |
| `accessibility` | [#438](https://github.com/tobbikz/Lyn/issues/438) | Accessibility / inclusive interfaces for agents+humans |
| `science-ops` | [#439](https://github.com/tobbikz/Lyn/issues/439) | Science ops — paper/repro packs, multi-lab fleets |

## Non-goals

- Medical device / dual-use bio / unlicensed brokerage / unsupervised weapons
- Quantum batch 5 without product-bar review

## Law batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for legal text pipelines | [#388](https://github.com/tobbikz/Lyn/issues/388) |
| 2 | Statute/regulation corpus ingest (public domain / licensed) | [#389](https://github.com/tobbikz/Lyn/issues/389) |
| 3 | Contract clause segmenter kit (TAINTED NLP) | [#390](https://github.com/tobbikz/Lyn/issues/390) |
| 4 | Obligation / deadline extract → TaskContract | [#391](https://github.com/tobbikz/Lyn/issues/391) |
| 5 | Citation graph mem refs (@mem) | [#392](https://github.com/tobbikz/Lyn/issues/392) |
| 6 | Jurisdiction + governing-law labels | [#393](https://github.com/tobbikz/Lyn/issues/393) |
| 7 | Privileged/SECRET client-matter tags | [#394](https://github.com/tobbikz/Lyn/issues/394) |
| 8 | Human verify_gate required before external send | [#395](https://github.com/tobbikz/Lyn/issues/395) |
| 9 | Compliance checklist as Lyn contracts @pre/@post | [#396](https://github.com/tobbikz/Lyn/issues/396) |
| 10 | eDiscovery export pack (audit chain) | [#397](https://github.com/tobbikz/Lyn/issues/397) |
| 11 | Court calendar / deadline INTENT kinds | [#398](https://github.com/tobbikz/Lyn/issues/398) |
| 12 | Template agreement fill (no auto-sign) | [#399](https://github.com/tobbikz/Lyn/issues/399) |
| 13 | Refuse unauthorized practice-of-law prompts in harness | [#400](https://github.com/tobbikz/Lyn/issues/400) |
| 14 | Corpus: synthetic NDA clause smoke | [#401](https://github.com/tobbikz/Lyn/issues/401) |
| 15 | lyn kits lists law | [#402](https://github.com/tobbikz/Lyn/issues/402) |
| 16 | FEATURES F-LAW-* planned rows | [#403](https://github.com/tobbikz/Lyn/issues/403) |
| 17 | SECURITY_LAW.md — not legal advice | [#404](https://github.com/tobbikz/Lyn/issues/404) |
 `live` needs corpus/smoke (WIP=1). Kits **TAINTED** until `verify_gate`.

## WIP order (engineering)

1. **Quantum** — execute Q0→Q6 + PQC kits against batches 1–4 (**inventory frozen** after batch 4)
2. **Biotech** — epic [#171](https://github.com/tobbikz/Lyn/issues/171)
3. **Medicine** — epic [#172](https://github.com/tobbikz/Lyn/issues/172)
4. **Full QA** — residual smokes + QA campaign gaps ([QA_CAMPAIGN_2026-12.md](QA_CAMPAIGN_2026-12.md))
5. Then deepen **climate / robotics / finance / law**

**Law / regtech (leyes):** epic [#386](https://github.com/tobbikz/Lyn/issues/386) — queued after finance (or when prioritized).

## Epics

| Domain | Epic | Inventory |
|--------|------|-----------|
| AI↔AI wire | [#169](https://github.com/tobbikz/Lyn/issues/169) | #173–#182 |
| Portfolio | [#170](https://github.com/tobbikz/Lyn/issues/170) | this doc |
| Quantum A/B | [#51](https://github.com/tobbikz/Lyn/issues/51)/[#52](https://github.com/tobbikz/Lyn/issues/52) | batches 1–4 |
| Quantum tracker | [#53](https://github.com/tobbikz/Lyn/issues/53) · escape [#283](https://github.com/tobbikz/Lyn/issues/283) | freeze |
| Biotech | [#171](https://github.com/tobbikz/Lyn/issues/171) | #183–#207 |
| Medicine | [#172](https://github.com/tobbikz/Lyn/issues/172) | #208–#232 |
| Climate / energy | [#285](https://github.com/tobbikz/Lyn/issues/285) | #288–#302 |
| Robotics / control | [#286](https://github.com/tobbikz/Lyn/issues/286) | #303–#318 |
| Finance | [#287](https://github.com/tobbikz/Lyn/issues/287) | #319–#334 |

Wire stimulus: [Disclose.tv framing](https://x.com/disclosetv/status/2130327331847966955).

## Quantum batches

| Batch | Inventory | Issues |
|-------|-----------|--------|
| 1 | #1–62 | #54–#115 |
| 2 | #63–112 | #117–#167 |
| 3 | #113–162 | #233–#282 |
| 4 (freeze) | #163–212 | #335–#384 |

## Climate batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for climate pipelines | [#288](https://github.com/tobbikz/Lyn/issues/288) |
| 2 | Weather API kit (Open-Meteo/etc) TAINTED | [#289](https://github.com/tobbikz/Lyn/issues/289) |
| 3 | NetCDF / GRIB ingest kit | [#290](https://github.com/tobbikz/Lyn/issues/290) |
| 4 | Time-series carbon intensity ingest | [#291](https://github.com/tobbikz/Lyn/issues/291) |
| 5 | Grid load / demand forecast tabular kit | [#292](https://github.com/tobbikz/Lyn/issues/292) |
| 6 | Renewables plant telemetry schema INTENT | [#293](https://github.com/tobbikz/Lyn/issues/293) |
| 7 | Carbon accounting ledger mem + audit | [#294](https://github.com/tobbikz/Lyn/issues/294) |
| 8 | Satellite/raster metadata kit (no full GIS in-kernel) | [#295](https://github.com/tobbikz/Lyn/issues/295) |
| 9 | Climate scenario YAML→Lyn contracts | [#296](https://github.com/tobbikz/Lyn/issues/296) |
| 10 | Energy market price feed kit | [#297](https://github.com/tobbikz/Lyn/issues/297) |
| 11 | Air quality / emissions sensor stream | [#298](https://github.com/tobbikz/Lyn/issues/298) |
| 12 | Corpus: weather fetch smoke (synthetic) | [#299](https://github.com/tobbikz/Lyn/issues/299) |
| 13 | lyn kits lists climate | [#300](https://github.com/tobbikz/Lyn/issues/300) |
| 14 | FEATURES F-CL-* planned rows | [#301](https://github.com/tobbikz/Lyn/issues/301) |
| 15 | SECURITY_CLIMATE.md non-goals | [#302](https://github.com/tobbikz/Lyn/issues/302) |

## Robotics batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for robots (motion gated) | [#303](https://github.com/tobbikz/Lyn/issues/303) |
| 2 | ROS2 bridge kit (TAINTED) | [#304](https://github.com/tobbikz/Lyn/issues/304) |
| 3 | Joint state / twist message types | [#305](https://github.com/tobbikz/Lyn/issues/305) |
| 4 | URDF/Xacro metadata ingest | [#306](https://github.com/tobbikz/Lyn/issues/306) |
| 5 | Sim (Gazebo/Isaac) kit door | [#307](https://github.com/tobbikz/Lyn/issues/307) |
| 6 | Serial/USB actuator kit (sandbox) | [#308](https://github.com/tobbikz/Lyn/issues/308) |
| 7 | Camera/depth frame stub (TAINTED) | [#309](https://github.com/tobbikz/Lyn/issues/309) |
| 8 | PID / simple controller in .lyn dogfood | [#310](https://github.com/tobbikz/Lyn/issues/310) |
| 9 | Trajectory INTENT kind + fuel budget | [#311](https://github.com/tobbikz/Lyn/issues/311) |
| 10 | E-stop / constitution hard interrupt | [#312](https://github.com/tobbikz/Lyn/issues/312) |
| 11 | SLAM result ingest (map JSON) | [#313](https://github.com/tobbikz/Lyn/issues/313) |
| 12 | Multi-robot fleet UDS/TCP peers | [#314](https://github.com/tobbikz/Lyn/issues/314) |
| 13 | Corpus: dry-run motion plan smoke | [#315](https://github.com/tobbikz/Lyn/issues/315) |
| 14 | lyn kits lists robotics | [#316](https://github.com/tobbikz/Lyn/issues/316) |
| 15 | FEATURES F-ROB-* planned rows | [#317](https://github.com/tobbikz/Lyn/issues/317) |
| 16 | SECURITY_ROBOTICS.md — no unsupervised weapons | [#318](https://github.com/tobbikz/Lyn/issues/318) |

## Finance batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for money-touching calls | [#319](https://github.com/tobbikz/Lyn/issues/319) |
| 2 | Market data OHLC kit (TAINTED) | [#320](https://github.com/tobbikz/Lyn/issues/320) |
| 3 | Order ticket schema INTENT (paper first) | [#321](https://github.com/tobbikz/Lyn/issues/321) |
| 4 | Paper trading ledger mem + audit | [#322](https://github.com/tobbikz/Lyn/issues/322) |
| 5 | Risk limits as @pre/@post contracts | [#323](https://github.com/tobbikz/Lyn/issues/323) |
| 6 | PnL / NAV report emit | [#324](https://github.com/tobbikz/Lyn/issues/324) |
| 7 | FX rate feed kit | [#325](https://github.com/tobbikz/Lyn/issues/325) |
| 8 | Portfolio positions JSON schema | [#326](https://github.com/tobbikz/Lyn/issues/326) |
| 9 | Broker REST kit stub (read-only default) | [#327](https://github.com/tobbikz/Lyn/issues/327) |
| 10 | Settlement / confirmations audit chain | [#328](https://github.com/tobbikz/Lyn/issues/328) |
| 11 | SECRET labels on account ids | [#329](https://github.com/tobbikz/Lyn/issues/329) |
| 12 | Kill-switch degrade_route on risk breach | [#330](https://github.com/tobbikz/Lyn/issues/330) |
| 13 | Corpus: paper order smoke | [#331](https://github.com/tobbikz/Lyn/issues/331) |
| 14 | lyn kits lists finance | [#332](https://github.com/tobbikz/Lyn/issues/332) |
| 15 | FEATURES F-FIN-* planned rows | [#333](https://github.com/tobbikz/Lyn/issues/333) |
| 16 | SECURITY_FINANCE.md — no unlicensed brokerage claim | [#334](https://github.com/tobbikz/Lyn/issues/334) |



## Future domains (stubs)

Epic [#408](https://github.com/tobbikz/Lyn/issues/408) — expand inventories later.

| Slug | Issue | Sketch |
|------|-------|--------|
| `space` | [#425](https://github.com/tobbikz/Lyn/issues/425) | Space / orbital — TT&C, satops, mission planning kits |
| `education` | [#426](https://github.com/tobbikz/Lyn/issues/426) | Education — tutor agents, curriculum contracts, assessment wire |
| `manufacturing` | [#427](https://github.com/tobbikz/Lyn/issues/427) | Manufacturing / IIoT — MES, digital twin, PLC bridges |
| `logistics` | [#428](https://github.com/tobbikz/Lyn/issues/428) | Logistics / supply chain — track-trace, routing, ETA agents |
| `materials` | [#429](https://github.com/tobbikz/Lyn/issues/429) | Materials / chemistry — DFT/MD kits, lab ELN beyond bio |
| `agriculture` | [#430](https://github.com/tobbikz/Lyn/issues/430) | Agriculture / food — ag-sensors, yield models, cold chain |
| `mobility` | [#431](https://github.com/tobbikz/Lyn/issues/431) | Mobility / smart city — transit, EV fleets, curb agents |
| `semiconductors` | [#432](https://github.com/tobbikz/Lyn/issues/432) | Semiconductors / EDA — design-flow kits, fab data TAINTED |
| `cyber-defense` | [#433](https://github.com/tobbikz/Lyn/issues/433) | Cyber defense — detect/respond playbooks (defensive only) |
| `identity` | [#434](https://github.com/tobbikz/Lyn/issues/434) | Identity / reputation — agent identity, attestations, SSI kits |
| `ocean` | [#435](https://github.com/tobbikz/Lyn/issues/435) | Ocean / blue economy — maritime, ports, ocean sensing |
| `simulation` | [#436](https://github.com/tobbikz/Lyn/issues/436) | General digital twin / multiphysics orchestration |
| `media` | [#437](https://github.com/tobbikz/Lyn/issues/437) | Media pipelines — render/edit farms as kits (rights-aware) |
| `accessibility` | [#438](https://github.com/tobbikz/Lyn/issues/438) | Accessibility / inclusive interfaces for agents+humans |
| `science-ops` | [#439](https://github.com/tobbikz/Lyn/issues/439) | Science ops — paper/repro packs, multi-lab fleets |

## Non-goals

- Medical device / dual-use bio / unlicensed brokerage / unsupervised weapons
- Quantum batch 5 without product-bar review

## Law batch 1

| # | Item | Issue |
|---|------|-------|
| 1 | Effect/cap pack for legal text pipelines | [#388](https://github.com/tobbikz/Lyn/issues/388) |
| 2 | Statute/regulation corpus ingest (public domain / licensed) | [#389](https://github.com/tobbikz/Lyn/issues/389) |
| 3 | Contract clause segmenter kit (TAINTED NLP) | [#390](https://github.com/tobbikz/Lyn/issues/390) |
| 4 | Obligation / deadline extract → TaskContract | [#391](https://github.com/tobbikz/Lyn/issues/391) |
| 5 | Citation graph mem refs (@mem) | [#392](https://github.com/tobbikz/Lyn/issues/392) |
| 6 | Jurisdiction + governing-law labels | [#393](https://github.com/tobbikz/Lyn/issues/393) |
| 7 | Privileged/SECRET client-matter tags | [#394](https://github.com/tobbikz/Lyn/issues/394) |
| 8 | Human verify_gate required before external send | [#395](https://github.com/tobbikz/Lyn/issues/395) |
| 9 | Compliance checklist as Lyn contracts @pre/@post | [#396](https://github.com/tobbikz/Lyn/issues/396) |
| 10 | eDiscovery export pack (audit chain) | [#397](https://github.com/tobbikz/Lyn/issues/397) |
| 11 | Court calendar / deadline INTENT kinds | [#398](https://github.com/tobbikz/Lyn/issues/398) |
| 12 | Template agreement fill (no auto-sign) | [#399](https://github.com/tobbikz/Lyn/issues/399) |
| 13 | Refuse unauthorized practice-of-law prompts in harness | [#400](https://github.com/tobbikz/Lyn/issues/400) |
| 14 | Corpus: synthetic NDA clause smoke | [#401](https://github.com/tobbikz/Lyn/issues/401) |
| 15 | lyn kits lists law | [#402](https://github.com/tobbikz/Lyn/issues/402) |
| 16 | FEATURES F-LAW-* planned rows | [#403](https://github.com/tobbikz/Lyn/issues/403) |
| 17 | SECURITY_LAW.md — not legal advice | [#404](https://github.com/tobbikz/Lyn/issues/404) |
