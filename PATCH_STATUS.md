# CAP kickoff patch status (Fedora build and test verification)

Implemented in this candidate:
- F-string literal-segment escape decoding for `\n`, `\t`, `\r`, `\\`, and `\"`; other escapes, including `\'`, are not decoded by this routine.
- Recursive collection formatting into the f-string buffer for x86-64 and ARM64: lists, dictionaries, nested collections, and quoted strings inside collections; top-level string interpolation remains unquoted.
- Increased f-string output buffer allocation from 256 to 4096 bytes.
- Added codegen regression source and expected-output goldens for both targets.

Verification on Fedora: `make clean && make` succeeded, and `bash tests/codegen/run_tests.sh` reported **172 passed, 0 failed, 0 skipped**, including the collection-formatting regression. Version remains 0.1.3.

## Display backend fixes (protocol fixes implemented; Weston/Xvfb verification not established by retained logs)
- Wayland: client object ids must be gap-free. ids 4.. were bound while 3 was unused, so libwayland killed the client ("not a valid new object id (4), message bind"). A wl_display.sync now allocates id 3 in both `window` and `bars` stubs.
- X11: SCREEN offset in the setup reply was 24, correct is 32 (root window/visual were read from garbage).
- X11: sends MIT-MAGIC-COOKIE-1 from $XAUTHORITY or $HOME/.Xauthority (read via /proc/self/environ), display :0, family Local/Wild.
- X11: full read/write loops, setup reply no longer overflows the old 4 KiB frame (frame is now 64 KiB), protocol-error check after 150 ms poll.
- Known gaps: X11 path still opens a blank window (bars are only drawn on Wayland); display :0 and /run/user/<uid>/wayland-0 are still hardcoded; Xauthority hostname is not compared.

## Dynamic bar-layout refinement (2026-12-05)
- Replaced the three hard-coded bar draw blocks with a data-driven loop over up to 32 values.
- Bars are distributed across a 360 px plotting width with 20 px side margins and 8 px gaps, so the final bar no longer runs off the 400 px framebuffer.
- Heights scale proportionally against the largest positive value (maximum 180 px); zero/negative values render as zero-height bars, and empty/all-nonpositive lists remain a blank plot.
- Framebuffer indexing remains bounded to the 400x200 buffer for the supported 32-bar limit.
- **Build verification:** the Fedora source build and full codegen suite passed as reported above.

## Tag removal, Phase 1: static type inference (2026-12-12)
- New `src/typeck.asm`: whole-program fixpoint inference, no annotations. Fills new `ASTNode.ty`; `--dump-types` prints it. Analysis only, codegen untouched.
- input() resolves from its uses (numeric op -> int/float); unresolved defaults to str. Params called with 2+ concrete types become `poly` (Phase 2 monomorphizes).
- Conflicts are reported, not yet fatal. Known gaps: consts, list/dict element types, struct fields are `unknown`.

- Verification: codegen suite unchanged vs baseline (157 pass; ARM64 cases fail here only because qemu-aarch64 is absent), `tests/typeck/run_tests.sh` 3/3, no crashes across 277 .cap files.

## Tag removal, Phase 2: monomorphization (2026-12-12)
- New `src/mono.asm`: a function whose parameter meets different concrete types is cloned per argument signature (`add` -> `add__ii`, `add__ff`), call sites are renamed, inference re-runs to a fixpoint, and the poly original is dropped. Runs on every compile; `--dump-types` shows the post-mono result.
- Verification: codegen suite unchanged (157 pass; ARM64 failures are the missing qemu here), typeck goldens 4/4 (params are now recollected each pass, so transient types cannot cause spurious poly), no crashes over 280 .cap files.
- Pre-existing, not caused by this work: `print(add(1.5, 2.5))` prints the raw float bits as an integer in the original compiler too (tag lost across the call return). Phase 3 removes tags, which fixes this class by construction.

## input()+input() semantics (decided 2026-12-12)
- Two unresolved inputs added together: numerics add, strings concatenate, mixed numeric+string is a runtime `type error`. Only the user's runtime data can pick, so such values get the single residual tagged type `dyn` (TY_DYN). Every other value stays untagged. Phase 3 codegen implements `dyn` ops; until then codegen is unchanged.
- Statically known int/str mixes are compile-time `type error` (reported as CONFLICT; becomes fatal in Phase 3).

