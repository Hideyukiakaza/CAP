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
%define MS_MAYBE      8          ; freed/moved on some paths only
%define MS_BORROWS    16
%define MS_BOR_SIZE   48

extern str_ncmp, print_err, print_err_bytes, sys_exit
extern print_node_line_suffix

global memsafe_check_fn, memsafe_prepare_program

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

ms_m_maybe:         db "' may already have been freed or moved on some path", 0
ms_h_maybe:         db "  hint: free or hand over the pointer on every path (or on none) before using, freeing or moving it again", 10, 0
ms_m_leakmaybe:     db "' is freed on some paths but leaks on others", 0
ms_h_leakmaybe:     db "  hint: free it on every path, or write 'defer free(p)' right after the null check", 10, 0
ms_m_full:          db "MemoryError: too many pointers are tracked in one function (limit 32)", 0
ms_h_full:          db "  hint: split the function so fewer heap pointers are live at once; untracked pointers would escape the safety checks", 10, 0
ms_m_inconsistent:  db "' is freed or handed over on some return paths but not on others", 0
ms_h_inconsistent:  db "  hint: a function must either always take ownership of a pointer argument or never; free it on every path (or none)", 10, 0
ms_m_freeborrow:    db "' is a borrow of, or points into, another pointer and cannot be freed itself", 0
ms_h_freeborrow:    db "  hint: free the owning pointer, not a pointer derived from it", 10, 0
ms_m_borrowconsume: db "' is lent as a borrow to a function that takes ownership of its argument (it frees or moves it)", 0
ms_h_borrowconsume: db "  hint: pass the pointer itself (give it away) or change the function so it only reads through the argument", 10, 0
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
    mov rdi, ms_m_full
    mov rsi, ms_empty
    xor edx, edx
    mov rcx, ms_empty
    mov r8, r14
    mov r9, ms_h_full
    jmp ms_fail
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
    cmp rax, MS_MAYBE
    je .maybe
    ret
.maybe:
    mov rdx, ms_m_maybe
    mov rcx, ms_h_maybe
    jmp ms_fail_entry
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
    cmp rax, AST_LIST_LIT
    je .container
    cmp rax, AST_STRUCT_LIT
    je .container
    cmp rax, AST_FIELD_INIT
    je .field_init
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
.container:                        ; [p, ...] / S{f: p}: ownership moves into the container
    mov r12, [rbx + ASTNode.child1]
.c_lp:
    test r12, r12
    jz .ret
    mov rdi, r12
    call ms_store_value
    mov r12, [r12 + ASTNode.next]
    jmp .c_lp
.field_init:
    mov rdi, [rbx + ASTNode.child1]
    call ms_store_value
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

; ms_store_value: rdi = expression stored into a container or field. A tracked
; pointer stored there is moved into it; anything else is scanned as usual.
ms_store_value:
    push rbx
    push r12
    mov rbx, rdi
    test rbx, rbx
    jz .out
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .scan
    mov rdi, rbx
    call ms_find_ident
    test rax, rax
    jz .out
    mov r12, rax
    mov rdi, r12
    mov rsi, rbx
    call ms_deref_check
    mov rdi, r12
    mov rsi, rbx
    call ms_check_movable
    cmp qword [r12 + 16], MS_DEFERRED
    je .defer
    mov qword [r12 + 16], MS_MOVED
    jmp .out
.defer:
    mov rdi, r12
    mov rsi, rbx
    mov rdx, ms_m_movedefer
    mov rcx, ms_h_movedefer
    jmp ms_fail_entry
.scan:
    mov rdi, rbx
    call ms_scan
.out:
    pop r12
    pop rbx
    ret

; ms_arith_alias: rdi = expression -> rax = tracked entry used as an operand of + or -
; (the result points into that block), or 0
ms_arith_alias:
    push rbx
    push r12
    mov rbx, rdi
    xor eax, eax
    test rbx, rbx
    jz .out
    cmp qword [rbx + ASTNode.type], AST_BIN_OP
    jne .out
    mov rcx, [rbx + ASTNode.val]
    test rcx, rcx
    jz .out
    cmp qword [rbx + ASTNode.val_len], 1
    jne .out
    cmp byte [rcx], '+'
    je .ok
    cmp byte [rcx], '-'
    jne .out
.ok:
    mov rdi, [rbx + ASTNode.child1]
    call ms_alias_operand
    test rax, rax
    jnz .out
    mov rdi, [rbx + ASTNode.child2]
    call ms_alias_operand
.out:
    pop r12
    pop rbx
    ret

ms_alias_operand:
    test rdi, rdi
    jz .no
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne ms_arith_alias
    jmp ms_find_ident_raw
.no:
    xor eax, eax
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
    mov rsi, [rdi + 24]
    test rsi, rsi
    jz .not_param
    cmp qword [rsi + ASTNode.type], AST_PARAM
    jne .not_param
    ; a parameter entry: record whether this return path still owns it or gave it away
    test r12, r12
    jnz .loop                      ; end of a loop iteration, not a return path
    cmp rax, MS_MAYBE
    je .leakmaybe
    cmp rax, MS_FREE
    je .loop
    lea rcx, [rbx - 1]
    mov edx, 1
    shl rdx, cl
    cmp rax, MS_UNCHECKED
    je .p_own
    cmp rax, MS_CHECKED
    je .p_own
    or [ms_ret_gone], rdx
    jmp .p_chk
