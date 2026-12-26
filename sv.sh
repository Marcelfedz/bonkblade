#!/bin/bash
# ./sv.sh name sword life [extra]: a bot in survival; result in shots/svname.txt
n=$1; e=$2; v=$3; shift 3; N=60 ./correr.sh ${T:-80} --bot=1 --super --espada=$e --vida=$v --tope=${TOPE:-300} "$@" > shots/sv$n.txt
