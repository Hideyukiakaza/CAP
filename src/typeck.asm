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

; src/typeck.asm - Phase 1 of tag removal: whole-program static type inference.
;
; No annotations are required. Types flow from literals, operators, returns and
; call sites; the pass iterates to a fixpoint. input() starts as TY_INPUT and is
; resolved by how its value is used (numeric op -> int/float, '+' with a string
; -> str); anything still unresolved defaults to str. A parameter called with two
; different concrete types becomes TY_POLY, which Phase 2 monomorphizes.
;
; Phase 1 is analysis only: it fills ASTNode.ty and serves --dump-types.
; Codegen is unchanged, and conflicts are reported, not yet fatal.

%include "src/ast.inc"

global tc_saw_input, typecheck_program, dump_types, tc_fn_find, tc_fn_tab, tc_fn_count
extern print_str, print_num, sys_write, monomorphize_program

%define MAX_FNS     128
%define MAX_VARS    2048
%define MAX_PARAMS  8
%define MAX_PASSES  16

; fn entry: node, name, len, ret, nparams, ptypes[8]
%define FN_NODE   0
%define FN_NAME   8
%define FN_LEN    16
%define FN_RET    24
%define FN_NP     32
%define FN_PT     40
%define FN_PP     (40 + MAX_PARAMS*8)   ; previous pass's param types
%define FN_SIZE   (40 + MAX_PARAMS*16)

; var entry: owner, name, len, type
%define V_OWN     0
%define V_NAME    8
%define V_LEN     16
%define V_TY      24
%define V_SIZE    32

section .data
s_input:   db "input"
s_len:     db "len"
s_print:   db "print"
s_int:     db "int"
s_float:   db "float"
s_str:     db "str"
s_fstring: db "fstring"

ty_names:  dq t0, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13
t0:  db "unknown", 0
t1:  db "int", 0
t2:  db "float", 0
t3:  db "str", 0
t4:  db "bool", 0
t5:  db "list", 0
t6:  db "dict", 0
t7:  db "struct", 0
t8:  db "void", 0
t9:  db "str (input, no numeric use)", 0
t10: db "poly (monomorphize)", 0
t11: db "ptr", 0
t12: db "CONFLICT", 0
t13: db "dyn (runtime-decided input)", 0

d_fn:     db "fn ", 0
d_top:    db "<top level>", 10, 0
d_arrow:  db " -> ", 0
d_lp:     db "(", 0
d_rp:     db ")", 0
d_colon:  db ": ", 0
d_comma:  db ", ", 0
d_ind:    db "  ", 0
d_nl:     db 10, 0
d_passes: db "-- fixpoint after ", 0
d_pass2:  db " pass(es), conflicts: ", 0

section .bss
tc_fn_tab:    resb FN_SIZE * MAX_FNS
tc_fn_count:  resq 1
var_tab:   resb V_SIZE * MAX_VARS
var_count: resq 1
cur_fn:    resq 1
changed:   resq 1
passes:    resq 1
conflicts: resq 1
tc_saw_input: resq 1       ; program calls input(): its values are runtime-checked

section .text

; ---------------------------------------------------------------- helpers
; rdi=p1 rsi=l1 rdx=p2 rcx=l2 -> rax 1 if equal
tc_name_eq:
    xor rax, rax
    cmp rsi, rcx
    jne .no
    test rsi, rsi
    jz .yes
    push rbx
    xor r8, r8
.lp:
    mov bl, [rdi + r8]
    cmp bl, [rdx + r8]
    jne .no_pop
    inc r8
    cmp r8, rsi
    jb .lp
    pop rbx
.yes:
    mov rax, 1
    ret
.no_pop:
    pop rbx
.no:
    xor rax, rax
    ret

; call node rdi, literal name rsi, len rdx -> rax 1 if callee name matches
tc_callee_is:
    mov rcx, rdx
    mov rdx, rsi
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    jmp tc_name_eq

tc_is_num:                      ; rdi=type -> rax 1 if int/float
    xor rax, rax
    cmp rdi, TY_INT
    je .y
    cmp rdi, TY_FLOAT
    jne .n
