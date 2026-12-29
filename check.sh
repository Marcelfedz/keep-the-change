#!/bin/bash
# Imports what changed and looks for parse errors in every script. Fails if there are any.
G=${GODOT:-../tools/godot/Godot_v4.8-stable_win64.exe}
O=$(timeout -k 3 60 $G --headless --import --path . 2>&1 | grep -aE "SCRIPT ERROR|SHADER ERROR|Failed|at: .*\.gd" | sort -u | head -20)
[ -z "$O" ] || { echo "$O"; exit 1; }
