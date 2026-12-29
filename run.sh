#!/bin/bash
# ./run.sh seconds args...   Runs without a window and prints tests and errors only. WIN=1 opens a window (needed for screenshots).
G=${GODOT:-../tools/godot/Godot_v4.8-stable_win64_console.exe}; t=$1; shift; H="--headless --fixed-fps 60"; [ -n "$WIN" ] && H="--resolution 1600x900"
timeout -k 3 $t $G $H --path . -- "$@" 2>&1 | grep -aE "^\[|ERROR|Error|at: .*\.gd" | grep -v "RID alloc\|Unreferenced\|PagedAll" | awk '!v[$0]++' | head -${N:-40} | cut -c1-240