## Tag removal, Phase 3a: inferred-int tag elision, x86-64 (2026-12-12)
- `x86_static_int` now trusts `ASTNode.ty == TY_INT` from typeck, so int/float tag dispatch is dropped for any int-typed operand, including function parameters and call results (the old per-function heuristic could not see those). Programs that call input() keep the old path so non-numeric input still traps.
- Verification: codegen suite unchanged (157 pass; ARM64 not runnable here), typeck goldens 5/5.
- Benchmark (300M-iteration loop calling an int function): original 2.26 s, now 1.45 s, gcc -O2 0.144 s. Remaining gap: tags are still produced/stored, values pass through the stack, and there is no register allocation. Next: untagged variable slots and calls, typed `input()` parse stubs, then `dyn` and the compile-time `type error`.

## Phase 3b: constant tag for inferred-int identifiers (2026-12-12)
- x86-64 `.e_ident`: for `ty == TY_INT` (and no input() in the program) the tag reload from the stack is replaced by `mov edx, 1`. Slots still store tags, so every other reader is unaffected.
- Verification: codegen suite unchanged (157 pass), typeck goldens 5/5. Benchmark 1.45 s -> 1.36 s (original 2.26 s, gcc -O2 0.144 s).
- Finding: removing tag traffic inside the existing stack-machine emitter has hit diminishing returns; the remaining ~9x gap is push/pop traffic, stack-passed arguments and no register allocation. Recommended next step: a separate "typed fast tier" that compiles fully-inferred int/float functions with register arguments and a linear-scan allocator, leaving the tagged emitter only for `dyn` and unresolved code.

## Phase 3c: typed fast tier, x86-64 hosted (2026-12-13)
- New `src/codegen/fast_x86.asm`. Functions the inference proves are pure int (add/sub/mul/and/or/xor, comparisons, unary minus, if/elif/else, while, return, print, calls to earlier fast functions; <=4 params and <=4 locals; no input()) compile to untagged register code: locals in r12-r15 (only the used ones saved), expression temps in r8-r11, args in rdi/rsi/rdx/rcx, compare+branch fused. Same ABI as the tagged tier (rdx=1 on return), so tiers interoperate. Everything else falls back unchanged.
- Type pass now runs in compile_program AFTER desugaring (desugared nodes had no types).
- Benchmark (300M-iteration int loop): original 2.26 s, 3b 1.36 s, fast tier ~0.79 s, gcc -O2 0.144 s.
- Verification: codegen suite unchanged (157 pass; ARM64 not runnable here), typeck goldens 5/5, fuzz (tests/fuzz) ~500 random programs with no unexplained mismatch.
- Not done: in-place `x = x + n`, literal stores, `/` `%` `for` `break` `and/or/not`, floats, dyn + `type error` codegen, ARM64.
- Original-compiler bugs found: assignment to an outer variable inside `else:` is ignored; a nested if/else inside `else:` can be skipped; print(float call result) prints raw bits.

## Phase 3d: speed work on the fast tier (2026-12-13)
- In-place updates (`x = x + n`, `x = x - y`, ... on the register), direct literal stores, and inlining of tiny pure functions: a callee whose body is `return <expr of its params>` is expanded at call sites whose arguments are plain variables/literals (no call, no side effects). Name collisions between caller variables and callee params are handled by substitution.
- Benchmark (300M-iteration int loop): original 2.26 s, 3b 1.36 s, 3c 0.79 s, 3d 0.21 s, gcc -O2 0.144 s.
- Verification: codegen suite unchanged (157 pass), typeck goldens 5/5, fuzz generators gen/gen3/gen4/gen6 (gen6 stresses inlining with colliding names): no mismatches in ~600 further programs.
- Remaining gap vs gcc: no loop-invariant/strength reduction, `cmp` still goes through rax for non-trivial operands, loop head compare/jump layout.

## Memory-safety strictness (2026-12-13)
Adversarial audit of the borrow/ownership checker (src/codegen/memsafe.asm), then fixes:
- Exact branch merge: states from both paths of an if/else are joined (new MAYBE state) instead of keeping only the then-branch end state. A pointer freed on one path only is now an error on later use, free, move, or at function end.
- Cross-function ownership summaries (memsafe_prepare_program): callee takes-ownership vs borrows per parameter, least fixpoint, handles chains and recursion. Borrowing callees no longer swallow ownership (leaks through helper functions are caught); callees that free/move a parameter are analysed as owners (double free / use after free inside them are caught); inconsistent ownership across a callee's return paths is an error; `q = make()` is tracked like alloc.
- Returning a freed/maybe-freed pointer is an error; tracking-table overflow (>32 pointers) is now an error instead of silent loss of tracking.
- Verification: tests/memsafe/corpus (43 programs, 0 misses), tests/memsafe/model (two model-based fuzzers with an independent Python ownership model: ~1000 random programs, 0 false alarms, 0 missed bugs after the fixes), codegen suite unchanged (157 pass), all 173 existing .cap files produce identical memory diagnostics.
- Known gaps: `p = 0; p.field` (null literal deref) is not flagged; pointers stored in lists/structs/globals and pointer-arithmetic aliases are not followed; p[i] on raw alloc memory has no static bounds check (raw blocks are accessed via asm/struct only).

