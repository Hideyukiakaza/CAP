Differential fuzz for the typed fast tier.
Usage (from tests/fuzz): `OLD_CAPC=/path/to/reference/capc ./run.sh gen.py 1 100`
Each random int program must match the reference compiler or a 64-bit-wrapping
Python oracle (oracle.py, needs numpy). Programs that are invalid for both, or that
the oracle cannot finish (infinite loops), are skipped. The reference compiler has
known else-branch scoping bugs, so a mismatch with it alone is not a failure.