.p_own:
    or [ms_ret_own], rdx
.p_chk:
    mov rcx, [ms_ret_own]
    and rcx, [ms_ret_gone]
    test rcx, rcx
    jz .loop
    mov rsi, [rdi + 24]
    mov rdx, ms_m_inconsistent
    mov rcx, ms_h_inconsistent
    jmp ms_fail_entry
.not_param:
    cmp rax, MS_MAYBE
    je .leakmaybe
    cmp rax, MS_UNCHECKED
    je .leak
    cmp rax, MS_CHECKED
    jne .loop
.leak:
    mov rsi, [rdi + 24]
    cmp qword [rsi + ASTNode.type], AST_PARAM
    je .loop                       ; a parameter still owned by the caller is not a leak
    cmp qword [memsafe_fix_mode], 0
    je .leak_err
    push rdi
    call ms_try_fix
    pop rdi
    test eax, eax
    jnz .loop                      ; fixed: free() inserted, entry now freed
    mov rsi, [rdi + 24]
.leak_err:
    mov rdx, ms_m_leak
    mov rcx, ms_h_leak
    test r12, r12
    jz .go
    mov rdx, ms_m_leakloop
    mov rcx, ms_h_leakloop
.go:
    jmp ms_fail_entry
.leakmaybe:
    mov rsi, [rdi + 24]
    mov rdx, ms_m_leakmaybe
    mov rcx, ms_h_leakmaybe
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
    cmp rcx, MS_MAYBE
    je .dmaybe
    cmp rcx, MS_NULL
    je .handled                  ; free(0) does nothing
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
.dmaybe:
    mov rdi, rax
    mov rsi, r13
    mov rdx, ms_m_maybe
    mov rcx, ms_h_maybe
    jmp ms_fail_entry
.dfree:
    mov rdi, rax
    mov rsi, r13
    mov rdx, ms_m_dfree
    mov rcx, ms_h_dfree
    jmp ms_fail_entry
.scan:
    cmp qword [r13 + ASTNode.type], AST_IDENT
    jne .scan2
    mov rsi, [r13 + ASTNode.val_len]
    mov rdi, [r13 + ASTNode.val]
    call ms_borrower_active
    test rax, rax
    jz .scan2
    mov rdi, ms_m_freeborrow
    mov rsi, [r13 + ASTNode.val]
    mov rdx, [r13 + ASTNode.val_len]
    mov rcx, ms_empty
    mov r8, r13
    mov r9, ms_h_freeborrow
    ; ms_fail prints prefix, name bytes and message: use the 'MemoryError: ' form
    mov rdi, ms_q1
    mov rcx, ms_m_freeborrow
    jmp ms_fail
.scan2:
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
    call ms_store_value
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
    cmp qword [r14 + 16], MS_FREED
    je .ret_bad
    cmp qword [r14 + 16], MS_MAYBE
    jne .ret_ok
.ret_bad:
    mov rdi, r14
    mov rsi, rbx
    call ms_deref_check
.ret_ok:
    mov rdi, r14
    mov rsi, rbx
    call ms_check_movable
    mov qword [r14 + 16], MS_ESCAPED
    jmp .ret_sweep
.ret_scan:
    mov rdi, [rbx + ASTNode.child1]
    call ms_scan
.ret_sweep:
    mov [ms_fix_ret], rbx
    xor edi, edi
    xor esi, esi
    call ms_sweep
    mov qword [ms_fix_ret], 0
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
    cmp qword [r12 + ASTNode.type], AST_CALL
    jne .vd_nocall
    mov rdi, r12
    call ms_sum_of_call
    test rax, rax
    jz .vd_nocall
    cmp qword [rax + 24], 0
    jne .vd_size_ok
.vd_nocall:
    mov rdi, r12
    call ms_borrow_info
    test rax, rax
    jnz .vd_borrow
    mov rdi, r12
    call ms_arith_alias
    test rax, rax
    jz .vd_plain
    mov rdx, rax                   ; q = p + k: q points into p's block, like a shared borrow
    mov eax, 1
    jmp .vd_borrow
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
    ; `p = 0` on a variable that also holds alloc() results: p is a known-null pointer here
    test r12, r12
    jz .no
    mov rdi, r12
    call ms_is_zero_lit
    test rax, rax
    jz .no
    mov rdi, [ms_cur_body]
    mov rsi, [rbx + ASTNode.val]
    mov rdx, [rbx + ASTNode.val_len]
    call ms_has_alloc_assign
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, rbx
    call ms_track
    test rax, rax
    jz .no
    mov qword [rax + 16], MS_NULL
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

