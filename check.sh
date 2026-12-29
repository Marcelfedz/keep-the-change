#!/bin/bash
# Imports what changed, then looks for parse errors in every script.
G=${GODOT:-../tools/godot/Godot_v4.8-stable_win64.exe}; F="RID all\|Unreferenced\|PagedAll\|leaked"
timeout -k 3 60 $G --headless --import --path . 2>&1 | grep -aE "SCRIPT ERROR|SHADER ERROR|Failed|at: .*\.gd" | grep -v "$F" | sort -u | head -20
