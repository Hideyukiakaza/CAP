# CAP v0.1.1 Language Reference

This document describes the syntax and semantics of CAP v0.1.1.

## 1. Program Entry & Functions

Small hosted scripts need no `main` wrapper; CAP is not a Python subset. There are no lists, dicts, files, or integers past 64 bits.

### Hosted Mode Rules
- A file with no `fn main` runs its top-level statements.
- A `fn` or `struct` declaration at top level is not executed directly. Functions may be called before the line where they are declared.
- Falling off the end of a top-level script or function exits with code 0.
- A top-level `return n` sets the program exit code to `n`.
- A non-naked function that does not end in an explicit `return` returns 0.
- `defer` statements run once, in reverse order, before returning or falling off.
- `fn main():` still works. Mixing `fn main():` with a top-level statement that is not a `fn` or `struct` declaration produces `SyntaxError: top-level statements cannot be mixed with 'fn main()' (line N)`.
- A hosted file containing only declarations and no top-level statements produces `NameError: main function not found`.

### Freestanding Mode Rules
- Freestanding targets (`--freestanding`, `--boot-thin`, `--no-boot-stub`) require an explicit `fn main` or `naked fn main`. Implicit `main` does not apply.
- A `naked fn` emits raw body instructions without compiler frame prologues/epilogues and does not gain a synthesized `return`.

### Parameters & Scope
- Scalar parameters are unannotated.
- Struct parameters require explicit type annotations (e.g., `fn process(p: Point):`).
- A top-level variable is not visible inside a function. Referencing a top-level variable inside a function produces `NameError: undefined name 'x' (line N)` followed by the hint `top-level variables are not visible inside functions; pass 'x' as a parameter`.
- Referencing an undefined variable that exists nowhere produces a single-line `NameError: undefined name 'x' (line N)` without a hint.

```cap
fn add(a, b):
    return a + b

x = 10
y = 20
sum = add(x, y)
print(f"Sum: {sum}")
```

## 2. Variables and Assignment

- Variables are declared implicitly on first assignment: `x = 10`.
- Flow-insensitive variable checking rule: A variable assigned in any code branch is treated as defined across the function body.

## 3. Literals & Range Rules

- **Decimal Literals:** Signed magnitudes `0` to `9223372036854775807`. Magnitude `9223372036854775808` is valid only as direct operand of unary minus (`-9223372036854775808` = `INT64_MIN`). Larger values produce `LexerError: integer literal '<spelling>' out of range (line N)`.
- **Hexadecimal (`0x`/`0X`) & Binary (`0b`/`0B`):** 64-bit raw bit patterns wrapping in two's complement. Digit separators (`_`) are allowed between valid digits. Exceeding 64 bits produces `LexerError: hex literal ... exceeds 64 bits` / `LexerError: binary literal ... exceeds 64 bits`.

## 4. Operators & Precedence

Precedence (tightest to loosest):
1. Unary: `-`, `&` (address-of), `~` (bitwise NOT)
2. Multiplicative: `*`, `/`, `%`
3. Additive: `+`, `-`
4. Shifts: `<<`, `>>` (arithmetic right shift)
5. Bitwise AND: `&`
6. Bitwise XOR: `^`
7. Bitwise OR: `|`
8. Relational: `<`, `>`, `<=`, `>=`
9. Equality: `==`, `!=`
10. Ternary Conditional: `cond ? true_expr : false_expr` (right-associative)

### Arithmetic Differences from Python
- `/` performs integer division truncating toward zero.
- `%` (modulo) preserves the dividend's sign.
- Mixing an int and a float operand triggers `RuntimeError: type mismatch in arithmetic operation` (exit status 101).

## 5. Control Flow & Loops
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
### Charting
`bars(list)` opens a 400x200 window displaying vertical bars for integer values in `list`.

```cap
bars([1, 3, 2, 5, 4])
```

