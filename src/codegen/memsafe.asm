; Copyright 2026 Devadath A A (aka Hideyukiakaza)
;
; Licensed under the Apache License, Version 2.0 (the "License");
; you may not use this file except in compliance with the License.
; You may obtain a copy of the License at
;
;     http://www.apache.org/licenses/LICENSE-2.0
;
; Unless required by applicable law or agreed to in writing, software
; distributed under the License is distributed on an "AS IS" BASIS,
; WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
; See the License for the specific language governing permissions and
; limitations under the License.

; src/codegen/memsafe.asm - Static memory-safety diagnostics for CAP
;
; Runs once per function after the ordinary semantic checks, for every target.
;  * Heap checks (alloc/free): unchecked alloc() result dereferenced, use after
;    free, double free, leaks (function end, early return, loop iteration,
;    overwritten pointer), non-positive alloc size.
;  * asm: block checks (usable in freestanding mode): memory operands whose
;    address is provably inside the null page (< 0x1000), tracking simple
;    `mov reg, imm` / `xor reg, reg` register constants within a block.
; Every diagnostic is a compile-time error (exit 1) with a hint line.
default rel

%include "src/ast.inc"
%include "src/codegen/target.inc"

%define MS_ENTRIES   32
%define MS_ENT_SIZE  32
%define MS_SNAP_SIZE 1040          ; 8 (count) + 32*32 (table), padded to 16

%define MS_FREE       0
%define MS_UNCHECKED  1
%define MS_CHECKED    2
%define MS_FREED      3
%define MS_ESCAPED    4
%define MS_DEFERRED   5
%define MS_NULL       6
%define MS_MOVED      7
%define MS_BORROWS    16
%define MS_BOR_SIZE   48

extern str_ncmp, print_err, print_err_bytes, sys_exit
extern print_node_line_suffix

global memsafe_check_fn

section .data
ms_nl:              db 10, 0
ms_empty:           db 0
ms_q1:              db "MemoryError: '", 0
ms_s_alloc:         db "alloc", 0
ms_s_free:          db "free", 0
ms_s_print:         db "print", 0
ms_s_range:         db "range", 0
ms_s_write:         db "write", 0
ms_s_bars:          db "bars", 0
ms_s_window:        db "window", 0
ms_s_input:         db "input", 0

ms_m_unchecked:     db "' may be null: alloc() can fail, and its result is used before being checked", 0
ms_h_unchecked:     db "  hint: check the result first, e.g. 'if p == 0:' followed by an early 'return', before dereferencing it", 10, 0
ms_m_uaf:           db "' is used after it was freed", 0
ms_h_uaf:           db "  hint: do not touch a pointer after free(); set it to 0 afterwards, or move free() after its last use", 10, 0
ms_m_nullhere:      db "' is known to be null on this path (it was compared with 0)", 0
ms_h_nullhere:      db "  hint: dereference the pointer only on the path where it is non-zero", 10, 0
ms_m_dfree:         db "' is freed twice", 0
ms_h_dfree:         db "  hint: free each allocation exactly once; 'defer free(p)' right after the null check ties the free to the allocation", 10, 0
ms_m_leak:          db "' is allocated here but never freed", 0
ms_h_leak:          db "  hint: call free() on every path, or write 'defer free(p)' right after the null check", 10, 0
ms_m_leakloop:      db "' is allocated inside a loop but not freed in the same iteration", 0
ms_h_leakloop:      db "  hint: free the block at the end of each iteration, or allocate once before the loop", 10, 0
ms_m_overwrite:     db "' is overwritten before its allocation was freed", 0
ms_h_overwrite:     db "  hint: call free() on the old block before reusing the variable", 10, 0
ms_m_size:          db "MemoryError: alloc() size must be greater than 0", 0
ms_h_size:          db "  hint: request at least 1 byte, or skip the allocation when the size is 0", 10, 0
ms_m_nullpage:      db "MemoryError: asm block accesses the null page (address below 0x1000)", 0
ms_h_nullpage:      db "  hint: load a valid address into the base register first, e.g. 'mov rdi, 0x20000'", 10, 0

ms_m_moved:         db "' was moved earlier and can no longer be used", 0
ms_h_moved:         db "  hint: pass '&p' (or '&mut p') to lend the pointer instead of moving it", 10, 0
ms_m_movedefer:     db "' cannot be moved: a deferred free() still owns it", 0
ms_h_movedefer:     db "  hint: drop the 'defer free(...)' or do not move the pointer", 10, 0
ms_m_mutuse:        db "' cannot be used while it is mutably borrowed", 0
ms_h_mutuse:        db "  hint: use the mutable borrow only, or stop using it before touching the pointer again", 10, 0
ms_m_movebor:       db "' cannot be moved or freed while a borrow of it is still in use", 0
ms_h_movebor:       db "  hint: finish using the borrow first (a borrow ends after its last use), then move or free the pointer", 10, 0
ms_m_mutbor:        db "' cannot be mutably borrowed while another borrow of it is in use", 0
ms_h_mutbor:        db "  hint: only one '&mut' borrow, and no shared '&' borrows, may be in use at a time", 10, 0
ms_m_shbor:         db "' cannot be borrowed while it is mutably borrowed", 0
ms_m_retbor:        db "MemoryError: cannot return a borrow of a local pointer", 0
ms_h_retbor:        db "  hint: return the pointer itself (moving ownership) instead of a borrow of it", 10, 0
ms_m_loopmove:      db "' is moved or freed inside a loop but allocated outside it", 0
ms_h_loopmove:      db "  hint: allocate inside the loop, or 'break' right after the move or free", 10, 0

ms_regnames:        db "rax", "rcx", "rdx", "rbx", "rsp", "rbp", "rsi", "rdi"

section .bss
alignb 8
ms_tab:     resb MS_ENTRIES * MS_ENT_SIZE
ms_count:   resq 1
ms_rc:      resq 16
ms_rv:      resb 16
ms_btab:    resb MS_BORROWS * MS_BOR_SIZE
ms_depth:   resq 1

section .text

; ---------------------------------------------------------------------------
; ms_fail: rdi=msg1, rsi=name ptr, rdx=name len, rcx=msg2, r8=node, r9=hint
; ---------------------------------------------------------------------------
ms_fail:
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
    mov r15, r8
    mov rbx, r9
    mov rsi, rdi
    call print_err
    mov rsi, r12
    mov rdx, r13
    call print_err_bytes
    mov rsi, r14
    call print_err
    mov rdi, r15
    call print_node_line_suffix
    mov rsi, ms_nl
    call print_err
    mov rsi, rbx
    call print_err
    mov rdi, 1
    call sys_exit

; Report an entry error: rdi=entry, rsi=node, rdx=msg2, rcx=hint
ms_fail_entry:
    mov r8, rsi
    mov r9, rcx
    mov rcx, rdx
    mov rsi, [rdi]
    mov rdx, [rdi + 8]
    mov rdi, ms_q1
    jmp ms_fail

