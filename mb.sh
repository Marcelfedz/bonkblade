#!/bin/bash
# ./mb.sh name map zone round sword life [extra]: one bot against a mini boss or a room
n=$1; shift; N=40 ./correr.sh 85 --bot=1 --mundo=$1 --isla=$2 --ronda=$3 --espada=$4 --vida=$5 --tope=${TOPE:-110} $6 $7 > shots/mb$n.txt
