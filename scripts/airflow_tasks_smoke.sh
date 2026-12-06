#!/usr/bin/env bash
# Run Lyn-emitted DAG tasks via `airflow tasks test` (not just import).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LYN="${LYN:-$ROOT/target/debug/lyn}"
"$LYN" corpus/airflow_dag.lyn >/dev/null
export PYTHONPATH="$ROOT/.lyn-vendor/pip${PYTHONPATH:+:$PYTHONPATH}"
export AIRFLOW_HOME="${AIRFLOW_HOME:-/tmp/lyn_airflow_home}"
mkdir -p "$AIRFLOW_HOME/dags"
cp -f /tmp/lyn_corpus_af.py "$AIRFLOW_HOME/dags/lyn_corpus.py"
python3 -m airflow db migrate >/dev/null 2>&1 || python3 -m airflow db init >/dev/null 2>&1 || true
ok=0
for task in extract load; do
  out="$(python3 -m airflow tasks test lyn_corpus "$task" 2024-01-01 2>&1 || true)"
  echo "$out" | rg -q "Task instance in success state" || {
    echo "airflow_tasks_fail $task" >&2
    echo "$out" | tail -40 >&2
    exit 1
  }
  echo "airflow_task_ok $task"
  ok=$((ok + 1))
done
echo "airflow_tasks_ok $ok"
