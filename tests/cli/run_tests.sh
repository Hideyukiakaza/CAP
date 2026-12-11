#!/usr/bin/env bash
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPC="$ROOT/../../capc"

out="$("$CAPC" --version)"
exp="$(cat "$ROOT/golden/version.out")"

if [ "$out" = "$exp" ]; then
    echo "PASS     cli_version"
else
    echo "FAIL     cli_version"
    diff <(echo "$exp") <(echo "$out")
    return 1 2>/dev/null || exit 1
fi

# Large generated program: more than 1024 tokens and more than 1 MB of machine code
# (regression tests for the token-buffer growth bug and the code-buffer overflow).
tmp="$(mktemp -d)"
python3 - "$tmp/large.cap" <<'PY'
import sys
n = 2200
body = []
for i in range(n):
    body.append(f"fn f{i}(a, b):\n    c = a + b * {i}\n    if c > 10:\n        return c - 1\n    return c\n")
body.append("fn main():\n    return f1(1, 2)\n")
open(sys.argv[1], "w").write("\n".join(body))
PY
if "$CAPC" -o "$tmp/large" "$tmp/large.cap" >/dev/null 2>&1 && "$tmp/large"; [ $? -eq 3 ]; then
    echo "PASS     cli_large_program"
else
    echo "FAIL     cli_large_program"
    rm -rf "$tmp"
    exit 1
fi
rm -rf "$tmp"