.y: mov rax, 1
.n: ret

; join for variables / returns: rdi=a rsi=b -> rax
tc_join:
    mov rax, rsi
    test rdi, rdi
    jz .r
    mov rax, rdi
    test rsi, rsi
    jz .r
    cmp rdi, rsi
    je .r
    cmp rdi, TY_CONFLICT
    je .r
    mov rax, rsi
    cmp rsi, TY_CONFLICT
    je .r
    mov rax, TY_DYN
    cmp rdi, TY_DYN
    je .r
    cmp rsi, TY_DYN
    je .r
    cmp rdi, TY_POLY
    je .poly
    cmp rsi, TY_POLY
    je .poly
    cmp rdi, TY_INPUT           ; input meets a concrete use -> that use
    je .r
    mov rax, rdi
    cmp rsi, TY_INPUT
    je .r
    ; int + float widen to float
    mov rax, TY_FLOAT
    cmp rdi, TY_INT
    jne .c1
    cmp rsi, TY_FLOAT
    je .r
.c1:
    cmp rdi, TY_FLOAT
    jne .conf
    cmp rsi, TY_INT
    je .r
.conf:
    mov rax, TY_CONFLICT
.r: ret
.poly:
    mov rax, TY_POLY
    ret

; join for parameters: different concrete types -> POLY
tc_pjoin:
    mov rax, rsi
    test rdi, rdi
    jz .r
    mov rax, rdi
    test rsi, rsi
    jz .r
    cmp rdi, rsi
    je .r
    cmp rdi, TY_INPUT
    je .take_b
    cmp rsi, TY_INPUT
    je .r
    mov rax, TY_POLY
.r: ret
.take_b:
    mov rax, rsi
    ret

; rdi=name rsi=len -> rax fn entry or 0
tc_fn_find:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    lea rbx, [tc_fn_tab]
    mov r14, [tc_fn_count]
.lp:
    test r14, r14
    jz .none
    mov rdi, r12
    mov rsi, r13
    mov rdx, [rbx + FN_NAME]
    mov rcx, [rbx + FN_LEN]
    call tc_name_eq
    test rax, rax
    jnz .found
    add rbx, FN_SIZE
    dec r14
    jmp .lp
.found:
    mov rax, rbx
    jmp .out
.none:
    xor rax, rax
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi=name rsi=len -> rax var entry (in cur_fn scope) or 0
tc_var_find:
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    lea rbx, [var_tab]
    mov r14, [var_count]
.lp:
    test r14, r14
    jz .none
    mov rax, [rbx + V_OWN]
    cmp rax, [cur_fn]
    jne .nx
    mov rdi, r12
    mov rsi, r13
    mov rdx, [rbx + V_NAME]
    mov rcx, [rbx + V_LEN]
    call tc_name_eq
    test rax, rax
    jnz .found
.nx:
    add rbx, V_SIZE
    dec r14
    jmp .lp
.found:
    mov rax, rbx
    jmp .out
.none:
    xor rax, rax
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi=name rsi=len -> rax var entry, created if missing (0 if table full)
tc_var_get:
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    call tc_var_find
    test rax, rax
    jnz .out
    mov rcx, [var_count]
    cmp rcx, MAX_VARS
    jae .out
    imul rax, rcx, V_SIZE
    lea rax, [var_tab + rax]
    mov rdx, [cur_fn]
    mov [rax + V_OWN], rdx
    mov [rax + V_NAME], r12
    mov [rax + V_LEN], r13
    mov qword [rax + V_TY], TY_UNKNOWN
    inc qword [var_count]
.out:
    pop r13
    pop r12
    ret

; rdi=name rsi=len rdx=type : join into var
tc_var_join:
    push rbx
    push r12
    mov r12, rdx
    call tc_var_get
    test rax, rax
    jz .out
    mov rbx, rax
    mov rdi, [rbx + V_TY]
    mov rsi, r12
    call tc_join
    cmp rax, [rbx + V_TY]
    je .out
    mov [rbx + V_TY], rax
    mov qword [changed], 1