; ms_join_state: edi = state on one path, esi = state on the other -> eax merged
ms_join_state:
    mov eax, edi
    cmp edi, esi
    je .ret
    cmp edi, MS_MAYBE
    je .ret
    mov eax, MS_MAYBE
    cmp esi, MS_MAYBE
    je .ret
    ; a null path owns nothing: the join is whatever the other path left
    cmp edi, MS_NULL
    jne .n1
    mov ecx, esi
    jmp .null_join
.n1:
    cmp esi, MS_NULL
    jne .n2
    mov ecx, edi
    jmp .null_join
.n2:
    mov ecx, edi
    call .cls
    mov r8d, eax
    mov ecx, esi
    call .cls
    mov r9d, eax
    cmp r8d, 1
    jne .a_not_owned
    cmp r9d, 1
    je .both_owned
    cmp r9d, 2
    je .maybe
    mov eax, edi                ; owned vs gone-ok: still must be freed
    ret
.a_not_owned:
    cmp r8d, 2
    jne .a_ok
    cmp r9d, 1
    je .maybe
    mov eax, edi                ; bad vs bad / bad vs ok: keep the stricter one
    cmp edi, MS_FREED
    je .ret
    cmp r9d, 2
    jne .ret
    cmp esi, MS_FREED
    jne .ret
    mov eax, esi
    ret
.a_ok:
    cmp r9d, 1
    jne .ok_other
    mov eax, esi
    ret
.ok_other:
    cmp r9d, 2
    jne .ok_ok
    mov eax, esi
    ret
.ok_ok:
    mov eax, MS_ESCAPED
    cmp edi, MS_ESCAPED
    je .ret
    cmp esi, MS_ESCAPED
    je .ret
    mov eax, MS_DEFERRED
    cmp edi, MS_DEFERRED
    je .ret
    cmp esi, MS_DEFERRED
    je .ret
    xor eax, eax
    ret
.both_owned:
    mov eax, MS_UNCHECKED
    cmp edi, MS_UNCHECKED
    je .ret
    cmp esi, MS_UNCHECKED
    je .ret
    cmp edi, MS_NULL
    je .ret
    cmp esi, MS_NULL
    je .ret
    mov eax, MS_CHECKED
.ret:
    ret
.maybe:
    mov eax, MS_MAYBE
    ret
.null_join:                     ; ecx = the other path's state
    mov eax, ecx
    cmp ecx, MS_CHECKED
    je .nj_maybe_null
    cmp ecx, MS_FREE
    jne .ret
    mov eax, MS_NULL
    ret
.nj_maybe_null:
    mov eax, MS_UNCHECKED       ; possibly null and otherwise still owned
    ret
.cls:                           ; ecx = state -> eax class (1 owned, 2 gone-bad, 3 gone-ok)
    mov eax, 1
    cmp ecx, MS_UNCHECKED
    je .cls_ret
    cmp ecx, MS_CHECKED
    je .cls_ret
    cmp ecx, MS_NULL
    je .cls_ret
    mov eax, 2
    cmp ecx, MS_FREED
    je .cls_ret
    cmp ecx, MS_MOVED
    je .cls_ret
    mov eax, 3
.cls_ret:
    ret

; ms_join: rdi = snapshot of the other path's end state; the live table (this
; path's end state) becomes the join of both. Entries seen on one path only are kept.
ms_join:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, [r12]
    xor ebx, ebx
.lp:
    cmp rbx, r13
    jae .done
    mov rax, rbx
    shl rax, 5
    lea r14, [r12 + 8 + rax]
    cmp qword [r14 + 16], MS_FREE
    je .nx
    mov rdi, [r14]
    mov rsi, [r14 + 8]
    call ms_find
    test rax, rax
    jz .append
    mov edi, [rax + 16]
    mov esi, [r14 + 16]
    push rax
    call ms_join_state
    mov ecx, eax
    pop rax
    mov [rax + 16], rcx
    jmp .nx
.append:
    mov rcx, [ms_count]
    cmp rcx, MS_ENTRIES
    jae .nx
    inc qword [ms_count]
    shl rcx, 5
    lea rax, [ms_tab]
    add rax, rcx
    mov rcx, [r14]
    mov [rax], rcx
    mov rcx, [r14 + 8]
    mov [rax + 8], rcx
    mov rcx, [r14 + 16]
    mov [rax + 16], rcx
    mov rcx, [r14 + 24]
    mov [rax + 24], rcx
.nx:
    inc rbx
    jmp .lp
.done:
    pop r14
    pop r13
    pop r12
    pop rbx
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
    test r15, r15
    jnz .restore_then
    ; both paths fall through (or there is no else): join their end states
    lea rdi, [rsp + MS_SNAP_SIZE]
    call ms_join
    jmp .ret_flag
.restore_then:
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
    cmp qword [memsafe_fix_mode], 0
    je .over_err
    push rax
    mov rdi, rax
    mov rsi, rbx
    call ms_try_fix_over
    mov ecx, eax
    pop rax
    test ecx, ecx
    jz .over_err
    mov qword [rax + 16], MS_FREE
    jmp .ok
