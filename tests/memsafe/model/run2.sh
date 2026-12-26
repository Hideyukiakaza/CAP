#!/bin/bash
cd "$(dirname "$0")"; fp=0; fn=0; ok=0
for s in $(seq $1 $2); do
  exp=$(python3 gen2.py $s m$s.cap)
  out=$(timeout 10 ../../../capc -o /tmp/ms_model_x m$s.cap 2>&1 | head -1)
  if echo "$out" | grep -q "MemoryError"; then got=REJECT; elif [ -z "$out" ]; then got=ACCEPT; else got="OTHER:$out"; fi
  if [ "$exp" == "$got" ]; then ok=$((ok+1)); rm -f m$s.cap
  else [ "$exp" == "REJECT" ] && fn=$((fn+1)) || fp=$((fp+1)); echo "MISMATCH $s exp=$exp got=$got"; fi
done
echo "ok=$ok missed_bugs=$fn false_alarms=$fp"