.out:
    pop r12
    pop rbx
    ret

; rdi=name rsi=len rdx=type : overwrite (params)
tc_var_force:
    push r12
    mov r12, rdx
    call tc_var_get
    test rax, rax
    jz .out
    cmp [rax + V_TY], r12
    je .out
    mov [rax + V_TY], r12
    mov qword [changed], 1
.out:
    pop r12
    ret

; rdi=expr node rsi=type : if an ident still holds TY_INPUT, resolve it to type
tc_refine:
    test rdi, rdi
    jz .out
    push rbx
    push r12
    mov r12, rsi
    mov rbx, rdi
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .ret
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_var_find
    test rax, rax
    jz .ret
    cmp qword [rax + V_TY], TY_INPUT
    jne .ret
    mov [rax + V_TY], r12
    mov qword [changed], 1
.ret:
    pop r12
    pop rbx
.out:
    ret

; ------------------------------------------------------------- expressions
; rdi=node -> rax type, also stored in node.ty
tc_expr:
    test rdi, rdi
    jnz .go
    xor rax, rax
    ret
.go:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_LITERAL
    je .lit
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_BIN_OP
    je .binop
    cmp rax, AST_UN_OP
    je .unop
    cmp rax, AST_CALL
    je .call
    cmp rax, AST_LIST_LIT
    je .list
    cmp rax, AST_DICT_LIT
    je .dict
    cmp rax, AST_STRUCT_LIT
    je .struct
    cmp rax, AST_INDEX
    je .index
    cmp rax, AST_FIELD_ACCESS
    je .field
    cmp rax, AST_TERNARY
    je .tern
    cmp rax, AST_ALLOC
    je .alloc
    xor rax, rax
    jmp .store

.lit:
    mov rax, TY_BOOL
    cmp qword [rbx + ASTNode.extra], 6
    je .store
    mov rdi, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    mov rax, TY_INT
    test rdi, rdi
    jz .store
    test rcx, rcx
    jz .lit_str
    ; same classification the emitters use: leading digit (or -digit) = number
    xor r8, r8
    mov dl, [rdi]
    cmp dl, '-'
    jne .lit_d
    cmp rcx, 1
    je .lit_str
    inc r8
    mov dl, [rdi + 1]
.lit_d:
    cmp dl, '0'
    jb .lit_str
    cmp dl, '9'
    ja .lit_str
.lit_dot:
    cmp r8, rcx
    jae .lit_int
    cmp byte [rdi + r8], '.'
    je .lit_f
    inc r8
    jmp .lit_dot
.lit_int:
    mov rax, TY_INT
    jmp .store
.lit_f:
    mov rax, TY_FLOAT
    jmp .store
.lit_str:
    mov rax, TY_STR
    jmp .store

.ident:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_var_find
    test rax, rax
    jz .unk
    mov rax, [rax + V_TY]
    jmp .store
.unk:
    xor rax, rax
    jmp .store

.binop:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov r12, rax
    mov rdi, [rbx + ASTNode.child2]
    call tc_expr
    mov r13, rax
    ; input resolution from the other operand
    cmp r12, TY_INPUT
    jne .b1
    cmp r13, TY_INPUT
    je .b1
    test r13, r13
    jz .b1
    cmp r13, TY_POLY
    je .b1
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r13
    call tc_refine
    mov r12, r13
.b1:
    cmp r13, TY_INPUT
    jne .b2
    cmp r12, TY_INPUT
    je .b2
    test r12, r12
    jz .b2
    cmp r12, TY_POLY
    je .b2
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    call tc_refine
    mov r13, r12
.b2:
    ; comparison / logical operators yield bool
    mov rdi, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    test rdi, rdi
    jz .b_arith
    mov dl, [rdi]
    cmp dl, '<'
    je .b_cmp_chk
    cmp dl, '>'
    je .b_cmp_chk
    cmp dl, '='
    je .b_eq_chk
    cmp dl, '!'
    je .b_eq_chk
    cmp dl, 'a'                 ; and
    je .b_bool
    cmp dl, 'o'                 ; or
    je .b_bool
    jmp .b_arith
