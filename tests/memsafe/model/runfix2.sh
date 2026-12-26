#!/bin/bash
cd "$(dirname "$0")"; N=../../../capc; ok=0; bad=0; fixed=0; rej=0
for s in $(seq $1 $2); do
  exp=$(python3 gen2.py $s m$s.cap)
  out=$(timeout 10 $N --fix-memory -o /tmp/msf/ms_fix_xx m$s.cap 2>&1)
  mem=$(echo "$out" | grep -c MemoryError); notes=$(echo "$out" | grep -c "fix-memory inserted")
  if [ -x /tmp/ms_fix_xx ] && [ $mem -eq 0 ]; then timeout 5 /tmp/ms_fix_xx >/dev/null 2>&1; rc=$?; [ $rc -ge 124 ] && { echo "RUNTIME-CRASH $s"; bad=$((bad+1)); }; fi; rm -f /tmp/ms_fix_xx
  if [ "$exp" == "ACCEPT" ]; then if [ $mem -eq 0 ] && [ $notes -eq 0 ]; then ok=$((ok+1)); rm -f m$s.cap; else echo "ACCEPT-CHANGED $s"; bad=$((bad+1)); fi
  else if [ $mem -gt 0 ]; then rej=$((rej+1)); rm -f m$s.cap; elif [ $notes -gt 0 ]; then fixed=$((fixed+1)); rm -f m$s.cap; else echo "BUG-SILENT $s"; bad=$((bad+1)); fi; fi
done
echo "accepted_unchanged=$ok fixed=$fixed rejected=$rej PROBLEMS=$bad"
