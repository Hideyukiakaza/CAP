#!/bin/bash
# --fix-memory: pure leaks are repaired (free() inserted, program compiles and re-checks clean);
# everything else (use after free, double free, moves, nulls, inconsistent ownership,
# maybe-freed) must still be rejected.
cd "$(dirname "$0")"; CAPC=../../../capc; bad=0; n=0
FIXABLE="R01 R04 R09 R14 R19 R20 R21 R26 R27 R29"
for f in R*.cap; do
  n=$((n+1)); id=${f%%_*}
  out=$(timeout 10 $CAPC --fix-memory -o /tmp/ms_fixrun_x $f 2>&1)
  if echo "$out" | grep -q MemoryError; then got=REJECT; else got=FIX; fi
  if echo " $FIXABLE " | grep -q " $id "; then exp=FIX; else exp=REJECT; fi
  [ "$exp" != "$got" ] && { echo "MISMATCH $f exp=$exp got=$got"; bad=$((bad+1)); }
  if [ "$got" == "FIX" ]; then timeout 5 /tmp/ms_fixrun_x >/dev/null 2>&1; [ $? -ge 124 ] && { echo "RUNTIME-CRASH $f"; bad=$((bad+1)); }; fi
done
echo "fix-memory corpus: $n programs, $bad problems"; [ $bad -eq 0 ]