.over_err:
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
    ; a borrow cannot be handed to a function that takes ownership (frees/moves it)
    mov rdi, rbx
    call ms_sum_of_call
    test rax, rax
    jz .bor_ok
    mov r8, rax
    mov rdi, rbx
    mov rsi, r13
    call ms_arg_pos
    mov ecx, eax
    mov rax, [r8 + 16]
    shr rax, cl
    test eax, 1
    jz .bor_ok
    mov rdi, r15
    mov rsi, r13
    mov rdx, ms_m_borrowconsume
    mov rcx, ms_h_borrowconsume
    jmp ms_fail_entry
.bor_ok:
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
    ; a callee that only borrows this parameter does not take ownership
    mov rdi, rbx
    call ms_sum_of_call
    test rax, rax
    jz .bv_move
    mov r14, rax
    mov rdi, rbx
    mov rsi, r13
    call ms_arg_pos
    mov ecx, eax
    mov rax, [r14 + 16]
    shr rax, cl
    test eax, 1
    jz .next
.bv_move:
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
    cmp r8, MS_MAYBE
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
; ===========================================================================
; Cross-function ownership summaries
; For every function and each parameter: does the callee take ownership of the
; pointer (frees it, hands it on, stores or returns it) or only borrow it (reads
; through it, compares it, prints it, or never mentions it)? And does a function
; return an owned alloc()? Callers use this so passing a pointer to a function
; that only borrows it no longer counts as a move (the caller must still free it),
; and so `q = make()` is tracked like `q = alloc(...)`.
; ===========================================================================
%define MS_SUMS       128
%define MS_SUM_SIZE   32               ; name ptr, len, consume mask, returns-owned

section .data
ms_s_len:    db "len"
ms_s_int:    db "int"
ms_s_float:  db "float"
ms_s_str:    db "str"
ms_s_fstr:   db "fstring"
ms_s_abs:    db "abs"

section .bss
alignb 8
ms_sums:     resb MS_SUMS * MS_SUM_SIZE
ms_nsums:    resq 1
ms_ps_name:  resq 1
ms_ps_len:   resq 1
ms_ret_own:  resq 1
ms_cur_body: resq 1
ms_ret_gone: resq 1

section .text

; rdi=ptr a, rsi=len, rdx=ptr b -> rax 1 if equal for len bytes
ms_str_eq:
    xor eax, eax
    xor ecx, ecx
.lp:
    cmp rcx, rsi
    jae .yes
    mov r8b, [rdi + rcx]
    cmp r8b, [rdx + rcx]
    jne .no
    inc rcx
    jmp .lp
.yes:
    mov eax, 1
.no:
    ret

; rdi = CALL node -> rax summary entry of the callee or 0
ms_sum_of_call:
    mov rsi, [rdi + ASTNode.val_len]
    mov rdx, [rdi + ASTNode.val]
    jmp ms_sum_lookup

; rdx = name ptr, rsi = len -> rax entry or 0
ms_sum_lookup:
    push rbx
    push r12
    push r13
    mov r12, rdx
    mov r13, rsi
    xor ebx, ebx
.lp:
    cmp rbx, [ms_nsums]
    jae .none
    mov rax, rbx
    shl rax, 5
    lea rcx, [ms_sums]
    add rax, rcx
    cmp [rax + 8], r13
    jne .nx
    push rax
    mov rdi, r12
    mov rsi, r13
    mov rdx, [rax]
    call ms_str_eq
    mov rcx, rax
    pop rax
    test rcx, rcx
    jnz .done
.nx:
    inc rbx
    jmp .lp
.none:
    xor eax, eax
.done:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = CALL node, rsi = argument node -> eax position of the argument
ms_arg_pos:
    mov rax, [rdi + ASTNode.child1]
    xor ecx, ecx
.lp:
    test rax, rax
    jz .r
    cmp rax, rsi
    je .r
    inc ecx
    mov rax, [rax + ASTNode.next]
    jmp .lp
.r:
    mov eax, ecx
    ret

; rdi = CALL node -> eax 1 if it is a call to a value builtin that cannot take ownership
ms_is_valuefn:
    push rbx
    mov rbx, rdi
    mov rsi, ms_s_len
    mov edx, 3
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_int
    mov edx, 3
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_float
    mov edx, 5
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_str
    mov edx, 3
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_fstr
    mov edx, 7
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    mov rsi, ms_s_abs
    mov edx, 3
    call ms_is_name
    test rax, rax
    jnz .yes
    mov rdi, rbx
    call ms_is_benign
    pop rbx
    ret
.yes:
    mov eax, 1
    pop rbx
    ret

; rdi = node. Mentions of the parameter named [ms_ps_name]:
;   bit0 consumed (freed / handed to a consuming callee), bit1 escaped (aliased,
;   returned, stored, used in arithmetic), bit2 only borrowed (deref, compare, print)
ms_ps:
    test rdi, rdi
    jnz .go
    xor eax, eax
    ret
.go:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_INDEX
    je .deref
    cmp rax, AST_FIELD_ACCESS
    je .deref
    cmp rax, AST_CALL
    je .call
    cmp rax, AST_BIN_OP
    je .binop
    cmp rax, AST_UN_OP
    je .unop
    jmp .generic