F-strings `f"..."` evaluate embedded sub-expressions inside `{...}`. Double braces `{{` and `}}` unescape to literal `{` and `}`.


- `for i in 10:` is shorthand for `for i in range(10):`. `i` takes values 0, 1, 2, 3, 4, 5, 6, 7, 8, 9. The stop value is exclusive. `for i in n:` and `for i in (n + 1):` use the same shorthand.
- `for i in range(...)` remains fully supported, including `range(stop)`, `range(start, stop)`, and `range(start, stop, step)`.
- `while (n > 0):` is equivalent to `while n > 0:`.
- `loop:` runs continuously until a `break` or `return` is executed. A `loop` without an exit strategy hangs indefinitely.
- `break` exits the enclosing `loop`, `while`, or `for` loop, and execution continues at the next statement after the loop.
- Using `break` outside an enclosing loop produces a compile-time `SyntaxError: 'break' outside loop (line N)`.
- `/*/` begins a comment that runs to the end of the line.

```cap
for i in 3:
    print(f"Count {i}")

for i in range(2, 6, 2):
    print(f"Step {i}")

n = 3
while (n > 0):
    print(f"While {n}")
    n = n - 1
```

```cap
loop:
    print("once")
    break

for i in 2:
    loop:
        print(f"Inner {i}")
        break
    print("Outer")
```

```cap
/*/ Full-line comment
x = 5 /*/ Trailing comment
msg = "# Not a comment"
print(f"Value: {x}") /*/ Comment in indented block
print(msg)
```

## 6. Structs & Memory Management

```cap
struct Point:
    x: int
    y: int

p = Point{x: 5, y: 12}
print(f"Point x={p.x}, y={p.y}")
```

- Field access: `p.x`.
- `alloc(size)` allocates header-backed heap memory via anonymous `mmap`.
- `free(ptr)` releases the `mmap` block via `munmap`.

```cap
ptr = alloc(16)
if ptr == 0:
    print("allocation failed")
    return 1
print("Allocated memory successfully")
free(ptr)
```

### Booleans

`True` and `False` are keywords (the lowercase spellings `true` and `false` are accepted too) with their own runtime type tag (`BOOL = 6`). Comparisons (`==`, `!=`, `<`, `>`, `<=`, `>=`) produce booleans, and `print` and f-strings display them as `True` and `False`:

```cap
n = 0
while True:
    print("hi there!!!")
    n = n + 1
    if n == 3:
        break
```

In arithmetic and comparisons a boolean behaves like the integer `1` or `0`, so `True + 1` is `2` and `a + (a < b)` works; the result of such arithmetic is an integer. Booleans print as `True`/`False` inside lists and dictionaries too. Bitwise operators on booleans return integers. Comparisons also work on floats (`2.5 < 3.5`); comparing an int with a float is still a type error. Because they are keywords, `True`, `False`, `true` and `false` can no longer be used as variable or function names.

### Memory-Safety Diagnostics

The compiler checks every function for common memory mistakes and rejects the program with a `MemoryError` plus a hint (compile-time, exit code 1):

- `alloc()` result dereferenced (`p[i]`, `p.field`, or passed to a user function) before being compared with `0`.
- Use after `free(p)`, and freeing the same pointer twice (`defer free(p)` counts as a free).
- Leaks: a block never freed at function end, on an early `return`, inside a loop iteration, or overwritten by a second `alloc`.
- `alloc(0)`.
- In `asm:` blocks (all targets, including `--freestanding`): a memory operand whose address is provably below `0x1000`, tracked through `mov reg, imm` and `xor reg, reg` inside the block.

### Ownership and Borrowing

For pointers returned by `alloc()`, the compiler enforces Rust-style ownership rules inside each function:

