#!/usr/bin/env bash
# F-SPEED-01 smoke = measured bench + gate
exec "$(cd "$(dirname "$0")" && pwd)/f_speed_01_bench.sh"