; ms_is_name: rdi=node, rsi=cstr, rdx=len -> rax=1 if node.val == cstr
ms_is_name:
    cmp [rdi + ASTNode.val_len], rdx
    jne .no
    mov rdi, [rdi + ASTNode.val]
    call str_ncmp
    test rax, rax
    jnz .no
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret

; ms_find: rdi=name ptr, rsi=len -> rax=live entry or 0
ms_find:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    mov rbx, [ms_count]
.f_loop:
    test rbx, rbx
    jz .f_none
    dec rbx
    mov rax, rbx
    shl rax, 5
    lea rcx, [ms_tab]
    add rax, rcx
    cmp qword [rax + 16], MS_FREE
    je .f_loop
    cmp [rax + 8], r13
    jne .f_loop
    push rax
    mov rdi, r12
    mov rsi, [rax]
    mov rdx, r13
    call str_ncmp
    mov rcx, rax
    pop rax
    test rcx, rcx
    jnz .f_loop
    jmp .f_done
.f_none:
    xor eax, eax
.f_done:
    pop r13
    pop r12
    pop rbx
    ret

; ms_find_ident_raw: rdi=IDENT node (may be 0) -> rax=live entry or 0 (no checks)
ms_find_ident_raw:
    test rdi, rdi
    jz .none
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .none
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    jmp ms_find
.none:
    xor eax, eax
    ret

; ms_find_ident: like the raw lookup, but a mention of a moved pointer, or of a
; pointer with a live mutable borrow, is an error.
ms_find_ident:
    push rbx
    mov rbx, rdi
    call ms_find_ident_raw
    test rax, rax
    jz .out
    cmp qword [rax + 16], MS_MOVED
    je .moved
    push rax
    mov rdi, rax
    mov esi, 2
    call ms_borrow_live
    test rax, rax
    pop rax
    jnz .mutuse
.out:
    pop rbx
    ret
.moved:
    mov rdi, rax
    mov rsi, rbx
    mov rdx, ms_m_moved
    mov rcx, ms_h_moved
    jmp ms_fail_entry
.mutuse:
    mov rdi, rax
    mov rsi, rbx
    mov rdx, ms_m_mutuse
    mov rcx, ms_h_mutuse
    jmp ms_fail_entry

; ms_track: rdi=name, rsi=len, rdx=node -> rax=entry (state UNCHECKED) or 0
ms_track:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    mov r14, rdx
    call ms_find
    test rax, rax
    jnz .have
    mov rbx, [ms_count]
    cmp rbx, MS_ENTRIES
    jae .full
    inc qword [ms_count]
    shl rbx, 5
    lea rax, [ms_tab]
    add rax, rbx
.have:
    mov [rax], r12
    mov [rax + 8], r13
    mov qword [rax + 16], MS_UNCHECKED
    mov [rax + 24], r14
    jmp .done
.full:
    xor eax, eax
.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; Snapshot helpers: rdi = buffer of MS_SNAP_SIZE bytes
ms_snap_save:
    mov rax, [ms_count]
    mov [rdi], rax
    lea rsi, [ms_tab]
    add rdi, 8
    mov ecx, MS_ENTRIES * MS_ENT_SIZE / 8
    rep movsq
    ret

ms_snap_restore:
    mov rax, [rdi]
    mov [ms_count], rax
    lea rsi, [rdi + 8]
    lea rdi, [ms_tab]
    mov ecx, MS_ENTRIES * MS_ENT_SIZE / 8
    rep movsq
    ret

; ms_deref_check: rdi=entry, rsi=node
ms_deref_check:
    mov rax, [rdi + 16]
    cmp rax, MS_UNCHECKED
    je .unchecked
    cmp rax, MS_FREED
    je .uaf
    cmp rax, MS_NULL
    je .nullhere
    ret
.unchecked:
    mov rdx, ms_m_unchecked
    mov rcx, ms_h_unchecked
    jmp ms_fail_entry
.uaf:
    mov rdx, ms_m_uaf
    mov rcx, ms_h_uaf
    jmp ms_fail_entry
.nullhere:
    mov rdx, ms_m_nullhere
    mov rcx, ms_h_nullhere
    jmp ms_fail_entry

; ms_deref_expr: rdi=expr node. A tracked identifier is dereferenced, anything
; else is scanned for nested uses.
ms_deref_expr:
    push rbx
    mov rbx, rdi
    call ms_find_ident
    test rax, rax
    jz .scan
    mov rdi, rax
    mov rsi, rbx
    call ms_deref_check
    pop rbx
    ret
.scan:
    mov rdi, rbx
    call ms_scan
    pop rbx
    ret

; ms_is_benign: rdi=CALL node -> rax=1 for builtins that never dereference
ms_is_benign:
    push rbx
    mov rbx, rdi
    mov rsi, ms_s_print
    mov edx, 5
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_range
    mov edx, 5
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_write
    mov edx, 5
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_bars
    mov edx, 4
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_window
    mov edx, 6
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_input
    mov edx, 5
    call ms_is_name
    jmp .out
.yes:
    mov eax, 1
.out:
    pop rbx
    ret

; ms_scan: rdi=expression node. Reports dereference-style uses of tracked pointers.
ms_scan:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    test rbx, rbx
    jz .ret
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_CALL
    je .call
    cmp rax, AST_INDEX
    je .deref
    cmp rax, AST_FIELD_ACCESS
    je .deref
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_LITERAL
    je .ret
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
    mov rdi, [rbx + ASTNode.child2]
    call ms_scan
    mov rdi, [rbx + ASTNode.child3]
    call ms_scan
    jmp .ret
.deref:
    mov rdi, [rbx + ASTNode.child1]
    call ms_deref_expr
    mov rdi, [rbx + ASTNode.child2]
    call ms_scan
    jmp .ret
.ident:
    mov rdi, rbx
    call ms_find_ident
    jmp .ret
.call:
    mov rdi, rbx
    call ms_call_args
.ret:
    pop r13
    pop r12
    pop rbx
    ret

; ms_mentions: rdi=expr -> rax = first live tracked entry mentioned, or 0
ms_mentions:
    push rbx
    mov rbx, rdi
    test rbx, rbx
    jz .none
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .kids
    mov rdi, rbx
    call ms_find_ident
    pop rbx
    ret
.kids:
    mov rdi, [rbx + ASTNode.child1]
    call ms_mentions
    test rax, rax
    jnz .out
    mov rdi, [rbx + ASTNode.child2]
    call ms_mentions
    test rax, rax
    jnz .out
    mov rdi, [rbx + ASTNode.child3]
    call ms_mentions
.out:
    pop rbx
    ret
.none:
    xor eax, eax
    pop rbx
    ret

; ms_is_zero_lit: rdi=node -> rax=1 if literal "0"
ms_is_zero_lit:
    xor eax, eax
    test rdi, rdi
    jz .r
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .r
    cmp qword [rdi + ASTNode.val_len], 1
    jne .r
    mov rcx, [rdi + ASTNode.val]
    cmp byte [rcx], '0'
    jne .r
    mov eax, 1
.r:
    ret

