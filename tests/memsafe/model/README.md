Model-based fuzz for the memory checker. gen.py and gen3.py (intraprocedural: alloc/free/rel/peek/use, plus null stores and container stores in gen3, with
branches and early returns) and gen2.py (interprocedural: helper functions that free, read or
forward their argument) each generate a program and an expected verdict from an independent
Python model of the ownership rules. `./run.sh 1 200` / `./run2.sh 1 200` compare the compiler's
verdict (MemoryError or clean compile) with the model; any MISMATCH is a checker bug.
