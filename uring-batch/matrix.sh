#!/usr/bin/env bash
# usage: matrix.sh <binary> <runs> <out> <scenario>...
bin=$1; runs=$2; out=$3; shift 3
scenarios=("$@")
: > "$out"
for run in $(seq 1 "$runs"); do
  n=${#scenarios[@]}
  for k in $(seq 0 $((n - 1))); do
    s=${scenarios[$(((k + run) % n))]}
    for workers in 1 4; do
      for ms in true false; do
       for eager in true false adaptive; do
        line=$(GEARS_IO_URING_EAGER=$eager GEARS_IO_URING_MULTISHOT=$ms SCALANATIVE_GC_TRAP_BASED_YIELDPOINTS=0 timeout 120 \
          "$bin" --backend uring --workers $workers --scenarios "$s" 2>&1 | grep '^bench:' | head -1)
        us=$(echo "$line" | sed -E 's/.* ([0-9.]+) us\/op.*/\1/')
        echo "$run $workers $ms $eager $s ${us:-FAIL}" >> "$out"
       done
      done
    done
  done
done
