#!/bin/bash
# ./bots.sh  Sends bots through every route at once: 3 keys, 3 boss routes, 9 chests, 3 ducks. ./bots.sh k p 1 2 3 4 picks some.
zp(){ case $1 in 4) echo 4;; 5|6) echo 3;; *) echo 2;; esac; }; q=${@:-k p 1 2 3 4}; r(){ N=80 ./correr.sh ${T:-110} --bot=1 --mundo=$1 --isla=$2 --ronda=4 --tope=330 $4 > shots/b$1$3.txt 2>&1; }
n=0; for x in $q; do for m in ${M:-1 2 3}; do case $x in k) r $m 1 k --meta=llave & ;; p) r $m $(zp $m) p --meta=fin & ;; 1) r $m 1 1 --meta=1 & ;; *) r $m $(zp $m) $x --meta=$x & ;; esac; n=$((n+1)); [ $((n%${J:-6})) = 0 ] && wait; done; done; wait
for x in $q; do for m in ${M:-1 2 3}; do f=shots/b$m$x.txt; echo "mapa $m meta $x: $(grep -a "BIEN\|ATASC\|VUELVE" $f | paste -sd" " | cut -c1-210) | caidas: $(grep -ao "yendo a [0-9]*" $f | sort | uniq -c | sort -rn | head -4 | awk '{printf "%sx en %s, ",$1,$4}') $(grep -a "SCRIPT\|\.gd:" $f | head -2)"; done; done
