#!/bin/bash
# Differential fuzz of the fast tier's loops, / % << >> ~ and ?: against a 64-bit Python oracle
# (emitted alongside each program by gen7.py). A program is skipped when the oracle itself traps.
# Usage (from tests/fuzz): OLD_CAPC=/path/to/reference/capc ./run7.sh 1 100
cd "$(dirname "$0")"; NEW=../../capc; OLD=${OLD_CAPC:-./capc_ref}; ok=0; bad=0; skip=0
for s in $(seq $1 $2); do
  python3 gen7.py $s c$s.cap p$s.py
  exp=$(timeout 5 python3 p$s.py 2>/dev/null) || { skip=$((skip+1)); rm -f c$s.cap p$s.py; continue; }
  $NEW -o n$s c$s.cap >/dev/null 2>&1 || { echo "COMPILEFAIL $s"; bad=$((bad+1)); continue; }
  got=$(timeout 5 ./n$s 2>&1)
  if [ "$exp" == "$got" ]; then ok=$((ok+1)); rm -f c$s.cap p$s.py n$s; continue; fi
  $OLD -o o$s c$s.cap >/dev/null 2>&1 && old=$(timeout 5 ./o$s 2>&1) || old=OLDFAIL
  if [ "$old" == "$got" ]; then ok=$((ok+1)); rm -f c$s.cap p$s.py n$s o$s; else echo "DIFF $s"; bad=$((bad+1)); fi
done
echo "ok=$ok bad=$bad skipped=$skip"
