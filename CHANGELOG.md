# CHANGELOG

## [Unreleased]

- x86-64: integer `/` (hosted and freestanding) and freestanding `%` now set the INT tag after `idiv`; the remainder was left in `rdx`, so e.g. `17 / 5` printed `0.0` (remainder 2 = FLOAT tag) and `-17 / 5` only looked right by luck. ARM64 was already correct (`sdiv` doesn't touch `x1`). Test 145_div_result_tag.
- ARM64: fixed unary minus. Negated float literals (`-1.5`) no longer fail with a bogus "integer literal out of range" error; negated integer literals above 65535 are no longer truncated (`-70000` used to print `-4464`); and negating a float variable now flips the sign bit instead of negating its bit pattern. ARM64 `INT_MIN / -1` now traps with `integer overflow` like x86-64 (test 15_div_overflow's ARM golden recorded the old silent wrap). Test 144_negative_numbers; 142_float_cmp now uses `-1.5` directly.
- Compiler: float comparisons (`== != < > <= >=`) are implemented on x86-64 (`ucomisd`, NaN-aware) and ARM64 (`fcmp`); they previously returned the left operand. Test 142_float_cmp.
- Runtime: booleans print as `True`/`False` inside lists and dictionaries (x86-64 stubs and ARM64 stub trampolines; the ARM64 `format_value` blob gained a prelude and its recursive calls were retargeted). The x86-64 print stub call-site offsets are now derived from labels instead of hard-coded constants. Test 143_bool_collections.
- Compiler: `<=` and `>=` are now real operators on x86-64 and ARM64; they previously fell back to `<` and `>`, so `3 <= 3` was `False`. Test 141_le_ge.
- Runtime: a real BOOL tag (6) for `True`/`False` and comparison results; `print` and f-strings show `True`/`False`, arithmetic treats booleans as integers (x86-64 and ARM64). Also implemented `!=` on ARM64, which previously returned the right operand. Goldens for tests 32, 110 and 139 changed accordingly; test 140_bool_type.
- Language: `True` / `False` keywords (lowercase `true` / `false` also accepted) that evaluate to the integers `1` and `0`; usable in any expression, e.g. `while True:`. Test 139_bool_keywords and docs example 18. Breaking: these four names can no longer be identifiers.

- Compiler: per-function int inference for tag-check elision (x86-64): a local is int-only when every assignment is provably INT, it is not a parameter, its address is never taken and the function has no `asm:` block. Tests 137-138.
- Compiler: the code buffer is now bounds-checked (clean `CompileError` instead of a crash) and reserves 64 MB of virtual memory; the heap allocator reports `out of memory` when `brk` fails. Previously about 1980 functions overflowed the fixed 1 MB buffer and crashed the compiler. CLI test `cli_large_program`.

- Compiler: ownership and borrow checking for `alloc()` pointers in `memsafe.asm`: moves (`q = p`, by-value call arguments), shared `&p` and mutable `&mut p` borrows with last-use lifetimes, conflict checks, no move/free while borrowed, no returning a borrow of a local, no move/free of an outer pointer inside a loop. Tests 122-136.
- Parser: `&mut p` is accepted as the mutable-borrow spelling of unary `&` (same code generation as `&p`).

- Compiler: new static memory-safety pass (`src/codegen/memsafe.asm`) with `MemoryError` diagnostics and hints: unchecked `alloc()` result, use after free, double free, leaks, `alloc(0)`, and null-page accesses in `asm:` blocks (works in `--freestanding`). Tests 112-120 (codegen) and 19-21 (freestanding).
- Lexer: fixed a bug where growing the token buffer past 1024 tokens clobbered `rcx` and silently truncated the token stream, so sources of roughly 27+ functions failed to compile; the growth copy now uses `rep movsb`. Test 121_many_tokens.
- Runtime: `alloc()` now yields an INT-tagged pointer, so `if p == 0:` works instead of trapping with a type mismatch (x86-64 and ARM64).
- Breaking: programs that leak or dereference unchecked `alloc()` results no longer compile; tests 16, 69 and docs example 07 were updated.

- Documentation: stated that CAP does not target C-level speed because of runtime type tagging, and listed the missing middle-end optimizations (vectorization, register allocation, general dead-code elimination) as known limitations of the deliberate no-LLVM design.
- Compiler: added constant folding of decimal integer literal arithmetic in the parser (`try_fold_binop`), shared by the x86-64 and ARM64 backends; tests 107_const_fold and 108_fold_div_zero.
- Compiler: dead-code elimination after `return`/`break` (x86-64 and ARM64); x86-64 peephole replacing push/pop with `mov rcx, rax; mov r8, rdx` when the right operand is a literal or identifier; x86-64 tag-check elision for operators with provably-int operands. Freestanding goldens updated: fault `rip` values shift by one byte because of the new code layout. Tests 109_dce, 110_peephole_tags, 111_peephole_mismatch.
- Documentation: added no-LLVM optimization ideas to the roadmap.

## [0.1.4] - 2026-12-26

- x86-64 fast tier: self-recursion inlining, constant integer arrays, floats (`+ - *`, printing), integer struct locals, faster constant division.
- One system call per printed f-string line.
- Added `install.sh` and `bench/`.
- Known issue: on the dynamic tier, reassigning a struct from its own fields reads the new struct.

## [0.1.3] - 2026-12-05

- Added recursive list, dictionary, and nested-collection formatting in f-strings for x86-64 and ARM64.
- Increased the f-string output buffer allocation from 256 to 4096 bytes.
- Added f-string literal escape decoding for `\\n`, `\\t`, `\\r`, `\\\\`, and `\\"`.
- Refined dynamic bar rendering and display backend protocol handling.
- Added collection-formatting regression coverage for both code-generation targets.


## [0.1.2] - 2026-10-04

### Added
- `window(width, height)` builtin function for X11 window creation.
- `write(path, body)` builtin function for file creation and overwriting.
- Post-increment `name++` statement desugaring.
- List literals `[e1, e2, ...]` and dictionary literals `{"k1": v1, ...}` with indexing, length, and runtime printing.
- Double-precision IEEE-754 floating-point arithmetic (`+`, `-`, `*`, `/`) and runtime formatting.
- `(line N)` error location tag formatting for ternary and f-string syntax errors.
- Bumped compiler version string to `capc 0.1.2`.

## [0.1.1] - 2026-10-03

### Added
- Hosted top-level statement desugaring (implicit `main` wrapper) for executable top-level scripts.
- Implicit return 0 for non-naked hosted functions.
- Shorthand count syntax for `for` loops (`for i in count:` / `for i in expr:` as shorthand for `range(expr)`).
- `break` statement support inside `for`, `while`, and `loop` constructs with semantic validation disallowing `break` outside loops.
- F-string expression span scanning inside `{...}` supporting nested string literals, parentheses, braces, and stray `:` error detection.
- C-Style ternary conditional operator `cond ? a : b` with right-associativity, lazy branch evaluation, string and integer truthiness checks, and result tag preservation.
- Differential test runner `tests/diff/run_diff.py` verifying x86-64 and ARM64 output equivalence.
- Bumped compiler version string to `capc 0.1.1`.

### Fixed
- Fixed arithmetic type check to apply to the left operand as well as the right operand on x86-64 and ARM64.
- Fixed `break` jump target resolution in nested loops and multiple `break` statements.
- Fixed x86-64 `.s_for` stack frame isolation to prevent register corruption during statement code generation.
- Fixed error message for freestanding mode missing `main` to `SyntaxError: freestanding targets require 'fn main()' or 'naked fn main()' (line 1)`.
- Standardized lexer unexpected character error message format to `LexerError: unexpected character '<char>' (line <L>)`.

### Notes
- Freestanding mode (`--freestanding`, `--boot-thin`, `--no-boot-stub`) continues to require an explicit `fn main` or `naked fn main`.

## [0.1.0] - 2026-09-29

Initial alpha release of CAP for Linux x86-64.

### Added
- Native x86-64 direct machine code emitter (`capc`) written in NASM assembly.
- Target architectures: Hosted Linux x86-64 (default), Hosted Linux ARM64 (`-a`), Freestanding bare-metal (`--freestanding` / `-k`), Thin boot freestanding (`--boot-thin`), and No-boot-stub ELF64 (`--no-boot-stub`).
- Lexer and parser supporting Python-style indentation, functions, variables, structs, control flow (`if`/`elif`/`else`, `while`, `loop`, `for` with `range`), `asm:` blocks, `alloc`/`defer`/`free`, f-strings, bitwise operators, and unary address-of function operator (`&fn`).
- Single-pass direct ELF64 executable generation without intermediate compiler infrastructure.
- Comprehensive test suites covering frontend parsing (36 tests), direct code generation & execution (76 tests), freestanding bare-metal booting under QEMU (19 tests), and CLI / documentation examples.

- Fixed: the arithmetic type check now applies to the left operand on x86-64 and ARM64
