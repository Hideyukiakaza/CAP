#!/bin/bash
cd "$(dirname "$0")"; N=../../../capc; clean=0; fixed=0; rejected_leak=0; bug_ok=0; bad=0
for s in $(seq $1 $2); do
  exp=$(python3 gen3k.py $s m$s.cap)
  out=$(timeout 10 $N --fix-memory -o /tmp/ms_fix_xx m$s.cap 2>&1); if [ -x /tmp/ms_fix_xx ] && [ $(echo "$out" | grep -c MemoryError) -eq 0 ]; then timeout 5 /tmp/ms_fix_xx >/dev/null 2>&1; rc=$?; [ $rc -ge 124 ] && echo "RUNTIME-CRASH $s rc=$rc"; fi; rm -f /tmp/ms_fix_xx
  mem=$(echo "$out" | grep -c MemoryError); notes=$(echo "$out" | grep -c "fix-memory inserted"); other=$(echo "$out" | grep -c "Error:" )
  case $exp in
   CLEAN) if [ $mem -eq 0 ] && [ $notes -eq 0 ] && [ $other -eq 0 ]; then clean=$((clean+1)); rm -f m$s.cap; else echo "CLEAN-BUT-CHANGED $s: $out" | head -2; bad=$((bad+1)); fi;;
   BUG) if [ $mem -gt 0 ]; then bug_ok=$((bug_ok+1)); rm -f m$s.cap; else echo "BUG-COMPILED $s"; bad=$((bad+1)); fi;;
   LEAKONLY) if [ $mem -eq 0 ] && [ $notes -gt 0 ]; then fixed=$((fixed+1)); rm -f m$s.cap; elif [ $mem -gt 0 ]; then rejected_leak=$((rejected_leak+1)); rm -f m$s.cap; else echo "LEAK-SILENT $s: $out" | head -2; bad=$((bad+1)); fi;;
  esac
done
echo "clean=$clean fixed=$fixed leak_rejected(not auto-fixable)=$rejected_leak bugs_rejected=$bug_ok  PROBLEMS=$bad"
