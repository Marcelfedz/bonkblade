#!/bin/bash
# ./correr.sh <segundos> args...  Runs without a window and prints only errors and bot lines.
G=../tools/godot/Godot_v4.8-stable_win64_console.exe; t=$1; shift
timeout -k 3 $t $G --headless --fixed-fps 60 --path . -- --mute --nosave "$@" 2>&1 | grep -aE "\[bot|\[fps|ERROR|Error|at: .*\.gd" | grep -v "RID alloc\|Unreferenced\|PagedAll" | awk "!v[\$0]++" | head -${N:-24} | cut -c1-260