.ident:
    mov rdi, rbx
    call ms_ps_is_param
    shl eax, 1                  ; bare mention of the parameter = escape (bit1)
    jmp .out
.deref:
    xor r12d, r12d
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_is_param_ident
    test eax, eax
    jz .d_other
    mov r12d, 4
    jmp .d_rest
.d_other:
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_list
    or r12d, eax
.d_rest:
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_list
    or eax, r12d
    jmp .out
.unop:
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_is_param_ident
    test eax, eax
    jz .generic
    mov eax, 4                  ; &p, &mut p, -p: reading the value only
    jmp .out
.binop:                         ; arithmetic and comparisons only read their operands
.cmp:
    xor r12d, r12d
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_is_param_ident
    test eax, eax
    jz .c1
    or r12d, 4
    jmp .c2
.c1:
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_list
    or r12d, eax
.c2:
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_is_param_ident
    test eax, eax
    jz .c2b
    or r12d, 4
    jmp .cd
.c2b:
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_list
    or r12d, eax
.cd:
    mov eax, r12d
    jmp .out
.call:
    xor r12d, r12d
    mov r13, [rbx + ASTNode.child1]
.a_lp:
    test r13, r13
    jz .a_done
    mov rdi, r13
    call ms_ps_is_param_ident
    test eax, eax
    jz .a_other
    ; the parameter is passed directly: consumed or borrowed depending on callee
    mov rdi, rbx
    mov rsi, ms_s_free
    mov edx, 4
    call ms_is_name
    test rax, rax
    jnz .a_consume
    mov rdi, rbx
    call ms_is_valuefn
    test eax, eax
    jnz .a_borrow
    mov rdi, rbx
    call ms_sum_of_call
    test rax, rax
    jz .a_consume               ; unknown callee: assume it takes ownership
    mov r14, rax
    mov rdi, rbx
    mov rsi, r13
    call ms_arg_pos
    mov ecx, eax
    mov rax, [r14 + 16]
    shr rax, cl
    test eax, 1
    jnz .a_consume
.a_borrow:
    or r12d, 4
    jmp .a_next
.a_consume:
    or r12d, 1
    jmp .a_next
.a_other:
    mov rdi, r13
    call ms_ps
    or r12d, eax
.a_next:
    mov r13, [r13 + ASTNode.next]
    jmp .a_lp
.a_done:
    mov eax, r12d
    jmp .out
.generic:
    xor r12d, r12d
    mov rdi, [rbx + ASTNode.child1]
    call ms_ps_list
    or r12d, eax
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_list
    or r12d, eax
    mov rdi, [rbx + ASTNode.child3]
    call ms_ps_list
    or eax, r12d
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = first node of a chain -> OR of ms_ps over the chain
ms_ps_list:
    push rbx
    push r12
    mov rbx, rdi
    xor r12d, r12d
.lp:
    test rbx, rbx
    jz .done
    mov rdi, rbx
    call ms_ps
    or r12d, eax
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.done:
    mov eax, r12d
    pop r12
    pop rbx
    ret

; rdi = node -> eax 1 if it is an identifier named like the parameter being scanned
ms_ps_is_param_ident:
    test rdi, rdi
    jz ms_ps_is_param.no
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne ms_ps_is_param.no
ms_ps_is_param:
    mov rax, [rdi + ASTNode.val_len]
    cmp rax, [ms_ps_len]
    jne .no
    mov rsi, rax
    mov rdx, [ms_ps_name]
    mov rdi, [rdi + ASTNode.val]
    jmp ms_str_eq
.no:
    xor eax, eax
    ret

; rdi = FN_DECL, rsi = summary entry: recompute the consume mask; returns eax 1 if changed
ms_sum_update:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12, rsi
    xor r13d, r13d              ; param index
    xor r14d, r14d              ; new mask
    mov rax, [rbx + ASTNode.child1]
.pl:
    test rax, rax
    jz .pd
    cmp r13d, 8
    jae .pd
    push rax
    mov rcx, [rax + ASTNode.val]
    mov [ms_ps_name], rcx
    mov rcx, [rax + ASTNode.val_len]
    mov [ms_ps_len], rcx
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_list
    pop r8
    test eax, 3
    jz .borrow
    mov eax, 1
    mov ecx, r13d
    shl eax, cl
    or r14d, eax
.borrow:
    inc r13d
    mov rax, [r8 + ASTNode.next]
    jmp .pl
.pd:
    ; params beyond those present stay "consumed" bits clear; keep unused bits set
    or r14, [r12 + 16]           ; monotone: never forget consumption evidence
    mov rax, [r12 + 16]
    xor ecx, ecx
    cmp rax, r14
    je .same
    mov ecx, 1
    mov [r12 + 16], r14
.same:
    mov eax, ecx
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = FN_DECL body statements, rsi = name ptr, rdx = len -> eax 1 if some
; `name = alloc(...)` / `name = <call to a returns-owned fn>` exists
ms_has_alloc_assign:
    test rdi, rdi
    jnz .go
    xor eax, eax
    ret
