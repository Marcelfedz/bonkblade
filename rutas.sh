#!/bin/bash
# ./rutas.sh  Measures every jump of every route: edge gap / height. "!!" = too far, "choca" = overlaps another step.
G=../tools/godot/Godot_v4.8-stable_win64_console.exe
for m in ${@:-1 2 3 4 5 6}; do timeout 25 $G --headless --fixed-fps 60 --path . -- --mute --nosave --bot=1 --mundo=$m --rutas --tope=1 2>&1 | grep -aE "\[bot\] (llave|parkour|secreto)|\[pos\]|SCRIPT ERROR|rutas.gd:|at: .*\.gd" > shots/ruta$m.txt & done; wait
for m in ${@:-1 2 3 4 5 6}; do echo "== mapa $m"; grep -av "\[pos\]" shots/ruta$m.txt | sort -u; done