## Memory-safety gaps closed (2026-12-13, part 2)
- Null literal: `p = 0` on a variable that also gets alloc() results is tracked as known-null (deref/pass is an error, free(p) is a no-op); null paths own nothing at branch joins.
- Container stores: `[p, ...]`, `S{f: p}` and `s.f = p` move p into the container.
- Arithmetic aliases: `q = p + k` is a borrow of p's block (use after free/move of p is an error); `free(q)` is an error.
- Verification: corpus 54 programs/0 misses; model fuzzers (now with null stores and container moves) ~1000 more programs, 0 false alarms / 0 misses; codegen suite unchanged (157 pass). The fuzz model itself was wrong once (it ignored the leak on an alloc-failure return); the checker was right.
- Remaining gaps: pointers in globals, and tracking through container elements after the store.

## Phase 3e: fast-tier language coverage (2026-12-13)
- Fast tier now also compiles: `/` and `%` (truncating; division-by-zero and INT_MIN/-1 traps shared with the tagged tier; power-of-two literal divisors use shifts), `<<` `>>` (count masked to 6 bits like the tagged tier, immediate form for literal counts), `~`, the `?:` ternary, `for v in range(stop | start,stop | start,stop,step)` (literal step, the variable is the live register and ends at the first failing value, `stop` evaluated once), `loop:` and `break`. (The language has no and/or/not; the checker accepts them harmlessly.)
- Bugs found and fixed on the way: `~x` was typed bool by the inference (spurious polymorphism); monomorphization dropped an original poly function that was still called (dangling call resolved to main and crashed); unary minus on the INT64_MIN literal.
- Verification: codegen suite unchanged (157 pass), typeck goldens 5/5, tests/fuzz/run7.sh (dual CAP + 64-bit Python emission) ~260 programs agreeing, earlier fuzzers re-run clean.
- Benchmarks: 600k collatz (loops, %, /, ?:): original 0.74 s -> 0.215 s, gcc -O2 0.111 s. int loop with calls: 0.21 s vs 0.144 s.
- Not yet in the fast tier: floats, strings, lists, structs, input().

## --fix-memory (2026-12-13)
- `capc --fix-memory file.cap` repairs pure leaks by inserting `free(p)` (before a return, at the end of the allocating block, or before an overwrite) and prints one `note:` per fix; all other memory errors remain errors. The patched AST is re-checked with fixing off before code generation, so only programs the checker accepts are compiled. Source files are never edited.
- New check: lending a borrow (`&p`) to a function whose parameter is freed/moved by the callee is an error.
- Verification: tests/memsafe/corpus/run_fix.sh (31 programs: 10 leak cases fixed and run, 21 bug cases still rejected), model property tests tests/memsafe/model/runfix.sh and runfix2.sh (~600 random programs: never compiled a buggy program, never altered a clean one, no crash in a patched program), codegen suite unchanged (157 pass).
- Limits: a leak inside a branch whose block ends in `return` or `break`, maybe-freed leaks, and a returned expression that uses the pointer are reported, not patched.

## f-string print: memory and speed (2026-12-13, from To_Do.txt findings)
- Finding: every f-string allocated a 4096-byte mmap buffer that was never freed (about 4 KB RSS and one mmap syscall per print; ~1 GB in a few seconds).
- Fix: `print(f"...")` whose parts all have a statically bounded width (int/bool/float typed, no calls) now formats into a stack buffer sized from the bound (no syscall, no leak, nothing to free). Unbounded f-strings (string/list/dict/unknown parts, or calls) still use the heap buffer but it is now freed right after printing.
- Measured here with `timeout 5 ./x | wc -l` on `print(f"HI {i}")`: C snprintf+write 11.8M lines, old CAP 0.98M (peak RSS > 1 GB, OOM-killed), new CAP 5-8M (peak RSS ~40 KB).
- Open: unbounded f-strings still pay mmap+munmap per print (~260K lines/s). Plan (unfinished, reverted): a one-entry buffer cache stored in the RWX code image (reserve 8 bytes after the entry stub, take/put sequences with absolute-address mov, hosted x86-64 only). Also not yet done: f-strings assigned to variables or passed on still leak (no string ownership model).
- Verification: codegen suite unchanged (157 pass), tests/fstring/run.sh (random f-strings, 58 programs, 0 differences), large list f-strings (up to 6000 elements) still print.