.go:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    cmp qword [rbx + ASTNode.type], AST_VAR_DECL
    jne .rec
    cmp [rbx + ASTNode.val_len], r13
    jne .rec
    mov rdi, [rbx + ASTNode.val]
    mov rsi, r13
    mov rdx, r12
    call ms_str_eq
    test rax, rax
    jz .rec
    mov rax, [rbx + ASTNode.child1]
    test rax, rax
    jz .rec
    cmp qword [rax + ASTNode.type], AST_ALLOC
    je .yes
    cmp qword [rax + ASTNode.type], AST_CALL
    jne .rec
    mov rdi, rax
    call ms_sum_of_call
    test rax, rax
    jz .rec
    cmp qword [rax + 24], 0
    jne .yes
.rec:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    mov rdx, r13
    call ms_haa_list
    test eax, eax
    jnz .out
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    mov rdx, r13
    call ms_haa_list
    test eax, eax
    jnz .out
    mov rdi, [rbx + ASTNode.child3]
    mov rsi, r12
    mov rdx, r13
    call ms_haa_list
    jmp .out
.yes:
    mov eax, 1
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

ms_haa_list:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
.lp:
    test rbx, rbx
    jz .no
    mov rdi, rbx
    mov rsi, r12
    mov rdx, r13
    call ms_has_alloc_assign
    test eax, eax
    jnz .out
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.no:
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = node (walks the whole body), rsi = FN_DECL body root -> eax 1 if some
; `return name` returns a pointer that came from alloc()
ms_ret_walk:
    test rdi, rdi
    jnz .go
    xor eax, eax
    ret
.go:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, rsi
    cmp qword [rbx + ASTNode.type], AST_RETURN
    jne .rec
    mov rax, [rbx + ASTNode.child1]
    test rax, rax
    jz .rec
    cmp qword [rax + ASTNode.type], AST_IDENT
    jne .rec
    mov rdi, r12
    mov rsi, [rax + ASTNode.val]
    mov rdx, [rax + ASTNode.val_len]
    call ms_has_alloc_assign
    test eax, eax
    jnz .out
.rec:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    call ms_rw_list
    test eax, eax
    jnz .out
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    call ms_rw_list
    test eax, eax
    jnz .out
    mov rdi, [rbx + ASTNode.child3]
    mov rsi, r12
    call ms_rw_list
.out:
    pop r13
    pop r12
    pop rbx
    ret

ms_rw_list:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
.lp:
    test rbx, rbx
    jz .no
    mov rdi, rbx
    mov rsi, r12
    call ms_ret_walk
    test eax, eax
    jnz .out
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.no:
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret

; rdi = program root. Computes the summaries (a few rounds reach the fixpoint).
memsafe_prepare_program:
    push rbx
    push r12
    push r13
    push r14
    mov r14, rdi
    mov qword [ms_nsums], 0
    mov rbx, [r14 + ASTNode.child1]
.reg:
    test rbx, rbx
    jz .regd
    cmp qword [rbx + ASTNode.type], AST_FN_DECL
    jne .reg_nx
    mov rcx, [ms_nsums]
    cmp rcx, MS_SUMS
    jae .regd
    inc qword [ms_nsums]
    shl rcx, 5
    lea rax, [ms_sums]
    add rax, rcx
    mov rcx, [rbx + ASTNode.val]
    mov [rax], rcx
    mov rcx, [rbx + ASTNode.val_len]
    mov [rax + 8], rcx
    mov qword [rax + 16], 0      ; start: every parameter is borrowed; evidence only adds consumption
    mov qword [rax + 24], 0
.reg_nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .reg
.regd:
    mov r13d, 6
.round:
    xor r12d, r12d               ; changed?
    mov rbx, [r14 + ASTNode.child1]
.fl:
    test rbx, rbx
    jz .rd
    cmp qword [rbx + ASTNode.type], AST_FN_DECL
    jne .fl_nx
    mov rdx, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call ms_sum_lookup
    test rax, rax
    jz .fl_nx
    push rax
    mov rdi, rbx
    mov rsi, rax
    call ms_sum_update
    or r12d, eax
    pop rcx
    ; returns-owned?
    push rcx
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, [rbx + ASTNode.child2]
    call ms_ret_walk
    pop rcx
    cmp [rcx + 24], rax
    je .fl_nx
    mov [rcx + 24], rax
    mov r12d, 1
.fl_nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .fl
.rd:
    test r12d, r12d
    jz .done
    dec r13d
    jnz .round
.done:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret


; ===========================================================================
; --fix-memory: insert the missing free() calls instead of rejecting
; Only leaks are fixable (a pointer still owned when a path ends): the compiler adds
; `free(p)` before the `return`, at the end of the block that allocated it, or before
; the assignment that would overwrite it. Use-after-free, double free, moves, nulls and
; inconsistent ownership are never rewritten: they stay errors. After fixing, the
; whole program is checked again with fixing off.
; ===========================================================================
section .data
ms_n_pre:   db "note: --fix-memory inserted free(", 0
ms_n_ret:   db ") before this return: the pointer was still owned on this path", 0
ms_n_end:   db ") at the end of the block that allocated it: it was never freed", 0
ms_n_over:  db ") before the pointer is overwritten", 0

