#!/bin/bash
# R*.cap must be rejected with a MemoryError, A*.cap must compile cleanly.
cd "$(dirname "$0")"; CAPC=../../../capc; miss=0; n=0
for f in R*.cap A*.cap; do
  n=$((n+1)); out=$(timeout 10 $CAPC -o /tmp/ms_corpus_x $f 2>&1 | head -1)
  case $f in R*) exp=REJECT;; *) exp=ACCEPT;; esac
  if echo "$out" | grep -q "MemoryError"; then got=REJECT; else got=ACCEPT; fi
  [ "$exp" != "$got" ] && { echo "MISS $f exp=$exp got=$got [$out]"; miss=$((miss+1)); }
done
echo "memsafe corpus: $n programs, $miss misses"; [ $miss -eq 0 ]