; ms_cond: rdi=condition -> rax=entry (or 0), rdx=kind
;   1 = pointer is null in the then-branch (p == 0, !p)
;   2 = pointer is non-null in the then-branch (p != 0, p)
;   3 = other expression mentioning the pointer
ms_cond:
    push rbx
    push r12
    mov rbx, rdi
    xor edx, edx
    test rbx, rbx
    jz .none
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_UN_OP
    je .unop
    cmp rax, AST_BIN_OP
    je .binop
    jmp .generic
.ident:
    mov rdi, rbx
    call ms_find_ident
    mov edx, 2
    jmp .out
.unop:
    cmp qword [rbx + ASTNode.val_len], 1
    jne .generic
    mov rcx, [rbx + ASTNode.val]
    cmp byte [rcx], '!'
    jne .generic
    mov rdi, [rbx + ASTNode.child1]
    call ms_find_ident
    test rax, rax
    jz .generic
    mov edx, 1
    jmp .out
.binop:
    cmp qword [rbx + ASTNode.val_len], 2
    jne .generic
    mov rcx, [rbx + ASTNode.val]
    cmp byte [rcx + 1], '='
    jne .generic
    mov al, [rcx]
    mov r12b, al
    cmp al, '='
    je .cmpop
    cmp al, '!'
    jne .generic
.cmpop:
    mov rdi, [rbx + ASTNode.child2]
    call ms_is_zero_lit
    test rax, rax
    jz .try_swap
    mov rdi, [rbx + ASTNode.child1]
    call ms_find_ident
    test rax, rax
    jnz .kind
.try_swap:
    mov rdi, [rbx + ASTNode.child1]
    call ms_is_zero_lit
    test rax, rax
    jz .generic
    mov rdi, [rbx + ASTNode.child2]
    call ms_find_ident
    test rax, rax
    jz .generic
.kind:
    mov edx, 2
    cmp r12b, '='
    jne .out
    mov edx, 1
    jmp .out
.generic:
    mov rdi, rbx
    call ms_mentions
    mov edx, 3
    test rax, rax
    jnz .out
    xor edx, edx
    jmp .out
.none:
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret

; ms_sweep: rdi=lowest index, rsi=kind (0 = return/end, 1 = loop) - leaks are errors
ms_sweep:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
.loop:
    cmp rbx, [ms_count]
    jae .done
    mov rdi, rbx
    shl rdi, 5
    lea rax, [ms_tab]
    add rdi, rax
    inc rbx
    mov rax, [rdi + 16]
    cmp rax, MS_UNCHECKED
    je .leak
    cmp rax, MS_CHECKED
    jne .loop
.leak:
    mov rsi, [rdi + 24]
    mov rdx, ms_m_leak
    mov rcx, ms_h_leak
    test r12, r12
    jz .go
    mov rdx, ms_m_leakloop
    mov rcx, ms_h_leakloop
.go:
    jmp ms_fail_entry
.done:
    pop r12
    pop rbx
    ret

; ms_try_free: rdi=expression, rsi=mode (0 free now, 1 deferred) -> rax=1 if it was free(...)
ms_try_free:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    xor eax, eax
    test rbx, rbx
    jz .out
    cmp qword [rbx + ASTNode.type], AST_CALL
    jne .out
    mov rdi, rbx
    mov rsi, ms_s_free
    mov edx, 4
    call ms_is_name
    test rax, rax
    jz .out
    mov r13, [rbx + ASTNode.child1]
    test r13, r13
    jz .handled
    mov rdi, r13
    call ms_find_ident
    test rax, rax
    jz .scan
    mov rcx, [rax + 16]
    cmp rcx, MS_FREED
    je .dfree
    cmp rcx, MS_DEFERRED
    je .dfree
    test r12, r12
    jnz .set_state
    push rax
    mov rdi, rax
    mov rsi, r13
    call ms_check_movable
    pop rax
.set_state:
    mov qword [rax + 16], MS_FREED
    test r12, r12
    jz .handled
    mov qword [rax + 16], MS_DEFERRED
    jmp .handled
.dfree:
    mov rdi, rax
    mov rsi, r13
    mov rdx, ms_m_dfree
    mov rcx, ms_h_dfree
    jmp ms_fail_entry
.scan:
    mov rdi, r13
    call ms_scan
.handled:
    mov eax, 1
.out:
    pop r13
    pop r12
    pop rbx
    ret

; ms_stmt_list: rdi=first statement -> rax=1 if control cannot fall off the end
; Borrows created in this list end after their last use in it (or at its end).
ms_stmt_list:
    push rbx
    push r12
    inc qword [ms_depth]
    mov r12, [ms_depth]
    mov rbx, rdi
.loop:
    test rbx, rbx
    jz .no
    mov rdi, rbx
    mov rsi, r12
    call ms_borrow_release
    mov rdi, rbx
    call ms_stmt
    test rax, rax
    jnz .term
    mov rbx, [rbx + ASTNode.next]
    jmp .loop
.term:
    mov r12d, 1
    jmp .fin
.no:
    xor r12d, r12d
.fin:
    mov rdi, [ms_depth]
    call ms_borrow_drop_depth
    dec qword [ms_depth]
    mov eax, r12d
    pop r12
    pop rbx
    ret

; ms_stmt: rdi=statement -> rax=1 if it ends the path (return/break)
ms_stmt:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    test rbx, rbx
    jz .no
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_BLOCK
    je .block
    cmp rax, AST_VAR_DECL
    je .vardecl
    cmp rax, AST_EXPR_STMT
    je .expr
    cmp rax, AST_FIELD_ASSIGN
    je .fassign
    cmp rax, AST_IF
    je .if
    cmp rax, AST_ELIF
    je .if
    cmp rax, AST_ELSE
    je .else
    cmp rax, AST_WHILE
    je .loop_cond
    cmp rax, AST_FOR
    je .loop_cond
    cmp rax, AST_LOOP
    je .loop_plain
    cmp rax, AST_DEFER
    je .defer
    cmp rax, AST_RETURN
    je .return
    cmp rax, AST_BREAK
    je .break
    cmp rax, AST_ASM_BLOCK
    je .asm
    jmp .no
.block:
    mov rdi, [rbx + ASTNode.child1]
    call ms_stmt_list
    jmp .out
.else:
    mov rdi, [rbx + ASTNode.child1]
    call ms_stmt
    jmp .out
.if:
    mov rdi, rbx
    call ms_if
    jmp .out
.expr:
    mov rdi, [rbx + ASTNode.child1]
    xor esi, esi
    call ms_try_free
    test rax, rax
    jnz .no
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
    jmp .no
.fassign:
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
    mov rdi, [rbx + ASTNode.child2]
    call ms_scan
    jmp .no
.defer:
    mov rdi, [rbx + ASTNode.child1]
    test rdi, rdi
    jz .no
    cmp qword [rdi + ASTNode.type], AST_EXPR_STMT
    jne .defer_plain
    mov rdi, [rdi + ASTNode.child1]
    mov esi, 1
    call ms_try_free
    test rax, rax
    jnz .no
