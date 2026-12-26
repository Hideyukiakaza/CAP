# CAP Error Types and Exit Codes

CAP compiler errors and runtime traps are strictly categorized into two exit code groups:

## Exit Code 1: Compile-Time Errors

Compile-time errors occur during tokenization, parsing, or semantic analysis/codegen before machine code execution. All compile-time errors print a diagnostic message to `stderr` and terminate compilation immediately with exit code `1`.

| Error Class | Error Message Format | Cause |
| :--- | :--- | :--- |
| `LexerError` | `LexerError: unexpected character '<char>' (line <L>)` | Unrecognized token character (e.g., `@`). |
| `LexerError` | `LexerError: malformed numeric literal '<spelling>' (line <L>)` | Invalid characters or bad `_` placement in numeric tokens (e.g. `10abc`, `0xG`, `0b102`, `1_`, `1__0`). |
| `LexerError` | `LexerError: integer literal '<spelling>' out of range (line <L>)` | Decimal integer literal exceeds maximum permitted bounds (`> 9223372036854775807`, or `9223372036854775808` un-negated). |
| `LexerError` | `LexerError: hex literal '<spelling>' exceeds 64 bits (line <L>)` | Hexadecimal literal exceeds 64 bits (more than 16 hex digits). |
| `LexerError` | `LexerError: binary literal '<spelling>' exceeds 64 bits (line <L>)` | Binary literal exceeds 64 bits (more than 64 binary digits). |
| `SyntaxError` | `SyntaxError: <description> (line <L>)` | Indentation, grammar, or naked function rule violations. |
| `SyntaxError` | `SyntaxError: freestanding targets require 'fn main()' or 'naked fn main()' (line 1)` | Compiling for freestanding mode without an explicit `fn main` or `naked fn main` declaration. |
| `SyntaxError` | `SyntaxError: top-level statements cannot be mixed with 'fn main()' (line <L>)` | Mixing executable top-level statements with an explicit `fn main()` declaration. |
| `SyntaxError` | `SyntaxError: 'break' outside loop (line <L>)` | Using a `break` statement outside an enclosing `loop`, `while`, or `for` loop. |
| `SyntaxError` | `SyntaxError: unexpected ':' in f-string expression (line <L>)` | Stray `:` token at depth 0 inside an f-string expression span `{...}`. |
| `SyntaxError` | `SyntaxError: unterminated f-string expression (line <L>)` | Unclosed f-string expression span `{...}` before string termination. |
| `SyntaxError` | `SyntaxError: expected ':' in conditional expression (line <L>)` | Missing `:` in ternary conditional expression `cond ? a : b`. |
| `SyntaxError` | `SyntaxError: CAP uses 'cond ? a : b' for conditional expressions (line <L>)` | Attempting Python-style `a if c else b` expression context. |
| `NameError` | `NameError: undefined name '<var_name>' (line <L>)` | Variable referenced before assignment or definition in function scope (textual order). Includes hint `top-level variables are not visible inside functions; pass '<var_name>' as a parameter` if the name exists at top level. |
| `NameError` | `NameError: undefined function '<fn_name>' (line <L>)` | Function called without being declared or builtin. |
| `NameError` | `NameError: main function not found` | Source file lacks a top-level `main` function declaration in decls-only hosted mode. |
| `TypeError` | `TypeError: cannot access field '<field>': '<var>' is not a struct (line <L>)` | Field access on a non-struct type or scalar literal (e.g. `10.x`). Includes hint for unannotated struct parameters (`struct parameters need an annotation, e.g. p: Point`). |
| `TypeError` | `TypeError: struct '<struct>' has no field '<field>' (line <L>)` | Accessing a field that does not exist on the target struct. |
| `MemoryError` | `MemoryError: '<var>' may be null: alloc() can fail, and its result is used before being checked (line <L>)` | Dereferencing or passing an `alloc()` result before comparing it with `0`. |
| `MemoryError` | `MemoryError: '<var>' is used after it was freed (line <L>)` / `is freed twice` | Use after `free`, or double `free` (a `defer free(p)` counts as the free). |
| `MemoryError` | `MemoryError: '<var>' is allocated here but never freed (line <L>)` | Leak at function end or early `return`; also `allocated inside a loop but not freed in the same iteration` and `overwritten before its allocation was freed`. |
| `MemoryError` | `MemoryError: alloc() size must be greater than 0 (line <L>)` | `alloc(0)`. |
| `MemoryError` | `MemoryError: '<var>' was moved earlier and can no longer be used (line <L>)` | Using a pointer after `q = p` or after passing it by value. Also `cannot be moved: a deferred free() still owns it`. |
| `MemoryError` | `MemoryError: '<var>' cannot be moved or freed while a borrow of it is still in use (line <L>)` | `free(p)`, a move, or `return p` while a `&p`/`&mut p` borrow is used later. |
| `MemoryError` | `MemoryError: '<var>' cannot be mutably borrowed while another borrow of it is in use (line <L>)` | `&mut p` together with another live borrow (or in the same call as another use of `p`); also `cannot be borrowed while it is mutably borrowed` and `cannot be used while it is mutably borrowed`. |
| `MemoryError` | `MemoryError: cannot return a borrow of a local pointer (line <L>)` | `return &p` or returning a variable that holds a borrow. |
| `MemoryError` | `MemoryError: '<var>' is moved or freed inside a loop but allocated outside it (line <L>)` | Move or free in a loop body without a closing `break`/`return`. |
| `MemoryError` | `MemoryError: asm block accesses the null page (address below 0x1000) (line <L>)` | A memory operand in an `asm:` block provably addresses below `0x1000`. |

## CLI Errors

Command-line and driver usage errors produce `Error: <description>` output on `stderr` and exit with code `1`. These are environment/invocation errors rather than language compile diagnostics:

- `Error: Could not open source file` — The specified input file path could not be opened.
- `Error: Could not read source file` — The source file could not be read into memory.
- `Error: -o flag requires an output filename argument` — `-o` option provided without a trailing output path.
- `Error: --boot-thin requires --freestanding or -k` — `--boot-thin` flag specified without enabling freestanding target mode.
- `Error: Could not open output file for writing` — The target output ELF binary could not be opened or created for writing.

## Exit Code 101: Runtime Traps

Runtime traps occur during program execution. The runtime stub writes an error string to `stderr` and exits immediately with code `101`.

| Runtime Trap | Error Message |
| :--- | :--- |
| Division by zero | `RuntimeError: division by zero` |
| Signed 64-bit integer overflow | `RuntimeError: integer overflow` |
| Arithmetic type mismatch | `RuntimeError: type mismatch` |

## Integer Literal Range Rules & Asymmetry

- **Hexadecimal (`0x`/`0X`) and Binary (`0b`/`0B`):**
  - Treated as 64-bit raw bit patterns wrapping in two's complement.
  - Up to 16 hex digits or 64 binary digits are allowed (`0xFFFFFFFFFFFFFFFF` = `-1`, `0x8000000000000000` = `INT64_MIN`).
  - Literals exceeding 64 bits produce a compile-time `LexerError: hex literal '<spelling>' exceeds 64 bits (line <L>)` or `LexerError: binary literal '<spelling>' exceeds 64 bits (line <L>)`.

- **Decimal Literals:**
  - Represent signed magnitudes from `0` to `9223372036854775807` (`2^63 - 1`).
  - The exact magnitude `9223372036854775808` is permitted **only as the direct operand of unary minus** (`-9223372036854775808` -> `INT64_MIN`).
  - An un-negated decimal literal > `9223372036854775807` produces a compile-time `LexerError: integer literal '<spelling>' out of range (line <L>)`.
