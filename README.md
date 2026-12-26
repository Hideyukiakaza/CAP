<p align="center"><img src="docs/logo.png" alt="CAP logo" width="180"></p>

# CAP Programming Language (v0.1.4)

CAP is a compiled systems programming language featuring Python-like syntax, dynamic runtime type tagging, and direct machine code emission into ELF executables without intermediate compiler passes or LLVM. It aims for fast compilation and predictable native binaries; it does not claim C-level execution speed (see [Known Limitations](#10-known-limitations-and-roadmap)).

## Table of Contents
- [1. Vision and Goals](#1-vision-and-goals)
- [2. Quick Example](#2-quick-example)
- [Current Speed](#current-speed)
- [3. Installation](#3-installation)
- [4. Using the Compiler](#4-using-the-compiler)
- [5. Language Reference Summary](#5-language-reference-summary)
- [6. Differences from Python](#6-differences-from-python)
- [7. Freestanding and Kernel Mode](#7-freestanding-and-kernel-mode)
- [8. Error Reference](#8-error-reference)
- [9. Platform Support](#9-platform-support)
- [10. Known Limitations and Roadmap](#10-known-limitations-and-roadmap)
- [11. Project Layout and Building](#11-project-layout-and-building)

### Chart Example

Source file (`docs/examples/15_chart.cap`):
```cap
bars([1, 3, 2, 5, 4])
```

This opens a 400x200 window showing five vertical bars corresponding to the list values. On a machine without an active X11 display, the program outputs `RuntimeError: cannot open display` and exits with status 101.

---


## 1. Vision and Goals

**Project Vision:** Combine readable, white-space sensitive syntax with direct bare-metal hardware control, fast native compilation, and embedded assembly support.

**Project Goals (Not Claims):**
- *Goal:* Achieve high compiler throughput by emitting direct machine code without heavy middle-end IR optimization passes.
- *Non-goal (today):* Matching C or Rust execution speed. Values carry a runtime type tag, so arithmetic and comparisons pay for tag checks that statically typed languages erase at compile time.
- *Goal:* Provide seamless inline assembly (`asm:`) with zero compiler frame overhead for OS kernels and drivers.
- *Goal:* Keep the core toolchain self-contained in pure NASM x86-64 assembly without external C runtime dependencies.

**Current Status:** Release `v0.1.4` (Alpha) targeting Linux x86-64 hosts.

---

## 2. Quick Example

Small hosted scripts need no `main` wrapper; CAP is not a Python subset.

Source file (`docs/examples/01_hello.cap`):
```cap
print("Hello, CAP v0.1.4!")
```

Compile and run:
```bash
./capc -o hello docs/examples/01_hello.cap
./hello
```

Actual output:
```
Hello, CAP v0.1.4!
```

*Note:* `fn main():` still works for hosted targets, and is strictly required for freestanding targets (`--freestanding`) and `naked fn main():`.

---

## Current Speed

Measured December 2026 on an Intel Core i3-6100T (3.20 GHz), Cutefish 1.0, Linux 6.12 x86-64. Lower is better; expect different figures on your machine.

| Benchmark | What it does | CAP | C | Rust |
|---|---|---|---|---|
| fib | recursive `fib(35)` | 38 ms | 26 ms | 28 ms |
| print | 2 million formatted lines to a file | 2725 ms | 2680 ms | 2735 ms |
| array | 160 million reads of a constant array | 94 ms | 70 ms | 268 ms |
| loop | 300 million additions with `%` | 472 ms | 361 ms | 401 ms |
| struct | 3 million struct creations | 4 ms | 3 ms | 6 ms |
| float | 10 million float additions | 36 ms | 13 ms | 13 ms |

The array result applies to never-modified integer arrays in short constant loops; other code may run slower. Reproduce with `make && python3 bench/run.py` (needs `gcc` and `rustc`).

## 3. Installation

Linux x86-64, one line:

```bash
curl -fsSL https://raw.githubusercontent.com/Hideyukiakaza/CAP/main/install.sh | sh
```

Needs `git`, `make`, `nasm` and `ld`. Installs to `~/.cap` and links `capc` into `~/.local/bin`.

Detailed guide in [docs/GUIDE.md](docs/GUIDE.md).

### Prerequisites (Ubuntu 24.04 LTS)
```bash
sudo apt update && sudo apt install -y nasm binutils make qemu-system-x86 qemu-user
```

### Build from Source
```bash
git clone https://github.com/Hideyukiakaza/cap.git
cd cap
make clean && make
./capc --version
```

---

## 4. Using the Compiler

Command-line syntax:
```
capc [-a] [--freestanding|-k] [--boot-thin] [--no-boot-stub] [-o <outfile>] [--dump-ast] [--dump-tokens] [-v|--version] <filename.cap>
```

### Command-Line Flags
- `-o <outfile>`: Specify output binary filename (defaults to input basename without `.cap`).
- `-a`: Select ARM64 hosted target architecture (`qemu-aarch64` runner).
- `--freestanding` or `-k`: Select freestanding bare-metal target (Multiboot2 x86-64 image loaded at `0x100000`).
- `--boot-thin`: Select thin Multiboot1/2 handoff header (512 bytes) without built-in serial or IDT exception stubs (requires `--freestanding` or `-k`).
- `--no-boot-stub`: Emit bare ELF64 executable with `e_entry` pointing directly at `main()`.
- `--dump-ast`: Print AST node hierarchy and exit.
- `--dump-tokens`: Print lexer token stream debug output and exit.
- `-v` or `--version`: Print `capc 0.1.4` and exit 0.

### Reserved Exit Codes
- `0`: Successful compilation or CLI flag execution.
- `1`: Compile-time error (LexerError, SyntaxError, NameError, TypeError) or CLI usage error.
- `101`: Runtime trap (division by zero, integer overflow, type mismatch).

---

## 5. Language Reference Summary

Full specification available in [docs/LANGUAGE.md](docs/LANGUAGE.md).

### Top-Level Scripts & Implicit Main
Small hosted scripts do not require a `fn main():` wrapper. Top-level statements run sequentially. Functions and structs declared at top level are not executed directly and can be called from top-level code.

### Implicit Return 0
Hosted functions and top-level scripts that fall off the end automatically return `0`.

### Functions and Parameters
```cap
fn add(a, b):
    return a + b

x = 10
y = 20
sum = add(x, y)
print(f"Sum: {sum}")
```

### Structs
Struct parameter declarations require explicit type annotations:
```cap
struct Point:
    x: int
    y: int

p = Point{x: 5, y: 12}
print(f"Point x={p.x}, y={p.y}")
```

### Loops and Control Flow
### Ternary Conditional Expressions
CAP uses C-style `cond ? true_expr : false_expr` ternary operators:

```cap
fn classify(n):
    return n == 0 ? "zero" : (n % 2 == 0 ? "even" : "odd")

fn main():
    print(classify(0))
    print(classify(4))
    print(classify(7))
```

### F-Strings
F-strings `f"..."` support general sub-expression evaluation inside `{...}`. Escaped braces `{{` and `}}` output literal `{` and `}`.

```cap
x = 10
if x > 5:
    print("Greater than 5")
else:
    print("Less or equal")

for i in 3:
    print(f"Count {i}")

for i in range(2, 6, 2):
    print(f"Step {i}")

n = 3
while (n > 0):
    print(f"While {n}")
    n = n - 1

loop:
    print("once")
    break
```

`for i in count:` is shorthand for `for i in range(count):`. `break` exits the enclosing `loop`, `while`, or `for` loop. Ternary conditional expressions `cond ? a : b` and f-string sub-expressions inside `{...}` are supported.

### Comments
Line comments begin with `/*/` and run to the end of the line:
```cap
/*/ Full-line comment
x = 5 /*/ Trailing comment
msg = "# Not a comment"
print(f"Value: {x}") /*/ Comment in indented block
print(msg)
```

---

## 6. Differences from Python

While CAP uses Python-style whitespace indentation and syntax:
1. **Top-Level Variables:** Top-level variables are not visible inside functions (pass them as parameters).
2. **No Globals:** There are no `global` or `nonlocal` keywords.
3. **Struct Parameter Annotations:** Parameters accepting structs require explicit type annotations (e.g. `p: Point`), whereas scalar parameters are unannotated.
4. **Freestanding Entry:** Freestanding targets (`--freestanding`) require an explicit `fn main():` or `naked fn main():`.
5. **Comment Syntax:** Line comments begin with `/*/` rather than `#`.
6. **Arithmetic Semantics:** `/` truncates toward zero, `%` takes the dividend's sign, and mixing an int with a float produces a `RuntimeError: type mismatch in arithmetic operation` trap.
7. **Data Structures & Types:** CAP is a compiled systems language without garbage collection or integers exceeding 64 bits.

---

## 7. Freestanding and Kernel Mode

Freestanding mode generates raw bare-metal images bootable under QEMU system emulation (requires explicit `main`):

```cap
fn main():
    asm:
        mov dx, 0x3F8
        mov al, 0x48
        out dx, al
    return 0
```

Compile and boot in QEMU:
```bash
./capc --freestanding -o kernel.bin docs/examples/08_freestanding.cap
qemu-system-x86_64 -kernel kernel.bin -serial stdio -display none -no-reboot
```

### Exception Printer Format
When an unhandled exception occurs in standard freestanding mode, the kernel printer emits serial log lines over port `0x3F8`:
```
EXCEPTION: vector=0 err=0x0000000000000000 rip=0x0000000000100D64
```

---

## 8. Error Reference

Complete diagnostic rules in [spec/errors.md](spec/errors.md).

| Error Class | Format | Cause |
|---|---|---|
| `LexerError` | `LexerError: malformed numeric literal '<spelling>' (line <L>)` | Bad digit or `_` placement |
| `LexerError` | `LexerError: integer literal '<spelling>' out of range (line <L>)` | Decimal literal > `9223372036854775807` |
| `LexerError` | `LexerError: hex literal '<spelling>' exceeds 64 bits (line <L>)` | Hex token > 16 digits |
| `SyntaxError` | `SyntaxError: <description> (line <L>)` | Grammar/indentation rule violation |
| `NameError` | `NameError: undefined name '<var>' (line <L>)` | Reference before definition |
| `TypeError` | `TypeError: struct '<name>' has no field '<field>' (line <L>)` | Invalid field access |

---

## 9. Platform Support

Detailed instructions in [docs/PLATFORMS.md](docs/PLATFORMS.md).

| Host Platform | Support Status | Method |
|---|---|---|
| Linux x86-64 (Ubuntu 24.04+) | Supported | Native |
| Windows 10/11 x86-64 | Untested | via WSL2 / Docker |
| macOS (Intel / Apple Silicon) | Untested | via Docker (`--platform linux/amd64`) |

---

## 10. Known Limitations and Roadmap

### Known Limitations
1. **Flow-Insensitive Variable Check:** Variable definition analysis is flow-insensitive; assigning a variable inside a conditional branch marks it as defined across the whole function body.
2. **QEMU RIP Report on Non-Canonical `ret`:** QEMU's x86_64 CPU model records the target non-canonical address on the `#GP` stack frame upon `ret` to non-canonical space; real hardware behavior is unverified and not guaranteed.
3. **Freestanding Mode Restricted Builtins:** `print`, `input`, `alloc`, and `free` produce compile-time errors in freestanding mode.
4. **Dynamic Type Tagging Costs Runtime Speed:** Every value is a (payload, tag) pair, and operators check tags at run time (for example, mixed int/float arithmetic traps with `RuntimeError: type mismatch in arithmetic operation`). CAP has no JIT (as in V8 or PyPy) and no whole-program type erasure (as in Rust or C++), so it cannot consistently match C-level speed. Expect overhead on arithmetic-heavy and tight-loop code; Python-like syntax with C-like speed is not a current goal.
5. **Minimal Optimizer:** Machine code is emitted directly from the AST, with a few small exceptions on top of the constant folding below: statements after `return`/`break` in the same block are not emitted (both backends); on x86-64, a binary operator whose right operand is a numeric literal or identifier keeps the left operand in `rcx`/`r8` instead of a stack push/pop round trip; and on x86-64, operators whose operands are both provably `int` (literals and expressions built from them) skip the run-time tag dispatch. The parser also folds integer-literal arithmetic (`+ - * / %` on plain decimal literals with non-negative, in-range results) into a single literal, so `2 + 3 * 4` costs nothing at run time. Division by zero and out-of-range results are deliberately left to the runtime. CAP does not perform auto-vectorization, global register allocation, or general dead-code elimination, which mature backends such as LLVM or GCC provide. Avoiding LLVM and any comparable backend is a deliberate design decision from the first version of CAP, so these gaps are accepted trade-offs and not bugs.

### Memory-Safety Diagnostics
CAP statically enforces Rust-style ownership for `alloc()` pointers (moves, shared `&p` and mutable `&mut p` borrows that end at their last use, no moving or freeing while borrowed, no returning a borrow of a local) and rejects unchecked `alloc()` results, use after free, double free, leaks (function end, early return, loop iteration, overwritten pointer), `alloc(0)`, and `asm:` memory operands that provably address the null page (below `0x1000`), each with a hint. The analysis is intraprocedural and conservative; it covers `alloc()` pointers only (not stack values, struct fields or what callees do with parameters), so it is a lint-level safety net, not a proof of memory safety and not equivalent to Rust's borrow checker. Freestanding mode has no `alloc`/`free`, so there only the `asm:` check applies. See [docs/LANGUAGE.md](docs/LANGUAGE.md).

### Roadmap (Unpromised Project Directions)
- Self-contained optimizations that keep the no-LLVM, direct-emission design: eliding tag checks for local variables whose type is provably `int` (needs a per-function assignment analysis or optional type annotations), the same push/pop peephole and tag elision for the ARM64 backend, and a broader peephole pass.
- A simple linear-scan register allocator in the native emitter, kept separate from any external backend.
- Native macOS and Windows executable backends.
- Direct AArch64 host compiler binary.
- Floating-point arithmetic and full standard library.

---

## 11. Project Layout and Building

### Directory Structure
- `src/`: NASM compiler source files.
- `spec/`: Core language specifications and error documentation.
- `docs/`: User guides, platform matrix, portability notes, and verified examples.
- `tests/`: Frontend, codegen, freestanding, doc, and CLI test runners.

### Running Test Suites
```bash
./tests/frontend/run_tests.sh
./tests/codegen/run_tests.sh
./tests/freestanding/run_tests.sh
./tests/docs/run_tests.sh
./tests/cli/run_tests.sh
```

### License
Licensed under the [Apache License, Version 2.0](LICENSE).
Copyright 2026 Devadath A A (aka Hideyukiakaza).
Used Google's Jules AI(autonomous agent) to add features but the core/foundation was handwritten by me and as you all know 
Jules have been discontinued so all the current work is solely done by me.

## Unreleased

- `free(0)` is a null-pointer no-op.
- `%` (modulo) on ARM64 and x86-64 preserves dividend sign and returns tag 1 (INT).
- File operations via builtin `write(path, body)`.
