#!/usr/bin/env bash
# F-SPEED-03 smoke = measured bank2 (hash/copy/branch) + strict gate < 1.0
exec "$(cd "$(dirname "$0")" && pwd)/f_speed_03_bench.sh"
