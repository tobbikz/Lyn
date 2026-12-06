# Polyglot status (real smoke)

| Item | Done? | Notes |
|------|-------|-------|
| browser Firefox | **YES** | `browser_eval(...,"firefox")` |
| browser Chromium | **YES** | `browser_eval(...,"chromium")` + chromedriver |
| Ruby/PHP/R/Java | **YES** | installed + smoke |
| Cursor wire-default | **YES** | `.cursor/rules/lyn-wire-default.mdc` |
| Framework DX | **YES** | Airflow, React, Django, Flask, FastAPI, Express |
| `lyn pkg add` | **YES** | pip/npm → `.lyn-vendor` |
| Airflow load | **YES** | `scripts/airflow_load_smoke.sh` loads Lyn DAG under Airflow 3.4 |

## Honest scope (not “Python clone”)

Lyn is the **authoring / control plane**. You write **Lyn syntax**; heavy libs run via polyglot kits or emitted framework files. That is **more** for agents (IR, effects, wire, gates) — not a line-for-line rewrite of CPython inside Lyn.

## Airflow from Lyn

Lyn source → `af_dag_write` → real `.py` DAG → Airflow imports it (`airflow_load_smoke.sh`).