.b_cmp_chk:
    cmp rcx, 2                  ; << and >> are shifts
    jb .b_bool
    cmp byte [rdi + 1], '='
    je .b_bool
    jmp .b_arith
.b_eq_chk:
    cmp rcx, 2
    jb .b_arith
    cmp byte [rdi + 1], '='
    je .b_bool
    jmp .b_arith
.b_bool:
    mov rax, TY_BOOL
    jmp .store
.b_arith:
    xor rax, rax
    test r12, r12
    jz .store
    test r13, r13
    jz .store
    cmp r12, TY_INPUT
    jne .b_ar2
    cmp r13, TY_INPUT
    jne .b_ar2
    mov rdi, [rbx + ASTNode.child1]   ; two unresolved inputs: only the user's
    mov rsi, TY_DYN                   ; runtime data can pick add vs concat
    call tc_refine
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, TY_DYN
    call tc_refine
    mov rax, TY_DYN
    jmp .store
.b_ar2:
    mov rdi, r12
    mov rsi, r13
    call tc_join
    jmp .store

.unop:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rdi, [rbx + ASTNode.val]
    test rdi, rdi
    jz .store
    cmp byte [rdi], '-'
    je .store
    cmp byte [rdi], '~'         ; bitwise not keeps the operand's type
    je .store
    mov rax, TY_BOOL            ; not / !
    jmp .store

.call:
    ; infer every argument first, remembering up to MAX_PARAMS types
    sub rsp, MAX_PARAMS * 8
    mov r12, [rbx + ASTNode.child1]
    xor r13, r13
.arg_lp:
    test r12, r12
    jz .arg_done
    mov rdi, r12
    call tc_expr
    cmp r13, MAX_PARAMS
    jae .arg_nx
    mov [rsp + r13*8], rax
.arg_nx:
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .arg_lp
.arg_done:
    mov rdi, rbx
    mov rsi, s_input
    mov rdx, 5
    call tc_callee_is
    mov r14, TY_INPUT
    test rax, rax
    jz .not_input
    mov qword [tc_saw_input], 1
    jmp .call_ret
.not_input:
    mov rdi, rbx
    mov rsi, s_fstring
    mov rdx, 7
    call tc_callee_is
    mov r14, TY_STR
    test rax, rax
    jnz .call_ret
    mov rdi, rbx
    mov rsi, s_str
    mov rdx, 3
    call tc_callee_is
    test rax, rax
    jnz .call_ret
    mov rdi, rbx
    mov rsi, s_len
    mov rdx, 3
    call tc_callee_is
    mov r14, TY_INT
    test rax, rax
    jnz .call_ret
    mov rdi, rbx
    mov rsi, s_int
    mov rdx, 3
    call tc_callee_is
    test rax, rax
    jnz .call_ret
    mov rdi, rbx
    mov rsi, s_float
    mov rdx, 5
    call tc_callee_is
    mov r14, TY_FLOAT
    test rax, rax
    jnz .call_ret
    mov rdi, rbx
    mov rsi, s_print
    mov rdx, 5
    call tc_callee_is
    mov r14, TY_VOID
    test rax, rax
    jnz .call_ret
    ; user function: feed argument types into its parameter slots
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    xor r14, r14
    test rax, rax
    jz .call_ret
    mov r15, rax
    mov r14, [r15 + FN_RET]
    xor r12, r12
.pp_lp:
    cmp r12, r13
    jae .call_ret
    cmp r12, [r15 + FN_NP]
    jae .call_ret
    cmp r12, MAX_PARAMS
    jae .call_ret
    mov rdi, [r15 + FN_PT + r12*8]
    mov rsi, [rsp + r12*8]
    call tc_pjoin
    mov [r15 + FN_PT + r12*8], rax
.pp_nx:
    inc r12
    jmp .pp_lp
.call_ret:
    add rsp, MAX_PARAMS * 8
    mov rax, r14
    jmp .store

.list:
    mov r12, [rbx + ASTNode.child1]
