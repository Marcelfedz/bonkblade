#!/bin/bash
# art/genera.sh script.py name...   Runs several art jobs at once and shows only the result
PY=../abuela-express/art/.venv/Scripts/python.exe; s=$1; shift
for z in "$@"; do ( timeout 110 $PY art/$s $z > shots/art_$z.txt 2>&1; echo "$z $(grep -aE '^\[art\]|Error|line [0-9]+, in' shots/art_$z.txt | tail -3 | tr '\n' ' ')" ) & done; wait
