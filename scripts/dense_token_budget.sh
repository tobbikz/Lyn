#!/usr/bin/env bash
# Measure dense corpus size (chars). Compare to a baseline commit if given.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
total=$(wc -c corpus/*.lyn | tail -1 | awk '{print $1}')
files=$(ls corpus/*.lyn | wc -l)
echo "corpus_files=$files"
echo "corpus_bytes=$total"
if [[ $# -ge 1 ]]; then
  base="$1"
  old=$(git show "$base:corpus" 2>/dev/null | wc -c || echo 0)
  echo "note: pass a treeish and manually diff with: git show $base:corpus/hello.lyn"
fi
