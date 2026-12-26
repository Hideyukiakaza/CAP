#!/bin/bash
# print(f"...") differential fuzz: new compiler vs a reference capc (OLD_CAPC) on random f-strings
# mixing ints, floats, bools, strings, lists and expressions. Usage: OLD_CAPC=ref/capc ./run.sh 1 100
cd "$(dirname "$0")"; NEW=../../capc; OLD=${OLD_CAPC:-./capc_ref}; ok=0; bad=0
for s in $(seq $1 $2); do
  python3 gen.py $s > ff.cap
  $OLD -o ff_o ff.cap >/dev/null 2>&1 || continue
  $NEW -o ff_n ff.cap >/dev/null 2>&1 || { echo "COMPILEFAIL $s"; bad=$((bad+1)); continue; }
  a=$(timeout 5 ./ff_o 2>&1); b=$(timeout 5 ./ff_n 2>&1)
  if [ "$a" == "$b" ]; then ok=$((ok+1)); else echo "DIFF $s"; bad=$((bad+1)); cp ff.cap ffdiff$s.cap; fi
done
rm -f ff.cap ff_o ff_n; echo "ok=$ok bad=$bad"
