#!/bin/bash
# Junta capturas en una hoja: ./hoja.sh salida.jpg columnas a.png b.png ...
o=$1; c=$2; shift 2; n=$#; r=$(( (n+c-1)/c )); i=0; for f in "$@"; do cp "$f" shots/_h$(printf %02d $i).png; i=$((i+1)); done
ffmpeg -nostdin -y -loglevel error -framerate 1 -i shots/_h%02d.png -vf "scale=800:-1,tile=${c}x${r}" -frames:v 1 -q:v 3 $o; rm -f shots/_h*.png