section .bss
global memsafe_fix_mode, ms_nfix
memsafe_fix_mode: resq 1
ms_nfix:          resq 1
ms_fix_ret:       resq 1
ms_mn_name:       resq 1
ms_mn_len:        resq 1

section .text
extern create_ast_node

; rdi=name ptr, rsi=len, rdx=msg2, rcx=node
ms_note:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    mov r14, rdx
    mov rbx, rcx
    mov rsi, ms_n_pre
    call print_err
    mov rsi, r12
    mov rdx, r13
    call print_err_bytes
    mov rsi, r14
    call print_err
    mov rdi, rbx
    call print_node_line_suffix
    mov rsi, ms_nl
    call print_err
    inc qword [ms_nfix]
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi=expr, rsi=name ptr, rdx=len -> eax 1 if the expression mentions the identifier
ms_expr_mentions:
    mov [ms_mn_name], rsi
    mov [ms_mn_len], rdx
    jmp ms_mn_node

ms_mn_node:
    test rdi, rdi
    jnz .go
    xor eax, eax
    ret
.go:
    push rbx
    push r12
    mov rbx, rdi
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_BIN_OP
    je .rec
    cmp rax, AST_UN_OP
    je .rec
    cmp rax, AST_CALL
    je .rec
    cmp rax, AST_INDEX
    je .rec
    cmp rax, AST_FIELD_ACCESS
    je .rec
    cmp rax, AST_TERNARY
    je .rec
    cmp rax, AST_LIST_LIT
    je .rec
    cmp rax, AST_STRUCT_LIT
    je .rec
    cmp rax, AST_FIELD_INIT
    je .rec
    cmp rax, AST_ALLOC
    je .rec
    xor eax, eax
    jmp .out
.ident:
    xor eax, eax
    mov rcx, [ms_mn_len]
    cmp [rbx + ASTNode.val_len], rcx
    jne .out
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [ms_mn_name]
    mov rdx, rcx
    call str_ncmp
    test rax, rax
    setz al
    movzx eax, al
    jmp .out
.rec:
    xor r12d, r12d
    mov rdi, [rbx + ASTNode.child1]
    call ms_mn_chain
    or r12d, eax
    mov rdi, [rbx + ASTNode.child2]
    call ms_mn_chain
    or r12d, eax
    mov rdi, [rbx + ASTNode.child3]
    call ms_mn_chain
    or eax, r12d
.out:
    pop r12
    pop rbx
    ret

ms_mn_chain:
    push rbx
    push r12
    mov rbx, rdi
    xor r12d, r12d
.lp:
    test rbx, rbx
    jz .d
    mov rdi, rbx
    call ms_mn_node
    or r12d, eax
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.d:
    mov eax, r12d
    pop r12
    pop rbx
    ret

; rdi=name ptr, rsi=len, rdx=line -> rax = new EXPR_STMT node `free(name)`
ms_make_free_stmt:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    mov r14, rdx
    mov rdi, AST_IDENT
    call create_ast_node
    mov [rax + ASTNode.val], r12
    mov [rax + ASTNode.val_len], r13
    mov [rax + ASTNode.line], r14
    mov rbx, rax                ; the identifier
    mov rdi, AST_CALL
    call create_ast_node
    mov qword [rax + ASTNode.val], ms_s_free
    mov qword [rax + ASTNode.val_len], 4
    mov [rax + ASTNode.line], r14
    mov [rax + ASTNode.child1], rbx
    mov rbx, rax                ; the call
    mov rdi, AST_EXPR_STMT
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.line], r14
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = statement node, rsi = new statement: the new one now runs immediately before `stmt`.
; (The node keeps its identity and position: its old content moves to a fresh node after it.)
ms_insert_before:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    mov rdi, [rbx + ASTNode.type]
    call create_ast_node
    push rax
    mov rdi, rax
    mov rsi, rbx
    mov ecx, ASTNode_size / 8
    rep movsq                   ; tmp = copy of stmt (next pointer included)
    pop rax
    mov rcx, [r12 + ASTNode.type]
    mov [rbx + ASTNode.type], rcx
    mov rcx, [r12 + ASTNode.child1]
    mov [rbx + ASTNode.child1], rcx
    mov qword [rbx + ASTNode.child2], 0
    mov qword [rbx + ASTNode.child3], 0
    mov qword [rbx + ASTNode.val], 0
    mov qword [rbx + ASTNode.val_len], 0
    mov qword [rbx + ASTNode.extra], 0
    mov qword [rbx + ASTNode.ty], 0
    mov [rbx + ASTNode.next], rax
    pop r12
    pop rbx
    ret

; rdi = first node of a statement chain, rsi = target statement -> rax = head of the chain
; that contains target (searching nested blocks), or 0
ms_find_chain:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    mov rbx, rdi
.lp:
    test rbx, rbx
    jz .none
    cmp rbx, r13
    je .found
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_BLOCK
    je .c1
    cmp rax, AST_ELSE
    je .c1
    cmp rax, AST_LOOP
    je .c1
    cmp rax, AST_IF
    je .ifc
    cmp rax, AST_ELIF
    je .ifc
    cmp rax, AST_FOR
    je .c2
    cmp rax, AST_WHILE
    je .c2
    cmp rax, AST_FN_DECL
    je .c2
    jmp .nx
