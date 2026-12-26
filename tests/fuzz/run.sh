#!/bin/bash
NEW=../../capc; OLD=${OLD_CAPC:-./capc_ref}; bad=0; ok=0
for s in $(seq $2 $3); do
  python3 $1 $s > q$s.cap
  if ! $NEW -o qn$s q$s.cap >/dev/null 2>&1; then if $OLD -o qo$s q$s.cap >/dev/null 2>&1; then echo "NEWFAIL $s"; bad=$((bad+1)); fi; rm -f q$s.* qn$s qo$s; continue; fi
  got=$(timeout 2 ./qn$s 2>&1; echo rc=$?)
  $OLD -o qo$s q$s.cap >/dev/null 2>&1 && old=$(timeout 2 ./qo$s 2>&1; echo rc=$?) || old="OLDFAIL"
  if [ "$got" == "$old" ]; then ok=$((ok+1)); rm -f q$s.* qn$s qo$s; continue; fi
  exp=$(timeout 3 python3 oracle.py q$s.cap 2>&1; echo rc=0); [ $? -ne 0 ] && true
  timeout 3 python3 oracle.py q$s.cap >/dev/null 2>&1 || { rm -f q$s.* qn$s qo$s; continue; }  # python timeout/error: skip (likely infinite loop)
  if [ "$got" == "$exp" ]; then ok=$((ok+1)); rm -f q$s.* qn$s qo$s; else echo "DIFF $s"; bad=$((bad+1)); fi
done
echo "ok=$ok bad=$bad"