.l_lp:
    test r12, r12
    jz .l_done
    mov rdi, r12
    call tc_expr
    mov r12, [r12 + ASTNode.next]
    jmp .l_lp
.l_done:
    mov rax, TY_LIST
    jmp .store

.dict:
    mov rax, TY_DICT
    jmp .store

.struct:
    mov r12, [rbx + ASTNode.child1]
.s_lp:
    test r12, r12
    jz .s_done
    mov rdi, [r12 + ASTNode.child1]
    call tc_expr
    mov r12, [r12 + ASTNode.next]
    jmp .s_lp
.s_done:
    mov rax, TY_STRUCT
    jmp .store

.index:
    mov rdi, [rbx + ASTNode.child2]
    call tc_expr
    cmp rax, TY_INPUT           ; an index is always an integer
    jne .ix1
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, TY_INT
    call tc_refine
.ix1:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    cmp rax, TY_STR
    je .store
    xor rax, rax                ; element types arrive in Phase 2
    jmp .store

.field:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    xor rax, rax
    jmp .store

.tern:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rdi, [rbx + ASTNode.child2]
    call tc_expr
    mov r12, rax
    mov rdi, [rbx + ASTNode.child3]
    call tc_expr
    mov rdi, r12
    mov rsi, rax
    call tc_join
    jmp .store

.alloc:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rax, TY_PTR

.store:
    mov [rbx + ASTNode.ty], rax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; -------------------------------------------------------------- statements
; rdi = first statement of a list (follows .next)
tc_stmts:
    push rbx
    push r12
    push r13
    mov rbx, rdi
.lp:
    test rbx, rbx
    jz .done
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_BLOCK
    je .block
    cmp rax, AST_FN_DECL
    je .fn
    cmp rax, AST_VAR_DECL
    je .var
    cmp rax, AST_FIELD_ASSIGN
    je .two_expr
    cmp rax, AST_RETURN
    je .ret
    cmp rax, AST_IF
    je .if
    cmp rax, AST_ELIF
    je .if
    cmp rax, AST_ELSE
    je .one_stmt
    cmp rax, AST_FOR
    je .for
    cmp rax, AST_WHILE
    je .while
    cmp rax, AST_LOOP
    je .one_stmt
    cmp rax, AST_DEFER
    je .one_stmt
    cmp rax, AST_EXPR_STMT
    je .one_expr
    jmp .nx                     ; import, const, struct decl, asm, break

.block:
    mov rdi, [rbx + ASTNode.child1]
    call tc_stmts
    jmp .nx

.fn:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    test rax, rax
    jz .nx
    mov r12, [cur_fn]
    mov [cur_fn], rax
    mov r13, rax
    ; seed params from what call sites told us
    push r14
    push r15
    mov r14, [rbx + ASTNode.child1]
    xor r15, r15
.seed:
    test r14, r14
    jz .seeded
    cmp r15, MAX_PARAMS
    jae .seeded
    mov rdi, [r14 + ASTNode.val]
    mov rsi, [r14 + ASTNode.val_len]
    mov rdx, [r13 + FN_PP + r15*8]
    call tc_var_force
    inc r15
    mov r14, [r14 + ASTNode.next]
    jmp .seed
.seeded:
    pop r15
    pop r14
    mov rdi, [rbx + ASTNode.child2]
    call tc_stmts
    ; a parameter resolved inside the body (input passed in) flows back out
    mov [cur_fn], r12
    jmp .nx

.var:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov r12, rax
    mov rdi, [rbx + ASTNode.child2]
    test rdi, rdi
    jz .var_name
    call tc_expr                ; indexed / field target
    jmp .nx
.var_name:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    test rdi, rdi
    jz .nx
    mov rdx, r12
    call tc_var_join
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_var_find
    test rax, rax
    jz .nx
    mov rax, [rax + V_TY]
    mov [rbx + ASTNode.ty], rax
    jmp .nx

.two_expr:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rdi, [rbx + ASTNode.child2]
    call tc_expr
    jmp .nx

