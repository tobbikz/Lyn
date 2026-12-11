#!/usr/bin/env bash
# F-SPEED-04 smoke = measured bank3 (scan/pop/cmp) + strict gate < 1.0
exec "$(cd "$(dirname "$0")" && pwd)/f_speed_04_bench.sh"
