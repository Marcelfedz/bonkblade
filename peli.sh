#!/bin/bash
# ./peli.sh nombre segundos args...  Records every frame at 30 fps to shots/<nombre>.avi (offline, not real time).
n=$1; s=$2; shift 2; G=../tools/godot/Godot_v4.8-stable_win64_console.exe
timeout -k 3 112 $G --path . --resolution 960x540 --write-movie shots/$n.avi --fixed-fps 30 --quit-after $((s*30)) -- --nosave "$@" > shots/$n.log 2>&1; echo "$n $?"; grep -aE "SCRIPT|SHADER|at: .*\.gd" shots/$n.log | head -5