- **Move:** `q = p` and passing `p` by value to a function move ownership. Any later mention of `p` is `MemoryError: 'p' was moved earlier and can no longer be used`. Moving a pointer that has a `defer free(p)` registered is rejected.
- **Borrow:** `&p` is a shared borrow and `&mut p` a mutable borrow (`&mut` is accepted wherever unary `&` is). A borrow lives from its creation to its last use, either as a call argument (the call itself) or through a variable such as `r = &p` (until `r` is last mentioned in its block).
- **Aliasing rules:** any number of shared borrows may be in use, but a mutable borrow excludes all others, and the owner cannot be used while it is mutably borrowed.
- **Lifetimes:** the owner cannot be moved or freed while a borrow is still in use, and a borrow of a local pointer cannot be returned.
- **Loops:** a pointer allocated outside a loop cannot be moved or freed in the loop body unless the body ends with `break`/`return`.

```cap
fn peek(x):
    return 0

fn main():
    p = alloc(8)
    if p == 0:
        return 1
    peek(&p)
    peek(&mut p)
    free(p)
    return 0
```

Callee parameters are not tracked: a function that receives a pointer by value is assumed to take ownership of it, and the checker does not verify what the callee does with it.

The analysis is intraprocedural and conservative; it does not follow pointers through other functions, structs or aliases (aliasing or returning a pointer stops tracking it). It is a lint-level safety net, not a proof of memory safety. Freestanding mode has no `alloc`/`free`, so only the `asm:` check applies there.

```cap
fn test():
    defer print(2)
    print(1)

test()
```

## 7. Builtin Functions, Input, and F-Strings

- `print(expr)`: Output integer, string, or f-string expression.
- `input()`: Reads a line from stdin. A prompt string is permitted: `input("Enter your name: ")`.
- **Runtime Type Conversion for `input()`:** Integer-shaped text is assigned INT (tag 1), float-shaped text is assigned FLOAT (tag 2), and any other text is assigned STRING (tag 3). For an integer line, `a + 5` works directly without requiring an explicit `int()` conversion call. Float arithmetic is not implemented, and a float tag does not make `n * 2` work.
- F-strings: `f"x = {x}"`. Double braces `{{` and `}}` unescape to literal `{` and `}`.
- **F-string Expression Spans:** Expressions within `{ ... }` support sub-expressions including string literals, parentheses, and ternary operators: `f"status: {(a == 0) ? "zero" : "non-zero"}"`.
- **C-Style Ternary Operator (`cond ? a : b`):** CAP supports right-associative conditional expressions `cond ? a : b`. Python-style `a if c else b` produces `SyntaxError: CAP uses 'cond ? a : b' for conditional expressions (line N)`.

## 8. Inline Assembly (`asm:`)

Supported x86-64 instructions in `asm:` blocks:
- Registers: `rax`, `rbx`, `rcx`, `rdx`, `rsi`, `rdi`, `rbp`, `rsp`, `r8`..`r15`, `cr3`, segment registers (`ds`, `es`, `ss`).
- Instructions: `mov`, `add`, `sub`, `and`, `or`, `xor`, `cmp`, `jmp`, `je`, `jne`, `jl`, `jle`, `jg`, `jge`, `call`, `ret`, `retfq`, `push`, `pop`, `in`, `out`, `stosq`, `shr`, `sar`, `shl`, `nop`, `cli`, `sti`, `hlt`, `lgdt`, `lidt`.

```cap
asm:
    mov rax, 0x383420310A
print("ASM block executed")
```

## 9. Freestanding Mode Restrictions

In `--freestanding` mode:
- Hosted system calls (`print`, `input`, `alloc`, `free`) produce compile-time errors.
- Hardware I/O is performed via `asm:` blocks or MMIO.

```cap
fn main():
    asm:
        mov dx, 0x3F8
        mov al, 0x48
        out dx, al
    return 0
```


## Unreleased Notes

- `free(0)` is a null-pointer no-op.
- `%` (modulo) on ARM64 and x86-64 preserves dividend sign and returns tag 1 (INT).
- Builtin `write(path, body)` creates or overwrites file contents.
