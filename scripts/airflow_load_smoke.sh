#!/usr/bin/env bash
# Load Lyn-emitted DAG with installed Airflow (vendor pip).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
"$LYN" corpus/airflow_dag.lyn >/dev/null
export PYTHONPATH="$ROOT/.lyn-vendor/pip${PYTHONPATH:+:$PYTHONPATH}"
export AIRFLOW_HOME=/tmp/lyn_airflow_home
mkdir -p "$AIRFLOW_HOME/dags"
cp -f /tmp/lyn_corpus_af.py "$AIRFLOW_HOME/dags/lyn_corpus.py"
python3 - <<'PY'
import os, sys
sys.path.insert(0, os.environ.get("PYTHONPATH","").split(":")[0])
ns = {}
exec(open("/tmp/lyn_airflow_home/dags/lyn_corpus.py").read(), ns)
dag = ns["dag"]
assert dag.dag_id == "lyn_corpus", dag.dag_id
ids = list(dag.task_ids)
assert ids == ["extract", "load"], ids
# dependency
extract, load = dag.task_dict["extract"], dag.task_dict["load"]
assert load.task_id in {t.task_id for t in extract.downstream_list}
print("airflow_load_ok", dag.dag_id, ids)
PY
