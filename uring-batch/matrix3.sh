#!/usr/bin/env bash
# usage: matrix3.sh <binary> <runs> <out> <configs-file> <placements> <scenarios...>
# configs-file: lines "label backend ENV=v ENV=v"; placements: e.g. "1:- 4:- 4:pin"
bin=$1; runs=$2; out=$3; configs=$4; placements=$5; shift 5
scenarios=("$@")
mapfile -t cfgs < "$configs"
: > "$out"
for run in $(seq 1 "$runs"); do
  n=${#scenarios[@]}
  for k in $(seq 0 $((n - 1))); do
    s=${scenarios[$(((k + run) % n))]}
    for p in $placements; do
      workers=${p%%:*}; pin=${p##*:}
      m=${#cfgs[@]}
      for j in $(seq 0 $((m - 1))); do
        read -r label backend envs <<< "${cfgs[$(((j + run + k) % m))]}"
        pinenv=""; [ "$pin" = pin ] && pinenv="GEARS_POOL_PIN=1"
        line=$(env $envs $pinenv SCALANATIVE_GC_TRAP_BASED_YIELDPOINTS=0 timeout 120 \
          "$bin" --backend "$backend" --workers "$workers" --scenarios "$s" ${EXTRA_ARGS:-} 2>&1 | grep '^bench:' | head -1)
        us=$(echo "$line" | sed -E 's/.* ([0-9.]+) us\/op.*/\1/')
        echo "$run $workers $pin $label $s ${us:-FAIL}" >> "$out"
      done
    done
  done
done
echo DONE >> "$out"
