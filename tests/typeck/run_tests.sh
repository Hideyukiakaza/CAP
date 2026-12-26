#!/bin/bash
# Golden tests for the static type pass: capc --dump-types <f>.cap == <f>.expected
cd "$(dirname "$0")/../.." || exit 1
pass=0; fail=0
for f in tests/typeck/*.cap; do
  exp="${f%.cap}.expected"
  if [ "$1" = "--update" ]; then ./capc --dump-types "$f" > "$exp"; continue; fi
  if diff -q <(./capc --dump-types "$f") "$exp" >/dev/null; then pass=$((pass+1)); echo "PASS     $(basename "$f" .cap)"
  else fail=$((fail+1)); echo "FAIL     $(basename "$f" .cap)"; fi
done
[ "$1" = "--update" ] || echo "Results: $pass passed, $fail failed"
[ $fail -eq 0 ]