.defer_plain:
    mov rdi, [rbx + ASTNode.child1]
    call ms_stmt
    jmp .no
.break:
    mov eax, 1
    jmp .out
.asm:
    mov rdi, rbx
    call ms_asm_block
    jmp .no
.return:
    mov rdi, [rbx + ASTNode.child1]
    test rdi, rdi
    jz .ret_sweep
    call ms_borrow_info
    test rax, rax
    jz .ret_nb
    test rdx, rdx
    jz .ret_scan
    jmp .ret_borrow
.ret_nb:
    mov rdi, [rbx + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .ret_scan
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call ms_borrower_active
    test rax, rax
    jnz .ret_borrow
    mov rdi, [rbx + ASTNode.child1]
    call ms_find_ident
    test rax, rax
    jz .ret_sweep
    mov r14, rax
    mov rdi, r14
    mov rsi, rbx
    call ms_check_movable
    mov qword [r14 + 16], MS_ESCAPED
    jmp .ret_sweep
.ret_scan:
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
.ret_sweep:
    xor edi, edi
    xor esi, esi
    call ms_sweep
    mov eax, 1
    jmp .out
.ret_borrow:
    mov rdi, ms_m_retbor
    mov rsi, ms_empty
    xor edx, edx
    mov rcx, ms_empty
    mov r8, rbx
    mov r9, ms_h_retbor
    jmp ms_fail
.loop_cond:
    mov rdi, rbx
    xor esi, esi
    call ms_loop
    jmp .no
.loop_plain:
    mov rdi, rbx
    mov esi, 1
    call ms_loop
    jmp .no
.vardecl:
    mov r12, [rbx + ASTNode.child1]
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call ms_borrow_kill_name       ; rebinding a variable ends the borrow it held
    test r12, r12
    jz .vd_plain
    cmp qword [r12 + ASTNode.type], AST_ALLOC
    je .vd_alloc
    cmp qword [r12 + ASTNode.type], AST_IDENT
    je .vd_alias
    mov rdi, r12
    call ms_borrow_info
    test rax, rax
    jnz .vd_borrow
    jmp .vd_plain
.vd_alloc:
    ; alloc(size): reject a literal size of 0
    mov rdi, [r12 + ASTNode.child1]
    call ms_is_zero_lit
    test rax, rax
    jz .vd_size_ok
    mov rdi, ms_m_size
    mov rsi, ms_empty
    xor edx, edx
    mov rcx, ms_empty
    mov r8, r12
    mov r9, ms_h_size
    jmp ms_fail
.vd_size_ok:
    mov rdi, r12
    call ms_scan
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_reassign
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_track
    jmp .no
.vd_borrow:
    mov r13, rax                   ; kind: 1 shared, 2 mutable
    test rdx, rdx
    jz .vd_plain                   ; borrow of something that is not a tracked pointer
    mov r14, rdx
    mov rdi, r14
    mov rsi, r12
    mov edx, r13d
    call ms_borrow_validate
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_reassign
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, r14
    mov ecx, r13d
    mov r8, rbx
    call ms_borrow_add
    jmp .no
.vd_alias:
    ; q = p moves ownership of a tracked pointer
    mov rdi, r12
    call ms_find_ident
    test rax, rax
    jz .vd_plain
    mov r14, rax
    mov rax, [rbx + ASTNode.val_len]
    cmp rax, [r14 + 8]
    jne .al_go
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [r14]
    mov rdx, rax
    call str_ncmp
    test rax, rax
    jz .no                         ; p = p
.al_go:
    cmp qword [r14 + 16], MS_FREED
    jne .al_nf
    mov rdi, r14
    mov rsi, r12
    call ms_deref_check            ; reports the use after free
.al_nf:
    cmp qword [r14 + 16], MS_DEFERRED
    jne .al_nd
    mov rdi, r14
    mov rsi, r12
    mov rdx, ms_m_movedefer
    mov rcx, ms_h_movedefer
    jmp ms_fail_entry
.al_nd:
    mov rdi, r14
    mov rsi, r12
    call ms_check_movable
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_reassign
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [r14 + 24]
    call ms_track
    test rax, rax
    jz .al_done
    mov rcx, [r14 + 16]
    mov [rax + 16], rcx
.al_done:
    mov qword [r14 + 16], MS_MOVED
    jmp .no
.vd_plain:
    test r12, r12
    jz .vd_re
    mov rdi, r12
    call ms_scan
.vd_re:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_reassign
.no:
    xor eax, eax
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; ms_if: rdi = IF/ELIF node -> rax=1 if both branches end the path
ms_if:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, MS_SNAP_SIZE * 2
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
    mov rdi, [rbx + ASTNode.child1]
    call ms_cond
    mov r12, rax                 ; tracked entry or 0
    mov r13, rdx                 ; kind
    mov rdi, rsp
    call ms_snap_save            ; S0
    ; then-branch state
    test r12, r12
    jz .then_go
    cmp qword [r12 + 16], MS_UNCHECKED
    jne .then_go
    mov qword [r12 + 16], MS_CHECKED
    cmp r13, 1
    jne .then_go
    mov qword [r12 + 16], MS_NULL
.then_go:
    mov rdi, [rbx + ASTNode.child2]
    call ms_stmt
    mov r14, rax                 ; then terminated
    lea rdi, [rsp + MS_SNAP_SIZE]
    call ms_snap_save            ; then-end state
    mov rdi, rsp
    call ms_snap_restore         ; back to S0 for the else path
    test r12, r12
    jz .else_go
    cmp qword [r12 + 16], MS_UNCHECKED
    jne .else_go
    mov qword [r12 + 16], MS_CHECKED
    cmp r13, 2
    jne .else_go
    mov qword [r12 + 16], MS_NULL
.else_go:
    xor r15d, r15d
    mov rdi, [rbx + ASTNode.child3]
    test rdi, rdi
    jz .merge
    call ms_stmt
    mov r15, rax                 ; else terminated
.merge:
    test r14, r14
    jnz .then_term
    ; then falls through: continue from its end state; a null branch that
    ; falls through leaves the pointer possibly null
    lea rdi, [rsp + MS_SNAP_SIZE]
    call ms_snap_restore
    test r12, r12
    jz .ret_flag
    cmp qword [r12 + 16], MS_NULL
    jne .ret_flag
    mov qword [r12 + 16], MS_UNCHECKED
    jmp .ret_flag
.then_term:
    ; then ended the path: continue from the else / fall-through state
.ret_flag:
    xor eax, eax
    test r14, r14
    jz .out
    test r15, r15
    jz .out
    cmp qword [rbx + ASTNode.child3], 0
    je .out
    mov eax, 1
.out:
    add rsp, MS_SNAP_SIZE * 2
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; ===========================================================================
; asm: block analysis (null-page accesses)
; ===========================================================================

; ms_asm_reset: forget every register constant
ms_asm_reset:
    lea rdi, [ms_rv]
    xor eax, eax
    mov [rdi], rax
    mov [rdi + 8], rax
    ret

; ms_reg_index: rdi=ptr, rsi=len -> eax = 64-bit register index or -1
ms_reg_index:
    cmp rsi, 2
    jb .no
    cmp byte [rdi], 'r'
    jne .no
    cmp rsi, 3
    je .three
    ; "r8" / "r9"
    movzx eax, byte [rdi + 1]
    sub eax, '0'
    cmp eax, 8
    jb .no
    cmp eax, 9
    ja .no
    ret
.three:
    movzx eax, byte [rdi + 1]
    cmp al, '1'
    jne .names
    movzx eax, byte [rdi + 2]
    sub eax, '0'
    cmp eax, 5
    ja .no
    add eax, 10
    ret
.names:
    xor ecx, ecx
    lea r8, [ms_regnames]
.n_loop:
    cmp ecx, 8
    jae .no
    lea r9d, [ecx + ecx * 2]
    mov ax, [r8 + r9]
    cmp ax, [rdi]
    jne .n_next
    mov al, [r8 + r9 + 2]
    cmp al, [rdi + 2]
    jne .n_next
    mov eax, ecx
    ret
.n_next:
    inc ecx
    jmp .n_loop
.no:
    mov eax, -1
    ret

; ms_parse_imm: rdi=ptr, rsi=len -> rax=value, rdx=1 if the whole text is a number
ms_parse_imm:
    xor eax, eax
    xor edx, edx
    test rsi, rsi
    jz .fail
    xor r8d, r8d                 ; negative flag
    cmp byte [rdi], '-'
    jne .sign_done
    mov r8d, 1
    inc rdi
    dec rsi
    jz .fail
.sign_done:
    mov r9d, 10
    cmp rsi, 2
    jb .digits
    cmp byte [rdi], '0'
    jne .digits
    mov cl, [rdi + 1]
    or cl, 0x20
    cmp cl, 'x'
    jne .digits
    mov r9d, 16
    add rdi, 2
    sub rsi, 2
    jz .fail
.digits:
    xor eax, eax
.d_loop:
    movzx ecx, byte [rdi]
    cmp ecx, '0'
    jb .fail
    cmp ecx, '9'
    jbe .have
    cmp r9d, 16
    jne .fail
    or ecx, 0x20
    cmp ecx, 'a'
    jb .fail
    cmp ecx, 'f'
    ja .fail
    sub ecx, 'a' - 10 - '0'
.have:
    sub ecx, '0'
    imul rax, r9
    add rax, rcx
    inc rdi
    dec rsi
    jnz .d_loop
    test r8d, r8d
    jz .ok
    neg rax
.ok:
    mov edx, 1
    ret
.fail:
    xor eax, eax
    xor edx, edx
    ret

; ms_trim: rdi=ptr, rsi=len -> rdi,rsi trimmed of blanks
ms_trim:
.lead:
    test rsi, rsi
    jz .ret
    movzx eax, byte [rdi]
    cmp eax, ' '
    je .lead_adv
    cmp eax, 9
    jne .trail
.lead_adv:
    inc rdi
    dec rsi
    jmp .lead
.trail:
    test rsi, rsi
    jz .ret
    movzx eax, byte [rdi + rsi - 1]
    cmp eax, ' '
    je .trail_adv
    cmp eax, 9
    jne .ret
.trail_adv:
    dec rsi
    jmp .trail
.ret:
    ret

; ms_check_mem: rdi=operand ptr, rsi=operand len, rdx=node
; Reports an error when "[...]" provably addresses the null page.
ms_check_mem:
    push rbx
    push r12
    push r13
    push r14
    mov r14, rdx
    ; find '[' and ']'
    xor ecx, ecx
.find_open:
    cmp rcx, rsi
    jae .done
    cmp byte [rdi + rcx], '['
    je .opened
    inc rcx
    jmp .find_open
.opened:
    lea rbx, [rdi + rcx + 1]     ; inner start
    mov r12, rsi
    sub r12, rcx
    dec r12                      ; chars after '['
    xor ecx, ecx
.find_close:
    cmp rcx, r12
    jae .done
    cmp byte [rbx + rcx], ']'
    je .closed
    inc rcx
    jmp .find_close
.closed:
    mov rdi, rbx
    mov rsi, rcx
    call ms_trim
    ; first token: up to blank / '+' / '-' (a leading '-' belongs to a number)
    mov rbx, rdi
    mov r12, rsi
    xor ecx, ecx
.tok1:
    cmp rcx, r12
    jae .tok1_end
    movzx eax, byte [rbx + rcx]
    cmp eax, ' '
    je .tok1_end
    cmp eax, '+'
    je .tok1_end
    cmp eax, '-'
    jne .tok1_adv
    test rcx, rcx
    jnz .tok1_end
.tok1_adv:
    inc rcx
    jmp .tok1
.tok1_end:
    mov r13, rcx                 ; first token length
    mov rdi, rbx
    mov rsi, r13
    call ms_reg_index
    cmp eax, 0
    jl .imm_base
    lea rcx, [ms_rv]
    cmp byte [rcx + rax], 0
    je .done
    lea rcx, [ms_rc]
    mov r8, [rcx + rax * 8]
    jmp .have_base
.imm_base:
    mov rdi, rbx
    mov rsi, r13
    call ms_parse_imm
    test rdx, rdx
    jz .done
    mov r8, rax
.have_base:
    ; optional "+ imm" / "- imm"
    lea rdi, [rbx + r13]
    mov rsi, r12
    sub rsi, r13
    call ms_trim
    test rsi, rsi
    jz .check
    movzx eax, byte [rdi]
    mov r9d, eax
    cmp eax, '+'
    je .disp
    cmp eax, '-'
    jne .done
.disp:
    inc rdi
    dec rsi
    call ms_trim
    push r8
    push r9
    call ms_parse_imm
    pop r9
    pop r8
    test rdx, rdx
    jz .done
    cmp r9d, '+'
    jne .minus
    add r8, rax
    jmp .check
.minus:
    sub r8, rax
.check:
    cmp r8, 0x1000
    jae .done
    mov rdi, ms_m_nullpage
    mov rsi, ms_empty
    xor edx, edx
    mov rcx, ms_empty
    mov r8, r14
    mov r9, ms_h_nullpage
    jmp ms_fail
.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ms_asm_line: rdi=text ptr, rsi=len, rdx=node
ms_asm_line:
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 32                  ; [rsp]=op1 ptr [rsp+8]=op1 len [rsp+16]=op2 ptr [rsp+24]=op2 len
    mov r14, rdx
    ; strip comment
    xor ecx, ecx
.cmt:
    cmp rcx, rsi
    jae .cmt_done
    cmp byte [rdi + rcx], ';'
    je .cmt_done
    inc rcx
    jmp .cmt
.cmt_done:
    mov rsi, rcx
    call ms_trim
    test rsi, rsi
    jz .out
    mov r12, rdi                 ; mnemonic ptr
    xor ecx, ecx
.mn:
    cmp rcx, rsi
    jae .mn_done
    movzx eax, byte [rdi + rcx]
    cmp eax, ' '
    je .mn_done
    cmp eax, 9
    je .mn_done
    inc rcx
    jmp .mn
.mn_done:
    mov r13, rcx                 ; mnemonic length
    cmp byte [r12 + r13 - 1], ':'
    je .reset
    ; operands
    lea rdi, [r12 + r13]
    sub rsi, r13
    call ms_trim
    ; split at first ','
    xor ecx, ecx
.comma:
    cmp rcx, rsi
    jae .no_comma
    cmp byte [rdi + rcx], ','
    je .have_comma
    inc rcx
    jmp .comma
.no_comma:
    call ms_trim
    mov [rsp], rdi
    mov [rsp + 8], rsi
    mov qword [rsp + 16], 0
    mov qword [rsp + 24], 0
    jmp .split_done
.have_comma:
    mov r8, rdi
    mov r9, rsi
    mov rsi, rcx
    call ms_trim
    mov [rsp], rdi
    mov [rsp + 8], rsi
    lea rdi, [r8 + rcx + 1]
    mov rsi, r9
    sub rsi, rcx
    dec rsi
    call ms_trim
    mov [rsp + 16], rdi
    mov [rsp + 24], rsi
.split_done:
    ; memory operands are checked for every mnemonic except lea
    mov rdi, r12
    mov rsi, r13
    call ms_mn_is_lea
    test eax, eax
    jnz .update
    mov rdi, [rsp]
    mov rsi, [rsp + 8]
    mov rdx, r14
    call ms_check_mem
    mov rdi, [rsp + 16]
    mov rsi, [rsp + 24]
    mov rdx, r14
    call ms_check_mem
.update:
    mov rdi, r12
    mov rsi, r13
    call ms_mn_class             ; eax: 0 reset, 1 keep, 2 mov, 3 xor, 4 dest-clobber
    cmp eax, 1
    je .out
    cmp eax, 2
    je .mov
    cmp eax, 3
    je .xor
    cmp eax, 4
    je .clobber
.reset:
    call ms_asm_reset
    jmp .out
.clobber:
    mov rdi, [rsp]
    mov rsi, [rsp + 8]
    call ms_reg_index
    cmp eax, 0
    jl .clobber_other
    lea rcx, [ms_rv]
    mov byte [rcx + rax], 0
    jmp .out
.clobber_other:
    cmp qword [rsp + 8], 0
    je .out
    mov rcx, [rsp]
    mov rdx, [rsp + 8]
    xor eax, eax
.has_brk:
    cmp rax, rdx
    jae .reset
    cmp byte [rcx + rax], '['
    je .out
    inc rax
    jmp .has_brk
.xor:
    mov rdi, [rsp]
    mov rsi, [rsp + 8]
    call ms_reg_index
    cmp eax, 0
    jl .clobber
    mov rdx, [rsp + 8]
    cmp rdx, [rsp + 24]
    jne .clobber
    mov rdi, [rsp]
    mov rsi, [rsp + 16]
    xor ecx, ecx
.same:
    cmp rcx, rdx
    jae .is_same
    mov r8b, [rdi + rcx]
    cmp r8b, [rsi + rcx]
    jne .clobber
    inc rcx
    jmp .same
.is_same:
    lea rcx, [ms_rc]
    mov qword [rcx + rax * 8], 0
    lea rcx, [ms_rv]
    mov byte [rcx + rax], 1
    jmp .out
.mov:
    mov rdi, [rsp]
    mov rsi, [rsp + 8]
    call ms_reg_index
    cmp eax, 0
    jl .clobber_other
    mov r15d, eax
    mov rdi, [rsp + 16]
    mov rsi, [rsp + 24]
    call ms_parse_imm
    test rdx, rdx
    jz .mov_reg
    lea rcx, [ms_rc]
    mov [rcx + r15 * 8], rax
    lea rcx, [ms_rv]
    mov byte [rcx + r15], 1
    jmp .out
.mov_reg:
    mov rdi, [rsp + 16]
    mov rsi, [rsp + 24]
    call ms_reg_index
    cmp eax, 0
    jl .mov_unknown
    lea rcx, [ms_rv]
    cmp byte [rcx + rax], 0
    je .mov_unknown
    lea rdx, [ms_rc]
    mov r8, [rdx + rax * 8]
    mov [rdx + r15 * 8], r8
    mov byte [rcx + r15], 1
    jmp .out
.mov_unknown:
    lea rcx, [ms_rv]
    mov byte [rcx + r15], 0
.out:
    add rsp, 32
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ms_mn_eq: rdi=mnemonic ptr, rsi=len, rdx=cstr, rcx=cstr len -> eax=1 if equal
ms_mn_eq:
    xor eax, eax
    cmp rsi, rcx
    jne .r
    xor r8d, r8d
.l:
    cmp r8, rcx
    jae .eq
    mov r9b, [rdi + r8]
    cmp r9b, [rdx + r8]
    jne .r
    inc r8
    jmp .l
.eq:
    mov eax, 1
.r:
    ret

ms_mn_is_lea:
    lea rdx, [ms_mn_lea]
    mov ecx, 3
    jmp ms_mn_eq

; ms_mn_class: rdi=mnemonic ptr, rsi=len -> eax: 0 reset, 1 keep, 2 mov, 3 xor, 4 dest-clobber
ms_mn_class:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    lea r10, [ms_mn_table]
.next:
    movzx ecx, byte [r10]
    test ecx, ecx
    jz .none
    movzx r11d, byte [r10 + 1]        ; class
    lea rdx, [r10 + 2]
    mov rdi, rbx
    mov rsi, r12
    push r10
    push r11
    call ms_mn_eq
    pop r11
    pop r10
    test eax, eax
    jnz .found
    movzx ecx, byte [r10]
    lea r10, [r10 + rcx + 2]
    jmp .next
.found:
    mov eax, r11d
    pop r12
    pop rbx
    ret
.none:
    xor eax, eax
    pop r12
    pop rbx
    ret

; ms_asm_block: rdi = AST_ASM_BLOCK
ms_asm_block:
    push rbx
    mov rbx, [rdi + ASTNode.child1]
    call ms_asm_reset
.loop:
    test rbx, rbx
    jz .done
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    test rdi, rdi
    jz .next
    call ms_asm_line
.next:
    mov rbx, [rbx + ASTNode.next]
    jmp .loop
.done:
    pop rbx
    ret


; ===========================================================================
; Ownership and borrow rules
; ===========================================================================

; ms_reassign: rdi=name, rsi=len, rdx=node. Overwriting a live allocation leaks it.
ms_reassign:
    push rbx
    mov rbx, rdx
    call ms_find
    test rax, rax
    jz .ok
    mov rcx, [rax + 16]
    cmp rcx, MS_UNCHECKED
    je .over
    cmp rcx, MS_CHECKED
    je .over
    mov qword [rax + 16], MS_FREE
.ok:
    pop rbx
    ret
.over:
    mov rdi, rax
    mov rsi, rbx
    mov rdx, ms_m_overwrite
    mov rcx, ms_h_overwrite
    jmp ms_fail_entry

; ms_borrow_live: rdi=entry, esi=2 (mutable borrows only) or 0 (any) -> rax=borrow or 0
ms_borrow_live:
    lea rax, [ms_btab]
    mov ecx, MS_BORROWS
.l:
    mov rdx, [rax + 24]
    test rdx, rdx
    jz .n
    cmp [rax + 16], rdi
    jne .n
    cmp esi, 2
    jne .hit
    cmp rdx, 2
    jne .n
.hit:
    ret
.n:
    add rax, MS_BOR_SIZE
    dec ecx
    jnz .l
    xor eax, eax
    ret

; ms_borrow_info: rdi=node -> rax=kind (0 none, 1 '&', 2 '&mut'), rdx=tracked owner entry or 0
ms_borrow_info:
    xor eax, eax
    xor edx, edx
    test rdi, rdi
    jz .r
    cmp qword [rdi + ASTNode.type], AST_UN_OP
    jne .r
    mov rcx, [rdi + ASTNode.val_len]
    test rcx, rcx
    jz .r
    mov r8, [rdi + ASTNode.val]
    cmp byte [r8], '&'
    jne .r
    mov eax, 1
    cmp rcx, 4
    jne .k
    mov eax, 2
.k:
    push rax
    mov rdi, [rdi + ASTNode.child1]
    call ms_find_ident_raw
    mov rdx, rax
    pop rax
.r:
    ret

; ms_check_movable: rdi=entry, rsi=node. No borrow of the pointer may still be in use.
ms_check_movable:
    push rdi
    push rsi
    xor esi, esi
    call ms_borrow_live
    pop rsi
    pop rdi
    test rax, rax
    jz .ok
    mov rdx, ms_m_movebor
    mov rcx, ms_h_movebor
    jmp ms_fail_entry
.ok:
    ret

; ms_borrow_validate: rdi=entry, rsi=node, edx=kind. A borrow needs a live, checked
; pointer and must not conflict with borrows already in use.
ms_borrow_validate:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13d, edx
    cmp qword [rbx + 16], MS_MOVED
    je .moved
    mov rdi, rbx
    mov rsi, r12
    call ms_deref_check
    cmp r13d, 2
    je .mut
    mov rdi, rbx
    mov esi, 2
    call ms_borrow_live
    test rax, rax
    jnz .shfail
    jmp .ok
.mut:
    mov rdi, rbx
    xor esi, esi
    call ms_borrow_live
    test rax, rax
    jnz .mutfail
.ok:
    pop r13
    pop r12
    pop rbx
    ret
.moved:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, ms_m_moved
    mov rcx, ms_h_moved
    jmp ms_fail_entry
.shfail:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, ms_m_shbor
    mov rcx, ms_h_mutbor
    jmp ms_fail_entry
.mutfail:
    mov rdi, rbx
    mov rsi, r12
    mov rdx, ms_m_mutbor
    mov rcx, ms_h_mutbor
    jmp ms_fail_entry

; ms_mentions_entry: rdi=node, rsi=entry -> rax=1 if the node mentions that pointer
ms_mentions_entry:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    test rbx, rbx
    jz .no
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .kids
    mov rdi, rbx
    call ms_find_ident_raw
    test rax, rax
    jz .no
    cmp rax, r12
    jne .no
    jmp .yes
.kids:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    call ms_mentions_entry
    test rax, rax
    jnz .yes
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    call ms_mentions_entry
    test rax, rax
    jnz .yes
    mov rdi, [rbx + ASTNode.child3]
    mov rsi, r12
    call ms_mentions_entry
    test rax, rax
    jnz .yes
.no:
    xor eax, eax
    pop r12
    pop rbx
    ret
.yes:
    mov eax, 1
    pop r12
    pop rbx
    ret

; ms_call_args: rdi = CALL node. By-value tracked pointers move into the callee,
; '&p' / '&mut p' lend them (checked for conflicts), everything else is scanned.
ms_call_args:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    call ms_is_benign
    mov r12, rax
    mov r13, [rbx + ASTNode.child1]
.loop:
    test r13, r13
    jz .done
    test r12, r12
    jnz .plain
    mov rdi, r13
    call ms_borrow_info
    mov r14, rax
    mov r15, rdx
    test r14, r14
    jz .byvalue
    test r15, r15
    jz .plain
    mov rdi, r15
    mov rsi, r13
    mov edx, r14d
    call ms_borrow_validate
    cmp r14, 2
    jne .next
    mov rax, [rbx + ASTNode.child1]
.others:
    test rax, rax
    jz .next
    cmp rax, r13
    je .oth_next
    push rax
    mov rdi, rax
    mov rsi, r15
    call ms_mentions_entry
    mov rcx, rax
    pop rax
    test rcx, rcx
    jnz .mutconflict
.oth_next:
    mov rax, [rax + ASTNode.next]
    jmp .others
.mutconflict:
    mov rdi, r15
    mov rsi, r13
    mov rdx, ms_m_mutbor
    mov rcx, ms_h_mutbor
    jmp ms_fail_entry
.byvalue:
    mov rdi, r13
    call ms_find_ident
    test rax, rax
    jz .plain
    mov r15, rax
    mov rdi, r15
    mov rsi, r13
    call ms_deref_check
    mov rdi, r15
    mov rsi, r13
    call ms_check_movable
    cmp qword [r15 + 16], MS_DEFERRED
    je .movedefer
    mov qword [r15 + 16], MS_MOVED
    jmp .next
.plain:
    mov rdi, r13
    call ms_scan
.next:
    mov r13, [r13 + ASTNode.next]
    jmp .loop
.movedefer:
    mov rdi, r15
    mov rsi, r13
    mov rdx, ms_m_movedefer
    mov rcx, ms_h_movedefer
    jmp ms_fail_entry
.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ms_name_in: rdi=node, rsi=name, rdx=len -> rax=1 if an identifier with that name occurs
ms_name_in:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    test rbx, rbx
    jz .no
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .kids
    cmp [rbx + ASTNode.val_len], r13
    jne .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, r12
    mov rdx, r13
    call str_ncmp
    test rax, rax
    jnz .no
    jmp .yes
.kids:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    mov rdx, r13
    call ms_name_in_chain
    test rax, rax
    jnz .yes
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    mov rdx, r13
    call ms_name_in_chain
    test rax, rax
    jnz .yes
    mov rdi, [rbx + ASTNode.child3]
    mov rsi, r12
    mov rdx, r13
    call ms_name_in_chain
    test rax, rax
    jnz .yes
.no:
    xor eax, eax
    pop r13
    pop r12
    pop rbx
    ret
.yes:
    mov eax, 1
    pop r13
    pop r12
    pop rbx
    ret

; ms_name_in_chain: rdi=first node of a .next chain, rsi=name, rdx=len
ms_name_in_chain:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
.l:
    test rbx, rbx
    jz .no
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call ms_name_in
    test rax, rax
    jnz .yes
    mov rbx, [rbx + ASTNode.next]
    jmp .l
.no:
    xor eax, eax
    pop r13
    pop r12
    pop rbx
    ret
.yes:
    mov eax, 1
    pop r13
    pop r12
    pop rbx
    ret

; ms_borrow_add: rdi=borrower name, rsi=len, rdx=owner entry, ecx=kind, r8=node
ms_borrow_add:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rdi
    mov r13, rsi
    mov r14, rdx
    mov r15d, ecx
    mov rbx, r8
    lea rax, [ms_btab]
    mov ecx, MS_BORROWS
.find:
    cmp qword [rax + 24], 0
    je .got
    add rax, MS_BOR_SIZE
    dec ecx
    jnz .find
    jmp .out                       ; table full: stop tracking this borrow
.got:
    mov [rax], r12
    mov [rax + 8], r13
    mov [rax + 16], r14
    mov [rax + 24], r15
    mov rcx, [ms_depth]
    mov [rax + 32], rcx
    mov [rax + 40], rbx
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ms_borrow_kill_name: rdi=name, rsi=len. Rebinding a borrower ends its borrow.
ms_borrow_kill_name:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    lea rbx, [ms_btab]
    mov ecx, MS_BORROWS
.l:
    push rcx
    cmp qword [rbx + 24], 0
    je .n
    cmp [rbx + 8], r13
    jne .n
    mov rdi, r12
    mov rsi, [rbx]
    mov rdx, r13
    call str_ncmp
    test rax, rax
    jnz .n
    mov qword [rbx + 24], 0
.n:
    pop rcx
    add rbx, MS_BOR_SIZE
    dec ecx
    jnz .l
    pop r13
    pop r12
    pop rbx
    ret

; ms_borrower_active: rdi=name, rsi=len -> rax=1 if a live borrow is held in that variable
ms_borrower_active:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    lea rbx, [ms_btab]
    mov ecx, MS_BORROWS
.l:
    push rcx
    cmp qword [rbx + 24], 0
    je .n
    cmp [rbx + 8], r13
    jne .n
    mov rdi, r12
    mov rsi, [rbx]
    mov rdx, r13
    call str_ncmp
    test rax, rax
    jnz .n
    pop rcx
    mov eax, 1
    jmp .out
.n:
    pop rcx
    add rbx, MS_BOR_SIZE
    dec ecx
    jnz .l
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

; ms_borrow_release: rdi=remaining statement chain, rsi=depth. Borrows created at this
; depth whose borrower is no longer mentioned have reached their last use.
ms_borrow_release:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    lea rbx, [ms_btab]
    mov r14d, MS_BORROWS
.l:
    cmp qword [rbx + 24], 0
    je .n
    cmp [rbx + 32], r13
    jne .n
    mov rdi, r12
    mov rsi, [rbx]
    mov rdx, [rbx + 8]
    call ms_name_in_chain
    test rax, rax
    jnz .n
    mov qword [rbx + 24], 0
.n:
    add rbx, MS_BOR_SIZE
    dec r14d
    jnz .l
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ms_borrow_drop_depth: rdi=depth. Borrows end with the list that created them.
ms_borrow_drop_depth:
    lea rax, [ms_btab]
    mov ecx, MS_BORROWS
.l:
    cmp qword [rax + 24], 0
    je .n
    cmp [rax + 32], rdi
    jne .n
    mov qword [rax + 24], 0
.n:
    add rax, MS_BOR_SIZE
    dec ecx
    jnz .l
    ret

; ms_loop: rdi=loop node, esi=0 (condition/iterable in child1, body child2) or
; 1 (plain loop, body child1)
ms_loop:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    sub rsp, MS_SNAP_SIZE
    mov rbx, rdi
    test esi, esi
    jnz .plain
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
    mov r12, [rbx + ASTNode.child2]
    jmp .body
.plain:
    mov r12, [rbx + ASTNode.child1]
.body:
    mov r13, [ms_count]
    mov rdi, rsp
    call ms_snap_save
    mov rdi, r12
    call ms_stmt
    mov r14, rax                   ; body ends its path (break/return)
    mov rdi, r13
    mov esi, 1
    call ms_sweep
    test r14, r14
    jnz .done
    xor ecx, ecx
.chk:
    cmp rcx, r13
    jae .done
    mov rax, rcx
    shl rax, 5
    mov rdx, [rsp + 8 + rax + 16]  ; state before the loop body
    lea rsi, [ms_tab]
    mov r8, [rsi + rax + 16]       ; state after it
    cmp rdx, MS_UNCHECKED
    je .was_live
    cmp rdx, MS_CHECKED
    jne .nx
.was_live:
    cmp r8, MS_FREED
    je .bad
    cmp r8, MS_MOVED
    je .bad
.nx:
    inc rcx
    jmp .chk
.bad:
    lea rdi, [rsi + rax]
    mov rsi, rbx
    mov rdx, ms_m_loopmove
    mov rcx, ms_h_loopmove
    jmp ms_fail_entry
.done:
    mov [ms_count], r13
    add rsp, MS_SNAP_SIZE
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    xor eax, eax
    ret

; ---------------------------------------------------------------------------
; memsafe_check_fn: rdi = AST_FN_DECL
; ---------------------------------------------------------------------------
memsafe_check_fn:
    push rbx
    mov rbx, rdi
    mov qword [ms_count], 0
    mov qword [ms_depth], 0
    lea rdi, [ms_btab]
    xor eax, eax
    mov ecx, MS_BORROWS * MS_BOR_SIZE / 8
    rep stosq
    mov rdi, [rbx + ASTNode.child2]
    call ms_stmt_list
    test rax, rax
    jnz .done
    xor edi, edi
    xor esi, esi
    call ms_sweep
.done:
    pop rbx
    ret

section .data
ms_mn_lea: db "lea"
; entries: length, class, text   (class: 1 keep, 2 mov, 3 xor, 4 dest-clobber)
ms_mn_table:
    db 3, 2, "mov"
    db 3, 3, "xor"
    db 3, 1, "cmp"
    db 4, 1, "test"
    db 3, 1, "nop"
    db 3, 1, "out"
    db 3, 1, "cli"
    db 3, 1, "sti"
    db 3, 1, "hlt"
    db 4, 1, "push"
    db 4, 1, "lgdt"
    db 4, 1, "lidt"
    db 3, 1, "jmp"
    db 2, 1, "je"
    db 3, 1, "jne"
    db 2, 1, "jl"
    db 3, 1, "jle"
    db 2, 1, "jg"
    db 3, 1, "jge"
    db 2, 1, "jz"
    db 3, 1, "jnz"
    db 2, 1, "ja"
    db 2, 1, "jb"
    db 3, 1, "jae"
    db 3, 1, "jbe"
    db 3, 4, "add"
    db 3, 4, "sub"
    db 3, 4, "and"
    db 2, 4, "or"
    db 3, 4, "shl"
    db 3, 4, "shr"
    db 3, 4, "sar"
    db 3, 4, "inc"
    db 3, 4, "dec"
    db 3, 4, "neg"
    db 3, 4, "not"
    db 3, 4, "lea"
    db 4, 4, "imul"
    db 3, 4, "rol"
    db 3, 4, "ror"
    db 0