.ret:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    test rax, rax
    jnz .ret_t
    cmp qword [rbx + ASTNode.child1], 0
    jne .ret_t
    mov rax, TY_VOID
.ret_t:
    mov r12, [cur_fn]
    test r12, r12
    jz .nx
    mov rdi, [r12 + FN_RET]
    mov rsi, rax
    call tc_join
    cmp rax, [r12 + FN_RET]
    je .nx
    mov [r12 + FN_RET], rax
    mov qword [changed], 1
    jmp .nx

.if:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    cmp rax, TY_INPUT           ; bare input as condition: truthy string
    mov rdi, [rbx + ASTNode.child2]
    call tc_stmts
    mov rdi, [rbx + ASTNode.child3]
    call tc_stmts
    jmp .nx

.one_stmt:
    mov rdi, [rbx + ASTNode.child1]
    call tc_stmts
    jmp .nx

.one_expr:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    jmp .nx

.for:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rdx, TY_INT             ; range(...) yields int
    cmp rax, TY_LIST
    jne .for_v
    xor rdx, rdx                ; list element type: Phase 2
.for_v:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_var_join
    mov rdi, [rbx + ASTNode.child2]
    call tc_stmts
    jmp .nx

.while:
    mov rdi, [rbx + ASTNode.child1]
    call tc_expr
    mov rdi, [rbx + ASTNode.child2]
    call tc_stmts

.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.done:
    pop r13
    pop r12
    pop rbx
    ret

; ------------------------------------------------------------------ driver
; rdi = AST root (AST_PROGRAM)
typecheck_program:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov qword [tc_fn_count], 0
    mov qword [var_count], 0
    mov qword [cur_fn], 0
    mov qword [passes], 0
    mov qword [conflicts], 0
    mov qword [tc_saw_input], 0
    test rbx, rbx
    jz .out

    ; register top-level functions
    mov r12, [rbx + ASTNode.child1]
.reg:
    test r12, r12
    jz .regd
    cmp qword [r12 + ASTNode.type], AST_FN_DECL
    jne .reg_nx
    mov rcx, [tc_fn_count]
    cmp rcx, MAX_FNS
    jae .regd
    imul rax, rcx, FN_SIZE
    lea r13, [tc_fn_tab + rax]
    mov [r13 + FN_NODE], r12
    mov rax, [r12 + ASTNode.val]
    mov [r13 + FN_NAME], rax
    mov rax, [r12 + ASTNode.val_len]
    mov [r13 + FN_LEN], rax
    mov qword [r13 + FN_RET], 0
    xor rcx, rcx
    mov rax, [r12 + ASTNode.child1]
.cnt:
    test rax, rax
    jz .cntd
    mov qword [r13 + FN_PT + rcx*8], 0
    mov qword [r13 + FN_PP + rcx*8], 0
    inc rcx
    cmp rcx, MAX_PARAMS
    jae .cntd
    mov rax, [rax + ASTNode.next]
    jmp .cnt
.cntd:
    mov [r13 + FN_NP], rcx
    inc qword [tc_fn_count]
.reg_nx:
    mov r12, [r12 + ASTNode.next]
    jmp .reg
.regd:

.pass:
    mov qword [changed], 0
    inc qword [passes]
    mov qword [cur_fn], 0
    ; params are recollected every pass so transient types never accumulate
    lea r12, [tc_fn_tab]
    mov r13, [tc_fn_count]
.rs:
    test r13, r13
    jz .rsd
    xor rcx, rcx
.rs1:
    cmp rcx, MAX_PARAMS
    jae .rs2
    mov rax, [r12 + FN_PT + rcx*8]
    mov [r12 + FN_PP + rcx*8], rax
    mov qword [r12 + FN_PT + rcx*8], 0
    inc rcx
    jmp .rs1
.rs2:
    add r12, FN_SIZE
    dec r13
    jmp .rs
.rsd:
    mov rdi, [rbx + ASTNode.child1]
    call tc_stmts
    lea r12, [tc_fn_tab]
    mov r13, [tc_fn_count]
.cmp:
    test r13, r13
    jz .cmpd
    xor rcx, rcx
