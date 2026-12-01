#!/usr/bin/env bash
while ! grep -q DONE ~/m3.txt; do sleep 20; done
S="tcp-concurrent tcp-concurrent-serve4 unix-concurrent unix-concurrent-serve4"
EXTRA_ARGS="--connections 8" ./matrix3.sh ~/iocapbench-ub 3 ~/m4-c8.txt ~/configs4.txt "4:- 4:pin" $S
EXTRA_ARGS="--connections 512 --scale 0.1" ./matrix3.sh ~/iocapbench-ub 3 ~/m4-c512.txt ~/configs4.txt "4:- 4:pin" $S
BENCH_MESSAGE=4096 ./matrix3.sh ~/iocapbench-ub 3 ~/m4-m4k.txt ~/configs4.txt "4:- 4:pin" $S
echo ALLDONE > ~/m4.done