.c1:
    mov rdi, [rbx + ASTNode.child1]
    jmp .sub
.c2:
    mov rdi, [rbx + ASTNode.child2]
    jmp .sub
.ifc:
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r13
    call ms_find_chain
    test rax, rax
    jnz .out
    mov rdi, [rbx + ASTNode.child3]
.sub:
    mov rsi, r13
    call ms_find_chain
    test rax, rax
    jnz .out
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.found:
    mov rax, r12
    jmp .out
.none:
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = leaking entry -> eax 1 if a free() was inserted and the entry is now freed
ms_try_fix:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    cmp qword [memsafe_fix_mode], 0
    je .no
    mov rax, [rbx + 16]
    cmp rax, MS_UNCHECKED
    je .ok_state
    cmp rax, MS_CHECKED
    jne .no                     ; maybe-freed and friends are bugs to report, not to patch
.ok_state:
    mov r12, [rbx + 24]         ; the allocation statement
    test r12, r12
    jz .no
    cmp qword [r12 + ASTNode.type], AST_PARAM
    je .no
    mov r13, [ms_fix_ret]
    test r13, r13
    jz .block_end
    ; --- a return statement: free just before it, unless the returned value uses the pointer
    mov rdi, [r13 + ASTNode.child1]
    mov rsi, [rbx]
    mov rdx, [rbx + 8]
    call ms_expr_mentions
    test eax, eax
    jnz .no
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, [r13 + ASTNode.line]
    call ms_make_free_stmt
    mov rdi, r13
    mov rsi, rax
    call ms_insert_before
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, ms_n_ret
    mov rcx, r13
    call ms_note
    jmp .fixed
.block_end:
    ; --- end of the block that allocated it (a branch, a loop body or the function)
    mov rdi, [ms_cur_body]
    mov rsi, r12
    call ms_find_chain
    test rax, rax
    jz .no
    mov r14, rax
.last:
    mov rcx, [r14 + ASTNode.next]
    test rcx, rcx
    jz .at_end
    mov r14, rcx
    jmp .last
.at_end:
    mov rax, [r14 + ASTNode.type]
    cmp rax, AST_RETURN
    je .no                      ; the block already ends the path: the leak is elsewhere
    cmp rax, AST_BREAK
    je .no
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, [r12 + ASTNode.line]
    call ms_make_free_stmt
    mov [r14 + ASTNode.next], rax
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, ms_n_end
    mov rcx, r12
    call ms_note
.fixed:
    mov qword [rbx + 16], MS_FREED
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = entry about to be overwritten, rsi = the assigning VAR_DECL -> eax 1 if fixed
ms_try_fix_over:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    cmp qword [memsafe_fix_mode], 0
    je .no
    cmp qword [r12 + ASTNode.type], AST_VAR_DECL
    jne .no
    mov rdi, [r12 + ASTNode.child1]
    mov rsi, [rbx]
    mov rdx, [rbx + 8]
    call ms_expr_mentions
    test eax, eax
    jnz .no
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, [r12 + ASTNode.line]
    call ms_make_free_stmt
    mov rdi, r12
    mov rsi, rax
    call ms_insert_before
    mov rdi, [rbx]
    mov rsi, [rbx + 8]
    mov rdx, ms_n_over
    mov rcx, r12
    call ms_note
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret


; memsafe_check_fn: rdi = AST_FN_DECL
; ---------------------------------------------------------------------------
memsafe_check_fn:
    push rbx
    mov rbx, rdi
    mov qword [ms_count], 0
    mov qword [ms_depth], 0
    mov qword [ms_ret_own], 0
    mov rax, [rbx + ASTNode.child2]
    mov [ms_cur_body], rax
    mov qword [ms_ret_gone], 0
    lea rdi, [ms_btab]
    xor eax, eax
    mov ecx, MS_BORROWS * MS_BOR_SIZE / 8
    rep stosq
    ; parameters this function frees or hands on are tracked like owned pointers
    push r12
    mov r12, [rbx + ASTNode.child1]
.seed:
    test r12, r12
    jz .seeded
    mov rcx, [r12 + ASTNode.val]
    mov [ms_ps_name], rcx
    mov rcx, [r12 + ASTNode.val_len]
    mov [ms_ps_len], rcx
    mov rdi, [rbx + ASTNode.child2]
    call ms_ps_list
    test eax, 1
    jz .seed_nx
    mov rdi, [r12 + ASTNode.val]
    mov rsi, [r12 + ASTNode.val_len]
    mov rdx, r12
    call ms_track
    test rax, rax
    jz .seed_nx
    mov qword [rax + 16], MS_CHECKED
.seed_nx:
    mov r12, [r12 + ASTNode.next]
    jmp .seed
.seeded:
    pop r12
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
