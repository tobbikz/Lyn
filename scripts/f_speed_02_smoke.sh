#!/usr/bin/env bash
# F-SPEED-02 smoke = measured ILP+fill bench + strict gate < 1.0
exec "$(cd "$(dirname "$0")" && pwd)/f_speed_02_bench.sh"