.cmp1:
    cmp rcx, MAX_PARAMS
    jae .cmp2
    mov rax, [r12 + FN_PT + rcx*8]
    cmp rax, [r12 + FN_PP + rcx*8]
    je .cmp3
    mov qword [changed], 1
.cmp3:
    inc rcx
    jmp .cmp1
.cmp2:
    add r12, FN_SIZE
    dec r13
    jmp .cmp
.cmpd:
    cmp qword [changed], 0
    je .fixed
    cmp qword [passes], MAX_PASSES
    jb .pass
.fixed:
    ; count conflicts
    lea r12, [var_tab]
    mov r13, [var_count]
.cc:
    test r13, r13
    jz .out
    cmp qword [r12 + V_TY], TY_CONFLICT
    jne .cc_nx
    inc qword [conflicts]
.cc_nx:
    add r12, V_SIZE
    dec r13
    jmp .cc
.out:
    pop r13
    pop r12
    pop rbx
    ret

; ------------------------------------------------------------------- dump
tc_print_bytes:                 ; rsi=ptr rdx=len
    push rdi
    mov rdi, 1
    call sys_write
    pop rdi
    ret

tc_print_ty:                    ; rdi=type
    cmp rdi, TY_DYN
    jbe .ok
    xor rdi, rdi
.ok:
    mov rsi, [ty_names + rdi*8]
    jmp print_str

; rdi = owner (fn entry or 0): print its variables
tc_dump_vars:
    push rbx
    push r12
    push r13
    mov r13, rdi
    lea rbx, [var_tab]
    mov r12, [var_count]
.lp:
    test r12, r12
    jz .d
    cmp [rbx + V_OWN], r13
    jne .nx
    mov rsi, d_ind
    call print_str
    mov rsi, [rbx + V_NAME]
    mov rdx, [rbx + V_LEN]
    call tc_print_bytes
    mov rsi, d_colon
    call print_str
    mov rdi, [rbx + V_TY]
    call tc_print_ty
    mov rsi, d_nl
    call print_str
.nx:
    add rbx, V_SIZE
    dec r12
    jmp .lp
.d:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = AST root: run inference and print the result
dump_types:
    push rbx
    push r12
    push r13
    push r14
    call monomorphize_program

    mov rsi, d_top
    call print_str
    xor rdi, rdi
    call tc_dump_vars

    lea rbx, [tc_fn_tab]
    mov r12, [tc_fn_count]
.fl:
    test r12, r12
    jz .summary
    mov rsi, d_fn
    call print_str
    mov rsi, [rbx + FN_NAME]
    mov rdx, [rbx + FN_LEN]
    call tc_print_bytes
    mov rsi, d_lp
    call print_str
    mov r14, [rbx + FN_NODE]
    mov r14, [r14 + ASTNode.child1]
    xor r13, r13
.pl:
    test r14, r14
    jz .pd
    cmp r13, MAX_PARAMS
    jae .pd
    test r13, r13
    jz .p_first
    mov rsi, d_comma
    call print_str
.p_first:
    mov rsi, [r14 + ASTNode.val]
    mov rdx, [r14 + ASTNode.val_len]
    call tc_print_bytes
    mov rsi, d_colon
    call print_str
    mov rdi, [rbx + FN_PT + r13*8]
    call tc_print_ty
    inc r13
    mov r14, [r14 + ASTNode.next]
    jmp .pl
.pd:
    mov rsi, d_rp
    call print_str
    mov rsi, d_arrow
    call print_str
    mov rdi, [rbx + FN_RET]
    test rdi, rdi
    jnz .rt
    mov rdi, TY_VOID
.rt:
    call tc_print_ty
    mov rsi, d_nl
    call print_str
    mov rdi, rbx
    call tc_dump_vars
    add rbx, FN_SIZE
    dec r12
    jmp .fl

.summary:
    mov rsi, d_passes
    call print_str
    mov rdi, [passes]
    call print_num
    mov rsi, d_pass2
    call print_str
    mov rdi, [conflicts]
    call print_num
    mov rsi, d_nl
    call print_str
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
