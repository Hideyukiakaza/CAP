%ifndef SELFDEPTH
%define SELFDEPTH 3
%endif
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

; src/codegen/fast_x86.asm - typed fast tier (x86-64, hosted).
;
; Functions that type inference (typeck.asm + mono.asm) proves are pure int code
; are compiled here with NO tags and NO stack frame: locals/params live in
; r12-r15, expressions evaluate in rax/rcx, conditions fuse compare+branch.
; Anything outside the supported subset (floats, strings, lists, structs,
; input(), '/' '%', for/break, and/or/not, >4 locals, >4 params) is rejected by
; the checker and falls back to the tagged emitter, untouched.
;
; ABI is the existing one, so both tiers interoperate: args in rdi,rsi,rdx,rcx,
; result in rax, plus rdx=1 (INT tag) on return for tagged callers.

%include "src/ast.inc"

global x86_fast_emit
extern emit_byte, emit_dword, emit_qword, emit_bytes, patch_dword
extern find_fn_symbol, parse_dec_int, parse_int_literal
extern tc_saw_input, tc_fn_find

%define FN_NODE 0
%define FN_RET  24
%define FN_NP   32
%define FN_PT   40
%define MAXV    4
%define MAXFAST 128
%define BUF_LEN 16              ; CodeBuf.len: current code offset

%macro FXB 1-*
  %rep %0
    mov sil, %1
    call fx_b
    %rotate 1
  %endrep
%endmacro
extern parse_float_literal

section .data
; index: 0=cmp 1=add 2=sub 3=mul 4=and 5=or 6=xor
rr_op:   db 0x3B, 0x03, 0x2B, 0xAF, 0x23, 0x0B, 0x33
imm_op:  db 0x3D, 0x05, 0x2D, 0x69, 0x25, 0x0D, 0x35
; comparison classes: < > <= >= == !=
jcc_inv: db 0x8D, 0x8E, 0x8F, 0x8C, 0x85, 0x84
jcc_tab: db 0x8C, 0x8F, 0x8E, 0x8D, 0x84, 0x85
setcc_op:db 0x9C, 0x9F, 0x9E, 0x9D, 0x94, 0x95
; mov r12..r15, rdi/rsi/rdx/rcx: modrm byte after 49 89
param_mv:db 0xFC, 0xF5, 0xD6, 0xCF

; in-place ops (class 1..6): store-form opcode and 81/83 /ext
st_op:   db 0, 0x01, 0x29, 0, 0x21, 0x09, 0x31
st_ext:  db 0, 0, 5, 0, 4, 1, 6
arg_mv:  db 0xC7, 0xC6, 0xC2, 0xC1                       ; mov rdi/rsi/rdx/rcx, rax (48 89 xx)
s_print: db "print"
s_range: db "range"
s_not:   db "not"
pro_push: db 0x41,0x54, 0x41,0x55, 0x41,0x56, 0x41,0x57   ; push r12..r15
epi_pop:  db 0x41,0x5F, 0x41,0x5E, 0x41,0x5D, 0x41,0x5C, 0xBA,1,0,0,0, 0xC3
epi_len   equ 8 + 5 + 1
xor_eax:  db 0x31, 0xC0
test_rax: db 0x48, 0x85, 0xC0
neg_rax:  db 0x48, 0xF7, 0xD8
mov_rcx_rax: db 0x48, 0x89, 0xC1
mov_rdi_rax: db 0x48, 0x89, 0xC7
movzx_al: db 0x0F, 0xB6, 0xC0

section .bss
fx_buf:     resq 1
fx_print:   resq 1
fx_nvars:   resq 1
fx_vars:    resq MAXV * 2
fx_fast:    resq MAXFAST * 2    ; names of functions already emitted fast
fx_nfast:   resq 1
fx_narr:    resq 1
fx_arr:     resq 8*3        ; name, name_len, list node
fx_arrpos:  resq 8          ; code position of each table
fx_arrn:    resq 8          ; element counts
fx_nbnd:    resq 1
fx_bnd:     resq 16*3       ; loop var name, len, exclusive upper bound (-1 = unknown)
fx_acc:     resq 1          ; 1: return E + self(..) becomes a loop (sum kept in rbx)
fx_top:     resq 1
global fx_pflt
fx_pflt:    resq 1          ; code offset of the float print stub
fx_vkind:   resq 8          ; 1 if the register variable holds float bits
fx_nsv:     resq 1          ; struct locals replaced by one register per field
fx_sv:      resq 4*4        ; name, name_len, literal node, first slot
fx_self:    resq 1          ; FN_DECL being emitted
fx_allow:   resq 1          ; 1 while emitting a return expression
fx_si:      resq 1          ; 1 while emitting an inlined self-call body
fx_nsret:   resq 1
fx_sret:    resq 128         ; returns inside the inlined body
fx_depth:   resq 1
fx_divz:    resq 1          ; offset of the division-by-zero trap
fx_ovf:     resq 1          ; offset of the integer-overflow trap
fx_sdepth:  resq 1          ; stack slots pushed by enclosing for loops
fx_cdepth:  resq 1          ; loop nesting while checking (for break)
fx_npl:     resq 1
fx_pl:      resq 256        ; pending branch patches of conditions
fx_nbrk:    resq 1
fx_brk:     resq 128        ; pending break jumps
fx_inl:     resq 1          ; callee FN_DECL being inlined (0 = none)
fx_inl_call:resq 1          ; the call node whose args substitute the params          ; live temp registers r8..r11

section .text

; ------------------------------------------------------------------ helpers
fx_emit:                        ; rsi=bytes rdx=len
    mov rdi, [fx_buf]
    jmp emit_bytes

fx_b:                           ; sil = one byte
    mov rdi, [fx_buf]
    jmp emit_byte

fx_pos:                         ; -> rax current code offset
    mov rax, [fx_buf]
    mov rax, [rax + BUF_LEN]
    ret

; rdi=patch position (offset of a rel32): point it at the current position
fx_patch_here:
    push rbx
    mov rbx, rdi
    call fx_pos
    mov rdx, rax
    sub rdx, rbx
    sub rdx, 4
    mov rsi, rbx
    mov rdi, [fx_buf]
    call patch_dword
    pop rbx
    ret

; emit a 0F 8x / E9 style rel32 branch whose bytes before rel32 are in cl:ch.
; fx_jcc: dil = second opcode byte -> emits 0F <dil> rel32(0); rax = patch pos
fx_jcc:
    push rbx
    mov bl, dil
    mov sil, 0x0F
    call fx_b
    mov sil, bl
    call fx_b
    jmp fx_rel0
fx_jmp:                         ; E9 rel32(0); rax = patch pos
    push rbx
    mov sil, 0xE9
    call fx_b
fx_rel0:
    call fx_pos
    mov rbx, rax
    mov rdi, [fx_buf]
    xor esi, esi
    call emit_dword
    mov rax, rbx
    pop rbx
    ret

; rdi=target offset: backward jmp
fx_jmp_back:
    push rbx
    mov rbx, rdi
    mov sil, 0xE9
    call fx_b
    call fx_pos
    mov rsi, rbx
    sub rsi, rax
    sub rsi, 4
    mov rdi, [fx_buf]
    call emit_dword
    pop rbx
    ret

fx_name_eq:                     ; rdi,rsi=(p,l)  rdx,rcx=(p,l) -> eax
    xor eax, eax
    cmp rsi, rcx
    jne .no
    xor r8, r8
.lp:
    cmp r8, rsi
    jae .yes
    mov r9b, [rdi + r8]
    cmp r9b, [rdx + r8]
    jne .no
    inc r8
    jmp .lp
.yes:
    mov eax, 1
.no:
    ret

; rdi=name rsi=len -> rax var index or -1
fx_find_var:
    xor rcx, rcx
.lp:
    cmp rcx, [fx_nvars]
    jae .none
    push rcx
    mov rdx, rcx
    shl rdx, 4
    mov r10, [fx_vars + rdx]
    mov r11, [fx_vars + rdx + 8]
    push rdi
    push rsi
    mov rdx, r10
    mov rcx, r11
    call fx_name_eq
    pop rsi
    pop rdi
    pop rcx
    test eax, eax
    jnz .found
    inc rcx
    jmp .lp
.found:
    mov rax, rcx
    ret
.none:
    mov rax, -1
    ret

; rdi=name rsi=len -> rax index (added if new) or -1 when full
fx_get_var:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    call fx_find_var
    cmp rax, -1
    jne .out
    mov rcx, [fx_nvars]
    cmp rcx, MAXV
    jae .out
    mov rdx, rcx
    shl rdx, 4
    mov [fx_vars + rdx], rbx
    mov [fx_vars + rdx + 8], r12
    inc qword [fx_nvars]
    mov rax, rcx
.out:
    pop r12
    pop rbx
    ret

; rdi=binop/unop node -> eax class: 1..6 arith (add sub mul and or xor),
; 11..16 compare (< > <= >= == !=), 0 unsupported
fx_opclass:
    mov rsi, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    xor eax, eax
    test rsi, rsi
    jz .r
    movzx edx, byte [rsi]
    cmp rcx, 1
    jne .two
    cmp edx, '+'
    mov eax, 1
    je .r
    cmp edx, '-'
    mov eax, 2
    je .r
    cmp edx, '*'
    mov eax, 3
    je .r
    cmp edx, '&'
    mov eax, 4
    je .r
    cmp edx, '|'
    mov eax, 5
    je .r
    cmp edx, '^'
    mov eax, 6
    je .r
    cmp edx, '/'
    mov eax, 7
    je .r
    cmp edx, '%'
    mov eax, 8
    je .r
    cmp edx, '<'
    mov eax, 11
    je .r
    cmp edx, '>'
    mov eax, 12
    je .r
    xor eax, eax
.r: ret
.two:
    cmp rcx, 3
    jne .two2
    cmp edx, 'a'
    jne .r
    cmp byte [rsi + 1], 'n'
    jne .r
    cmp byte [rsi + 2], 'd'
    jne .r
    mov eax, 21
    ret
.two2:
    cmp rcx, 2
    jne .r
    cmp edx, 'o'
    jne .t3
    cmp byte [rsi + 1], 'r'
    jne .r
    mov eax, 22
    ret
.t3:
    mov eax, 9
    cmp edx, '<'
    jne .t4
    cmp byte [rsi + 1], '<'
    je .r
.t4:
    mov eax, 10
    cmp edx, '>'
    jne .t5
    cmp byte [rsi + 1], '>'
    je .r
.t5:
    cmp byte [rsi + 1], '='
    jne .r
    cmp edx, '<'
    mov eax, 13
    je .r
    cmp edx, '>'
    mov eax, 14
    je .r
    cmp edx, '='
    mov eax, 15
    je .r
    cmp edx, '!'
    mov eax, 16
    je .r
    xor eax, eax
    ret


; rdi=expr -> eax 1 if the subtree contains a '/' or '%' (they clobber rcx/rdx)
fx_has_div:
    xor eax, eax
    test rdi, rdi
    jz .r
    mov rcx, [rdi + ASTNode.type]
    cmp rcx, AST_TERNARY
    je .tern
    cmp rcx, AST_BIN_OP
    je .bin
    cmp rcx, AST_UN_OP
    jne .r
    mov rdi, [rdi + ASTNode.child1]
    jmp fx_has_div
.bin:
    push rdi
    call fx_opclass
    mov ecx, eax
    pop rdi
    cmp ecx, 7
    je .yes
    cmp ecx, 8
    je .yes
    cmp ecx, 9
    je .yes
    cmp ecx, 10
    je .yes
    push rdi
    mov rdi, [rdi + ASTNode.child1]
    call fx_has_div
    pop rdi
    test eax, eax
    jnz .r
    mov rdi, [rdi + ASTNode.child2]
    jmp fx_has_div
.yes:
    mov eax, 1
.r: ret
.tern:
    push rdi
    mov rdi, [rdi + ASTNode.child1]
    call fx_has_div
    pop rdi
    test eax, eax
    jnz .r
    push rdi
    mov rdi, [rdi + ASTNode.child2]
    call fx_has_div
    pop rdi
    test eax, eax
    jnz .r
    mov rdi, [rdi + ASTNode.child3]
    jmp fx_has_div

; rdi=expr -> eax 1 if the subtree contains a call
fx_has_call:
    xor eax, eax
    test rdi, rdi
    jz .r
    mov rcx, [rdi + ASTNode.type]
    cmp rcx, AST_CALL
    je .yes
    cmp rcx, AST_TERNARY
    je .tern
    cmp rcx, AST_BIN_OP
    je .bin
    cmp rcx, AST_UN_OP
    jne .r
    mov rdi, [rdi + ASTNode.child1]
    jmp fx_has_call
.bin:
    push rdi
    mov rdi, [rdi + ASTNode.child1]
    call fx_has_call
    pop rdi
    test eax, eax
    jnz .r
    mov rdi, [rdi + ASTNode.child2]
    jmp fx_has_call
.yes:
    mov eax, 1
.r: ret
.tern:
    push rdi
    mov rdi, [rdi + ASTNode.child1]
    call fx_has_call
    pop rdi
    test eax, eax
    jnz .r
    push rdi
    mov rdi, [rdi + ASTNode.child2]
    call fx_has_call
    pop rdi
    test eax, eax
    jnz .r
    mov rdi, [rdi + ASTNode.child3]
    jmp fx_has_call

; rdi=int literal node -> rax value
fx_lit_val:
    mov rsi, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    mov r8, [rdi + ASTNode.line]
    mov rdi, rsi
    jmp parse_dec_int

; rdi=literal node -> eax 1 if it is a plain decimal int literal
fx_is_int_lit:
    xor eax, eax
    cmp qword [rdi + ASTNode.extra], 6
    je .r
    mov rsi, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    test rsi, rsi
    jz .r
    test rcx, rcx
    jz .r
.lp:
    movzx edx, byte [rsi]
    sub edx, '0'
    cmp edx, 9
    ja .r
    inc rsi
    dec rcx
    jnz .lp
    mov eax, 1
.r: ret

; --------------------------------------------------------------- inlining
; rdi=expr, rsi=callee fn -> eax 1 if expr is pure (no calls) and only uses its params
fx_inl_expr_ok:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_LITERAL
    je .yes
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_BIN_OP
    je .bin
    cmp rax, AST_UN_OP
    je .un
.no:
    xor eax, eax
    jmp .out
.ident:
    mov rcx, [r12 + ASTNode.child1]
.pl:
    test rcx, rcx
    jz .no
    push rcx
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [rcx + ASTNode.val]
    mov rcx, [rcx + ASTNode.val_len]
    call fx_name_eq
    pop rcx
    test eax, eax
    jnz .yes
    mov rcx, [rcx + ASTNode.next]
    jmp .pl
.bin:
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    call fx_inl_expr_ok
    test eax, eax
    jz .out
.un:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    call fx_inl_expr_ok
    jmp .out
.yes:
    mov eax, 1
.out:
    pop r12
    pop rbx
    ret

; rdi=callee FN_DECL, rsi=call node -> eax 1 if the call can be expanded in place:
; callee body is `return <pure expr of its params>` and every argument is a plain
; variable or literal (so repeating it costs nothing and has no side effects)
fx_can_inline:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    mov rax, [rbx + ASTNode.child2]
    test rax, rax
    jz .no
    cmp qword [rax + ASTNode.type], AST_BLOCK
    jne .no
    mov rax, [rax + ASTNode.child1]
    test rax, rax
    jz .no
    cmp qword [rax + ASTNode.type], AST_RETURN
    jne .no
    cmp qword [rax + ASTNode.next], 0
    jne .no
    mov rdi, [rax + ASTNode.child1]
    test rdi, rdi
    jz .no
    mov rsi, rbx
    call fx_inl_expr_ok
    test eax, eax
    jz .no
    ; arguments: variables/literals only, count == params
    mov rcx, [r12 + ASTNode.child1]
    mov rdx, [rbx + ASTNode.child1]
.al:
    test rcx, rcx
    jz .ae
    test rdx, rdx
    jz .no
    mov rax, [rcx + ASTNode.type]
    cmp rax, AST_IDENT
    je .aok
    cmp rax, AST_LITERAL
    jne .no
.aok:
    mov rcx, [rcx + ASTNode.next]
    mov rdx, [rdx + ASTNode.next]
    jmp .al
.ae:
    test rdx, rdx
    jnz .no
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret

; --------------------------------------------------------------- checking
; rdi=stmt list, rsi=returns so far -> eax 1 if only blocks, ifs and returns
fx_self_shape:
    push rbx
    mov rbx, rdi
.lp:
    mov eax, 1
    test rbx, rbx
    jz .out
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_RETURN
    je .ret
    cmp rax, AST_BLOCK
    je .blk
    cmp rax, AST_IF
    jne .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_self_shape
    test eax, eax
    jz .out
    mov rdi, [rbx + ASTNode.child3]
    call fx_self_shape
    test eax, eax
    jz .out
    jmp .nx
.blk:
    mov rdi, [rbx + ASTNode.child1]
    call fx_self_shape
    test eax, eax
    jz .out
    jmp .nx
.ret:
    inc rsi
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.no:
    xor eax, eax
.out:
    pop rbx
    ret

; rdi=call node -> eax 1 if supported. print(x) or a call to an earlier fast fn
fx_check_call:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov r12, [rbx + ASTNode.child1]
    xor r13, r13                ; arg count
.cnt:
    test r12, r12
    jz .cd
    mov rdi, r12
    cmp qword [r12 + ASTNode.ty], TY_FLOAT
    jne .int_arg
    cmp qword [rbx + ASTNode.val_len], 5
    jne .no                     ; floats are only passed to print
    mov rdi, [rbx + ASTNode.val]
    mov rsi, 5
    mov rdx, s_print
    mov rcx, 5
    call fx_name_eq
    test eax, eax
    jz .no
    mov rdi, r12
    call fx_check_float
    jmp .checked_arg
.int_arg:
    call fx_check_expr
.checked_arg:
    test eax, eax
    jz .no
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .cnt
.cd:
    cmp qword [rbx + ASTNode.val_len], 5
    jne .user
    mov rdi, [rbx + ASTNode.val]
    mov rsi, 5
    mov rdx, s_print
    mov rcx, 5
    call fx_name_eq
    test eax, eax
    jz .user
    cmp r13, 1
    jne .no
    mov eax, 2                  ; print marker
    jmp .out
.user:
    cmp r13, MAXV
    ja .no
    xor r12, r12
.fl:
    cmp r12, [fx_nfast]
    jae .no
    mov rdx, r12
    shl rdx, 4
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rcx, [fx_fast + rdx + 8]
    mov rdx, [fx_fast + rdx]
    call fx_name_eq
    test eax, eax
    jnz .isfast
    inc r12
    jmp .fl
.isfast:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    test rax, rax
    jz .no
    cmp [rax + FN_NP], r13
    jne .no
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

; rdi=expr -> eax 1 if supported (int-typed, supported ops)
fx_check_expr:
    push rbx
    mov rbx, rdi
    test rbx, rbx
    jz .no
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_LITERAL
    je .lit
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_BIN_OP
    je .bin
    cmp rax, AST_UN_OP
    je .un
    cmp rax, AST_CALL
    je .call
    cmp rax, AST_TERNARY
    je .tern
    cmp rax, AST_INDEX
    je .index
    cmp rax, AST_FIELD_ACCESS
    jne .no
    mov rdi, rbx
    call fx_field_slot
    cmp rax, -1
    je .no
    mov eax, 1
    pop rbx
    ret
.no:
    xor eax, eax
    pop rbx
    ret
.index:
    mov rdi, [rbx + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .no
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_arr
    cmp rax, -1
    je .no
    push qword [fx_arrn + rax*8]
    mov rdi, [rbx + ASTNode.child2]
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .ix_var
    call fx_small_lit
    pop rcx
    cmp rax, rcx                ; unsigned: -1 (unknown) fails
    jae .no
    jmp .ix_ok
.ix_var:
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .ix_bad
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_bnd
    pop rcx
    cmp rax, -1
    je .no
    imul rax, rax, 24
    cmp [fx_bnd + rax + 16], rcx
    ja .no                      ; unsigned: unknown bound fails
.ix_ok:
    mov eax, 1
    pop rbx
    ret
.ix_bad:
    pop rcx
    jmp .no
.tern:
    cmp qword [rbx + ASTNode.ty], TY_INT
    jne .no
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_cond
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_expr
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child3]
    call fx_check_expr
    pop rbx
    ret
.lit:
    cmp qword [rbx + ASTNode.ty], TY_INT
    jne .no
    mov rdi, rbx
    call fx_is_int_lit
    pop rbx
    ret
.ident:
    cmp qword [rbx + ASTNode.ty], TY_INT
    je .id_ok
    cmp qword [rbx + ASTNode.ty], 0     ; untyped, but array code verifies every leaf is int
    jne .no
    mov rax, [fx_narr]
    or rax, [fx_nsv]
    jz .no
.id_ok:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    cmp rax, -1
    je .no
    mov eax, 1
    pop rbx
    ret
.bin:
    mov rax, [rbx + ASTNode.ty]
    cmp rax, TY_INT
    je .bin_ok
    cmp rax, TY_BOOL
    je .bin_ok
    test rax, rax
    jnz .no
    mov rax, [fx_narr]
    or rax, [fx_nsv]
    jz .no
.bin_ok:
    mov rdi, rbx
    call fx_opclass
    test eax, eax
    jz .no
    cmp eax, 20
    ja .no                      ; and/or only inside conditions
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_expr
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_expr
    pop rbx
    ret
.un:
    cmp qword [rbx + ASTNode.ty], TY_INT
    jne .no
    mov rsi, [rbx + ASTNode.val]
    test rsi, rsi
    jz .no
    cmp qword [rbx + ASTNode.val_len], 1
    jne .no
    cmp byte [rsi], '-'
    je .un_ok
    cmp byte [rsi], '~'
    jne .no
.un_ok:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_expr
    pop rbx
    ret
.call:
    cmp qword [rbx + ASTNode.ty], TY_INT
    jne .no
    mov rdi, rbx
    call fx_check_call
    cmp eax, 1                  ; value calls only; print has no value
    jne .no
    mov eax, 1
    pop rbx
    ret

; rdi=cond -> eax 1 if supported
fx_check_cond:
    push rbx
    mov rbx, rdi
    test rbx, rbx
    jz .no
    cmp qword [rbx + ASTNode.type], AST_UN_OP
    je .un
    cmp qword [rbx + ASTNode.type], AST_BIN_OP
    jne .leaf
    mov rdi, rbx
    call fx_opclass
    cmp eax, 21
    jb .leaf
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_cond
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_cond
    pop rbx
    ret
.un:
    call fx_is_not
    test eax, eax
    jz .leaf
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_cond
    pop rbx
    ret
.leaf:
    mov rdi, rbx
    call fx_check_expr
    pop rbx
    ret
.no:
    xor eax, eax
    pop rbx
    ret

; rbx = UN_OP node -> eax 1 if it is `not x`
fx_is_not:
    mov rsi, [rbx + ASTNode.val]
    xor eax, eax
    test rsi, rsi
    jz .r
    mov rcx, [rbx + ASTNode.val_len]
    cmp rcx, 3
    jne .bang
    cmp byte [rsi], 'n'
    jne .r
    cmp byte [rsi + 1], 'o'
    jne .r
    cmp byte [rsi + 2], 't'
    jne .r
    mov eax, 1
    ret
.bang:
    cmp rcx, 1
    jne .r
    cmp byte [rsi], '!'
    jne .r
    mov eax, 1
.r: ret

; rdi = literal or -literal node -> eax 1; rsi = step value (signed) via fx_step_val
fx_step_val:                    ; rdi = node -> rax = signed value, rdx = 1 if it is a literal step
    xor edx, edx
    test rdi, rdi
    jz .r
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .neg
    call fx_is_int_lit
    test eax, eax
    jz .r
    ; (fx_is_int_lit clobbers rdi? it does not)
    call fx_lit_val
    mov edx, 1
    ret
.neg:
    cmp qword [rdi + ASTNode.type], AST_UN_OP
    jne .r
    mov rsi, [rdi + ASTNode.val]
    test rsi, rsi
    jz .r
    cmp byte [rsi], '-'
    jne .r
    mov rdi, [rdi + ASTNode.child1]
    test rdi, rdi
    jz .r
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .r
    call fx_is_int_lit
    test eax, eax
    jz .r
    call fx_lit_val
    neg rax
    mov edx, 1
.r: ret

; rdi = FOR node -> eax 1 if supported: for v in range(stop | start,stop | start,stop,step)
fx_check_for:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_get_var
    cmp rax, -1
    je .no
    mov r12, [rbx + ASTNode.child1]
    test r12, r12
    jz .no
    cmp qword [r12 + ASTNode.type], AST_CALL
    jne .no
    mov rdi, [r12 + ASTNode.val]
    mov rsi, [r12 + ASTNode.val_len]
    mov rdx, s_range
    mov rcx, 5
    call fx_name_eq
    test eax, eax
    jz .no
    mov r13, [r12 + ASTNode.child1]
    xor ecx, ecx
.args:
    test r13, r13
    jz .argsd
    push rcx
    mov rdi, r13
    call fx_check_expr
    pop rcx
    test eax, eax
    jz .no
    inc ecx
    cmp ecx, 3
    jne .nxa
    mov rdi, r13                ; the step must be a literal so its sign is known
    push rcx
    call fx_step_val
    pop rcx
    test edx, edx
    jz .no
    test rax, rax
    jz .no                      ; step 0
.nxa:
    mov r13, [r13 + ASTNode.next]
    jmp .args
.argsd:
    test ecx, ecx
    jz .no
    cmp ecx, 3
    ja .no
    mov r13, -1                 ; bound is known only for range(LITERAL)
    cmp ecx, 1
    jne .push_b
    mov rdi, [r12 + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .push_b
    call fx_small_lit
    mov r13, rax
.push_b:
    mov rcx, [fx_nbnd]
    cmp rcx, 16
    jae .no
    imul rcx, rcx, 24
    mov rax, [rbx + ASTNode.val]
    mov [fx_bnd + rcx], rax
    mov rax, [rbx + ASTNode.val_len]
    mov [fx_bnd + rcx + 8], rax
    mov [fx_bnd + rcx + 16], r13
    inc qword [fx_nbnd]
    inc qword [fx_cdepth]
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_stmts
    dec qword [fx_cdepth]
    dec qword [fx_nbnd]
    jmp .out
.no:
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

; rdi=int literal -> rax = value, or -1 if not a plain literal below 10^18
fx_small_lit:
    push rbx
    mov rbx, rdi
    cmp qword [rbx + ASTNode.val_len], 18
    ja .bad
    call fx_is_int_lit
    test eax, eax
    jz .bad
    mov rsi, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    xor eax, eax
.d:
    movzx edx, byte [rsi]
    sub edx, '0'
    imul rax, rax, 10
    add rax, rdx
    inc rsi
    dec rcx
    jnz .d
    pop rbx
    ret
.bad:
    mov rax, -1
    pop rbx
    ret

; rdi=name, rsi=len -> rax = array index or -1
fx_find_arr:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    xor ebx, ebx
.l:
    cmp rbx, [fx_narr]
    jae .none
    imul rax, rbx, 24
    mov rdi, r12
    mov rsi, r13
    mov rdx, [fx_arr + rax]
    mov rcx, [fx_arr + rax + 8]
    call fx_name_eq
    test eax, eax
    jnz .hit
    inc rbx
    jmp .l
.hit:
    mov rax, rbx
    jmp .o
.none:
    mov rax, -1
.o:
    pop r13
    pop r12
    pop rbx
    ret

; rdi=name, rsi=len -> rax = innermost loop-bound index or -1
fx_find_bnd:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    mov rbx, [fx_nbnd]
.l:
    test rbx, rbx
    jz .none
    dec rbx
    imul rax, rbx, 24
    mov rdi, r12
    mov rsi, r13
    mov rdx, [fx_bnd + rax]
    mov rcx, [fx_bnd + rax + 8]
    call fx_name_eq
    test eax, eax
    jz .l
    mov rax, rbx
    jmp .o
.none:
    mov rax, -1
.o:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = VAR_DECL with a list literal -> eax 1 if registered (all plain int literals)
fx_add_arr:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    cmp rax, -1
    jne .no
    mov r12, [rbx + ASTNode.child1]
    mov r12, [r12 + ASTNode.child1]
    xor r13, r13
.e:
    test r12, r12
    jz .done
    cmp qword [r12 + ASTNode.type], AST_LITERAL
    jne .no
    mov rdi, r12
    call fx_small_lit
    cmp rax, -1
    je .no
    inc r13
    cmp r13, 4096
    ja .no
    mov r12, [r12 + ASTNode.next]
    jmp .e
.done:
    mov rcx, [fx_narr]
    cmp rcx, 8
    jae .no
    test r13, r13
    jz .no
    mov [fx_arrn + rcx*8], r13
    imul rcx, rcx, 24
    mov rax, [rbx + ASTNode.val]
    mov [fx_arr + rcx], rax
    mov rax, [rbx + ASTNode.val_len]
    mov [fx_arr + rcx + 8], rax
    mov rax, [rbx + ASTNode.child1]
    mov [fx_arr + rcx + 16], rax
    inc qword [fx_narr]
    mov eax, 1
    jmp .o
.no:
    xor eax, eax
.o:
    pop r13
    pop r12
    pop rbx
    ret

; emit the low r12-independent dword in rdi
fx_dw:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, 4
.l:
    mov rsi, rbx
    call fx_b
    shr rbx, 8
    dec r12
    jnz .l
    pop r12
    pop rbx
    ret


; rdi = array index: jmp over an inline table and remember where it starts
fx_emit_table:
    push rbx
    push r12
    push r13
    mov r13, rdi
    mov rbx, [fx_arrn + rdi*8]
    imul rax, rdi, 24
    mov r12, [fx_arr + rax + 16]
    mov r12, [r12 + ASTNode.child1]
    FXB 0xE9                    ; jmp over table
    lea rdi, [rbx*8]
    call fx_dw
    call fx_pos
    mov [fx_arrpos + r13*8], rax
.t:
    test r12, r12
    jz .td
    mov rdi, r12
    call fx_small_lit
    mov r13, rax
    mov rdi, r13
    call fx_dw
    mov rdi, r13
    shr rdi, 32
    call fx_dw
    mov r12, [r12 + ASTNode.next]
    jmp .t
.td:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = array index; the element index is in rax at runtime
fx_emit_load:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov rbx, [fx_arrn + rdi*8]
    FXB 0x48, 0x3D              ; cmp rax, count (bounds check is retained)
    mov rdi, rbx
    call fx_dw
    FXB 0x72, 0x02, 0x0F, 0x0B  ; jb +2 ; ud2
    FXB 0x48, 0x8D, 0x15        ; lea rdx, [rip + table]
    call fx_pos
    mov rdi, [fx_arrpos + r12*8]
    sub rdi, rax
    sub rdi, 4
    call fx_dw
    FXB 0x48, 0x8B, 0x04, 0xC2  ; mov rax, [rdx + rax*8]
    pop r13
    pop r12
    pop rbx
    ret

; rdi = divisor (2..2^31-1), sil = '/' or '%'; dividend in rax (Granlund-Montgomery)
fx_emit_magic:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    movzx r13d, sil
    lea rax, [rbx - 1]
    bsr r12, rax
    inc r12                     ; l = ceil(log2 d)
    mov rcx, r12
    dec rcx
    mov edx, 1
    shl rdx, cl                 ; rdx:rax = 2^(63+l)
    xor eax, eax
    div rbx
    inc rax
    push rax                    ; m' - 2^64
    FXB 0x48, 0x89, 0xC1, 0x48, 0xB8
    mov rdi, [rsp]
    call fx_dw
    mov rdi, [rsp]
    shr rdi, 32
    call fx_dw
    pop rax
    FXB 0x48, 0xF7, 0xE9, 0x48, 0x01, 0xCA, 0x48, 0xC1, 0xFA
    lea esi, [r12 - 1]
    call fx_b
    FXB 0x48, 0x89, 0xC8, 0x48, 0xC1, 0xF8, 0x3F, 0x48, 0x29, 0xC2
    cmp r13, '/'
    jne .rem
    FXB 0x48, 0x89, 0xD0        ; mov rax, rdx
    jmp .done
.rem:
    FXB 0x48, 0x69, 0xD2        ; imul rdx, rdx, d
    mov rdi, rbx
    call fx_dw
    FXB 0x48, 0x89, 0xC8, 0x48, 0x29, 0xD0
.done:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = float expression -> eax 1: literals, float variables and + - *
fx_check_float:
    push rbx
    mov rbx, rdi
    cmp qword [rbx + ASTNode.ty], TY_FLOAT
    jne .no
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_LITERAL
    je .yes
    cmp rax, AST_IDENT
    je .id
    cmp rax, AST_BIN_OP
    jne .no
    cmp qword [rbx + ASTNode.val_len], 1
    jne .no
    mov rax, [rbx + ASTNode.val]
    cmp byte [rax], '+'
    je .bin
    cmp byte [rax], '-'
    je .bin
    cmp byte [rax], '*'
    jne .no
.bin:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_float
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_float
    jmp .o
.id:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    cmp rax, -1
    je .no
    cmp qword [fx_vkind + rax*8], 1
    jne .no
.yes:
    mov eax, 1
    jmp .o
.no:
    xor eax, eax
.o:
    pop rbx
    ret

; rdi = checked float expression: leaves its bits in rax
fx_gen_float:
    push rbx
    mov rbx, rdi
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .id
    cmp rax, AST_BIN_OP
    je .bin
    mov rdi, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    call parse_float_literal
    push rax
    FXB 0x48, 0xB8
    mov rdi, [rsp]
    call fx_dw
    pop rdi
    shr rdi, 32
    call fx_dw
    jmp .o
.id:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    push rax
    FXB 0x4C, 0x89
    pop rax
    lea esi, [rax*8 + 0xE0]
    call fx_b
    jmp .o
.bin:
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_float
    mov rdi, [rbx + ASTNode.child2]
    mov rax, [rdi + ASTNode.type]
    cmp rax, AST_IDENT
    je .rvar
    cmp rax, AST_BIN_OP
    je .rtree
    ; literal right side: load it straight into rcx, no stack round trip
    mov rax, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    mov rdi, rax
    call parse_float_literal
    push rax
    FXB 0x48, 0xB9
    mov rdi, [rsp]
    call fx_dw
    pop rdi
    shr rdi, 32
    call fx_dw
    jmp .ready
.rvar:
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_var
    push rax
    FXB 0x4C, 0x89              ; mov rcx, var
    pop rax
    lea esi, [rax*8 + 0xE1]
    call fx_b
    jmp .ready
.rtree:
    FXB 0x50
    call fx_gen_float
    FXB 0x48, 0x89, 0xC1, 0x58
.ready:
    FXB 0x66, 0x48, 0x0F, 0x6E, 0xC0, 0x66, 0x48, 0x0F, 0x6E, 0xC9, 0xF2, 0x0F
    mov rax, [rbx + ASTNode.val]
    mov sil, 0x58
    cmp byte [rax], '+'
    je .op
    mov sil, 0x5C
    cmp byte [rax], '-'
    je .op
    mov sil, 0x59
.op:
    call fx_b
    FXB 0xC1, 0x66, 0x48, 0x0F, 0x7E, 0xC0
.o:
    pop rbx
    ret

; rdi=name, rsi=len -> rax = struct table offset or -1
fx_find_sv:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    xor ebx, ebx
.l:
    mov rax, rbx
    shr rax, 5
    cmp rax, [fx_nsv]
    jae .none
    mov rdi, r12
    mov rsi, r13
    mov rdx, [fx_sv + rbx]
    mov rcx, [fx_sv + rbx + 8]
    call fx_name_eq
    test eax, eax
    jnz .hit
    add rbx, 32
    jmp .l
.hit:
    mov rax, rbx
    jmp .o
.none:
    mov rax, -1
.o:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = VAR_DECL -> eax 0 not struct code, 1 accepted, 2 reject
fx_check_sdecl:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_sv
    mov r14, rax
    mov r12, [rbx + ASTNode.child1]
    cmp qword [r12 + ASTNode.type], AST_STRUCT_LIT
    je .lit
    xor eax, eax
    cmp r14, -1
    je .o
    jmp .no                     ; a struct variable never becomes something else
.lit:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    cmp rax, -1
    jne .no
    mov r12, [r12 + ASTNode.child1]
    xor r13, r13                ; field count
.f:
    test r12, r12
    jz .done
    cmp r14, -1
    je .val
    mov rdi, r14
    mov rsi, r12
    call fx_slot_of
    cmp rax, -1
    je .no
.val:
    mov rdi, [r12 + ASTNode.child1]
    cmp qword [rdi + ASTNode.ty], TY_FLOAT
    je .no
    call fx_check_expr
    test eax, eax
    jz .no
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .f
.done:
    cmp r14, -1
    je .first
    mov rax, [fx_sv + r14 + 16]
    mov rax, [rax + ASTNode.child1]
.cnt:
    test rax, rax
    jz .cnt_done
    dec r13
    mov rax, [rax + ASTNode.next]
    jmp .cnt
.cnt_done:
    test r13, r13
    jnz .no
    jmp .yes
.first:
    mov rax, [fx_nvars]
    add rax, r13
    cmp rax, MAXV
    ja .no
    mov rcx, [fx_nsv]
    cmp rcx, 4
    jae .no
    shl rcx, 5
    mov rax, [rbx + ASTNode.val]
    mov [fx_sv + rcx], rax
    mov rax, [rbx + ASTNode.val_len]
    mov [fx_sv + rcx + 8], rax
    mov rax, [rbx + ASTNode.child1]
    mov [fx_sv + rcx + 16], rax
    mov rax, [fx_nvars]
    mov [fx_sv + rcx + 24], rax
    inc qword [fx_nsv]
.slot:                          ; reserve anonymous registers (length 0 matches no name)
    test r13, r13
    jz .yes
    mov rax, [fx_nvars]
    shl rax, 4
    mov qword [fx_vars + rax], 0
    mov qword [fx_vars + rax + 8], 0
    inc qword [fx_nvars]
    dec r13
    jmp .slot
.yes:
    mov eax, 1
    jmp .o
.no:
    mov eax, 2
.o:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = FIELD_ACCESS -> rax = register slot or -1
fx_field_slot:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .no
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_sv
    cmp rax, -1
    je .no
    mov r13, [fx_sv + rax + 24]
    mov r12, [fx_sv + rax + 16]
    mov r12, [r12 + ASTNode.child1]
.l:
    test r12, r12
    jz .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [r12 + ASTNode.val]
    mov rcx, [r12 + ASTNode.val_len]
    call fx_name_eq
    test eax, eax
    jnz .hit
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .l
.hit:
    mov rax, r13
    jmp .o
.no:
    mov rax, -1
.o:
    pop r13
    pop r12
    pop rbx
    ret

; rdi = struct VAR_DECL: evaluate every field first, then assign the registers
fx_gen_sdecl:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_sv
    mov r14, rax
    mov r12, [rbx + ASTNode.child1]
    mov r12, [r12 + ASTNode.child1]
    xor r13, r13
.push:
    test r12, r12
    jz .p
    mov rdi, [r12 + ASTNode.child1]
    call fx_gen_expr
    FXB 0x50
    mov rdi, r14
    mov rsi, r12
    call fx_slot_of
    push rax                    ; compile-time: slot for the matching pop
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .push
.p:
    test r13, r13
    jz .o
    pop r12
    FXB 0x41
    lea esi, [r12 + 0x5C]
    call fx_b
    dec r13
    jmp .p
.o:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = struct table offset, rsi = node whose val is a field name -> rax = slot or -1
fx_slot_of:
    push rbx
    push r12
    push r13
    mov rbx, rsi
    mov r13, [fx_sv + rdi + 24]
    mov r12, [fx_sv + rdi + 16]
    mov r12, [r12 + ASTNode.child1]
.l:
    test r12, r12
    jz .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [r12 + ASTNode.val]
    mov rcx, [r12 + ASTNode.val_len]
    call fx_name_eq
    test eax, eax
    jnz .hit
    inc r13
    mov r12, [r12 + ASTNode.next]
    jmp .l
.hit:
    mov rax, r13
    jmp .o
.no:
    mov rax, -1
.o:
    pop r13
    pop r12
    pop rbx
    ret

; rdi=first stmt of a chain -> eax 1 if every statement is supported
fx_check_stmts:
    push rbx
    mov rbx, rdi
.lp:
    test rbx, rbx
    jz .yes
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_BLOCK
    je .block
    cmp rax, AST_VAR_DECL
    je .var
    cmp rax, AST_RETURN
    je .ret
    cmp rax, AST_IF
    je .if
    cmp rax, AST_ELIF
    je .if
    cmp rax, AST_ELSE
    je .else
    cmp rax, AST_WHILE
    je .while
    cmp rax, AST_LOOP
    je .loop
    cmp rax, AST_BREAK
    je .break
    cmp rax, AST_FOR
    je .for
    cmp rax, AST_EXPR_STMT
    je .expr
.no:
    xor eax, eax
    pop rbx
    ret
.block:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_stmts
    test eax, eax
    jz .no
    jmp .nx
.var:
    cmp qword [rbx + ASTNode.child2], 0
    jne .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_arr
    cmp rax, -1
    jne .no                     ; arrays are never reassigned
    cmp qword [fx_narr], 0
    je .var_go
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_bnd
    cmp rax, -1
    jne .no                     ; a proven loop index is never assigned
.var_go:
    mov rdi, rbx
    call fx_check_sdecl         ; eax: 0 = not a struct, 1 = accepted, 2 = reject
    cmp eax, 1
    je .nx
    cmp eax, 2
    je .no
    mov rdi, [rbx + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_LIST_LIT
    jne .var_scalar
    mov rdi, rbx
    call fx_add_arr
    test eax, eax
    jz .no
    jmp .nx
.var_scalar:
    cmp qword [rdi + ASTNode.ty], TY_FLOAT
    jne .var_int
    call fx_check_float
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    cmp rax, -1
    je .fnew
    cmp qword [fx_vkind + rax*8], 1
    jne .no                     ; a variable never changes kind
    jmp .nx
.fnew:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_get_var
    cmp rax, -1
    je .no
    mov qword [fx_vkind + rax*8], 1
    jmp .nx
.var_int:
    push rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    pop rdi
    cmp rax, -1
    je .var_int_ok
    cmp qword [fx_vkind + rax*8], 1
    je .no
.var_int_ok:
    call fx_check_expr
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_get_var
    cmp rax, -1
    je .no
    jmp .nx
.ret:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_expr
    test eax, eax
    jz .no
    jmp .nx
.if:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_cond
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_stmts
    test eax, eax
    jz .no
    mov rdi, [rbx + ASTNode.child3]
    call fx_check_stmts
    test eax, eax
    jz .no
    jmp .nx
.else:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_stmts
    test eax, eax
    jz .no
    jmp .nx
.while:
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_cond
    test eax, eax
    jz .no
    inc qword [fx_cdepth]
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_stmts
    dec qword [fx_cdepth]
    test eax, eax
    jz .no
    jmp .nx
.loop:
    inc qword [fx_cdepth]
    mov rdi, [rbx + ASTNode.child1]
    call fx_check_stmts
    dec qword [fx_cdepth]
    test eax, eax
    jz .no
    jmp .nx
.break:
    cmp qword [fx_cdepth], 0
    je .no
    jmp .nx
.for:
    mov rdi, rbx
    call fx_check_for
    test eax, eax
    jz .no
    jmp .nx
.expr:
    mov rdi, [rbx + ASTNode.child1]
    test rdi, rdi
    jz .no
    cmp qword [rdi + ASTNode.type], AST_CALL
    jne .no
    call fx_check_call
    test eax, eax
    jz .no
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.yes:
    mov eax, 1
    pop rbx
    ret

; --------------------------------------------------------------- generation
; rdi=literal node -> rax = value loaded into rax at runtime
fx_gen_lit:
    push rbx
    mov rsi, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    mov r8, [rdi + ASTNode.line]
    mov rdi, rsi
    call parse_dec_int
    mov rbx, rax
    mov rax, rbx
    shr rax, 31
    jnz .big
    mov sil, 0xB8               ; mov eax, imm32
    call fx_b
    mov rdi, [fx_buf]
    mov esi, ebx
    call emit_dword
    pop rbx
    ret
.big:
    mov sil, 0x48
    call fx_b
    mov sil, 0xB8
    call fx_b
    mov rdi, [fx_buf]
    mov rsi, rbx
    call emit_qword
    pop rbx
    ret

; rdi=ident node of the inlined callee -> rax matching caller argument node or 0
fx_inl_resolve:
    push rbx
    push r12
    mov rbx, rdi
    mov rax, [fx_inl]
    mov r12, [rax + ASTNode.child1]         ; callee params
    mov rax, [fx_inl_call]
    mov rax, [rax + ASTNode.child1]         ; call args
.lp:
    test r12, r12
    jz .none
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [r12 + ASTNode.val]
    mov rcx, [r12 + ASTNode.val_len]
    push rax
    call fx_name_eq
    mov rcx, rax
    pop rax
    test ecx, ecx
    jnz .found
    mov r12, [r12 + ASTNode.next]
    mov rax, [rax + ASTNode.next]
    jmp .lp
.found:
    jmp .out
.none:
    xor eax, eax
.out:
    pop r12
    pop rbx
    ret

; rdi=expr: emit code leaving its value in rax (resolves inlined-callee params)
fx_gen_expr:
    cmp qword [fx_inl], 0
    je fx_gen_expr_raw
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne fx_gen_expr_raw
    push rdi
    call fx_inl_resolve
    pop rdi
    test rax, rax
    jz fx_gen_expr_raw
    mov rdi, rax                ; caller-scope literal/ident: generate with inlining off
    push qword [fx_inl]
    mov qword [fx_inl], 0
    call fx_gen_expr_raw
    pop qword [fx_inl]
    ret

fx_gen_expr_raw:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    cmp qword [rbx + ASTNode.ty], TY_FLOAT
    jne .not_float
    mov rdi, rbx
    call fx_gen_float
    jmp .out
.not_float:
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_LITERAL
    je .lit
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_BIN_OP
    je .bin
    cmp rax, AST_UN_OP
    je .un
    cmp rax, AST_TERNARY
    je .tern
    cmp rax, AST_INDEX
    je .index
    cmp rax, AST_FIELD_ACCESS
    jne .call
    mov rdi, rbx
    call fx_field_slot
    mov r12, rax
    FXB 0x4C, 0x89
    lea esi, [r12*8 + 0xE0]
    call fx_b
    jmp .out

.index:
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_arr
    mov r13, rax
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_expr
    mov rdi, r13
    call fx_emit_load
    jmp .out

.tern:
    mov rdi, [rbx + ASTNode.child1]
    call fx_cond_jfalse
    mov r12, rax                ; false-branch patch list
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_expr
    call fx_jmp
    mov r13, rax
    mov rdi, r12
    call fx_patch_list
    mov rdi, [rbx + ASTNode.child3]
    call fx_gen_expr
    mov rdi, r13
    call fx_patch_here
    jmp .out

.lit:
    mov rdi, rbx
    call fx_gen_lit
    jmp .out
.ident:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    mov r12, rax
    mov sil, 0x4C               ; mov rax, r12+i
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r12*8 + 0xE0]
    call fx_b
    jmp .out
.un:
    mov rax, [rbx + ASTNode.val]
    cmp byte [rax], '~'
    jne .un_neg
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov sil, 0x48               ; not rax
    call fx_b
    mov sil, 0xF7
    call fx_b
    mov sil, 0xD0
    call fx_b
    jmp .out
.un_neg:
    mov r12, [rbx + ASTNode.child1]
    cmp qword [r12 + ASTNode.type], AST_LITERAL
    jne .un_gen
    ; -<literal>: fold, so INT64_MIN (magnitude 9223372036854775808) parses
    mov rdi, [r12 + ASTNode.val]
    mov rcx, [r12 + ASTNode.val_len]
    mov esi, 1
    mov r8, [r12 + ASTNode.line]
    call parse_int_literal
    neg rax
    mov r12, rax
    movsxd rcx, eax
    cmp rcx, rax
    jne .un_big
    mov sil, 0x48               ; mov rax, imm32 (sign-extended)
    call fx_b
    mov sil, 0xC7
    call fx_b
    mov sil, 0xC0
    call fx_b
    mov rdi, [fx_buf]
    mov esi, r12d
    call emit_dword
    jmp .out
.un_big:
    mov sil, 0x48
    call fx_b
    mov sil, 0xB8
    call fx_b
    mov rdi, [fx_buf]
    mov rsi, r12
    call emit_qword
    jmp .out
.un_gen:
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    lea rsi, [neg_rax]
    mov edx, 3
    call fx_emit
    jmp .out
.bin:
    ; x / K and x % K with a literal K >= 2: multiply by a reciprocal instead of idiv
    mov rax, [rbx + ASTNode.val]
    cmp qword [rbx + ASTNode.val_len], 1
    jne .no_magic
    cmp byte [rax], '/'
    je .magic_try
    cmp byte [rax], '%'
    jne .no_magic
.magic_try:
    mov rdi, [rbx + ASTNode.child2]
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .no_magic
    call fx_small_lit
    cmp rax, 2
    jl .no_magic
    cmp rax, 0x7FFFFFFF
    jg .no_magic
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov rdi, [rbx + ASTNode.child2]
    call fx_small_lit
    mov rdi, rax
    mov rax, [rbx + ASTNode.val]
    movzx esi, byte [rax]
    call fx_emit_magic
    jmp .out
.no_magic:
    mov rdi, rbx
    call fx_opclass
    mov r12d, eax
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    cmp r12d, 7
    je .is_div
    cmp r12d, 8
    je .is_div
    cmp r12d, 9
    je .is_div
    cmp r12d, 10
    je .is_div
    mov edi, r12d
    mov rsi, [rbx + ASTNode.child2]
    call fx_apply
    jmp .bin_done
.is_div:
    mov edi, r12d
    mov rsi, [rbx + ASTNode.child2]
    call fx_div
.bin_done:
    cmp r12d, 11
    jb .out
    ; compare as a value: setcc al; movzx eax, al
    mov sil, 0x0F
    call fx_b
    lea rax, [setcc_op]
    movzx esi, byte [rax + r12 - 11]
    call fx_b
    mov sil, 0xC0
    call fx_b
    lea rsi, [movzx_al]
    mov edx, 3
    call fx_emit
    jmp .out

.call:
    cmp qword [rbx + ASTNode.val_len], 5
    jne .ucall
    ; print(expr) as a statement-expression
    mov rdi, [rbx + ASTNode.val]
    mov rsi, 5
    mov rdx, s_print
    mov rcx, 5
    call fx_name_eq
    test eax, eax
    jz .ucall
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    lea rsi, [mov_rdi_rax]
    mov edx, 3
    call fx_emit
    mov rax, [rbx + ASTNode.child1]
    cmp qword [rax + ASTNode.ty], TY_FLOAT
    jne .call_int
    ; the float printer overwrites r12-r15, which hold our variables
    FXB 0x41, 0x54, 0x41, 0x55, 0x41, 0x56, 0x41, 0x57, 0xE8
    call fx_pos
    mov rcx, [fx_pflt]
    add rax, 4
    sub rcx, rax
    mov rdi, rcx
    call fx_dw
    FXB 0x41, 0x5F, 0x41, 0x5E, 0x41, 0x5D, 0x41, 0x5C
    jmp .out
.call_int:
    mov sil, 0xE8
    call fx_b
    call fx_pos
    mov rcx, [fx_print]
    add rax, 4
    sub rcx, rax
    mov rdi, [fx_buf]
    mov esi, ecx
    call emit_dword
    jmp .out
.ucall:
    ; one level of self-recursion inlining, only inside return expressions
    cmp qword [fx_allow], 0
    je .not_self
    cmp qword [fx_si], SELFDEPTH
    jae .not_self
    cmp qword [fx_sdepth], 0
    jne .not_self
    mov rax, [fx_self]
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    mov rdx, [rax + ASTNode.val]
    mov rcx, [rax + ASTNode.val_len]
    call fx_name_eq
    test eax, eax
    jz .not_self
    mov rax, [fx_self]
    mov rdi, [rax + ASTNode.child2]
    xor esi, esi                ; return counter
    call fx_self_shape
    test eax, eax
    jz .not_self
    cmp rsi, 16
    ja .not_self
    xor r12, r12                ; save current params
.si_save:
    cmp r12, [fx_nvars]
    jae .si_args
    mov sil, 0x41
    call fx_b
    lea esi, [r12 + 0x54]       ; push r12+i
    call fx_b
    inc r12
    jmp .si_save
.si_args:                       ; evaluate arguments while params are intact
    mov r13, [rbx + ASTNode.child1]
.si_arg:
    test r13, r13
    jz .si_load
    mov rdi, r13
    call fx_gen_expr
    mov sil, 0x50
    call fx_b
    mov r13, [r13 + ASTNode.next]
    jmp .si_arg
.si_load:
    mov r12, [fx_nvars]
.si_ld:
    test r12, r12
    jz .si_body
    dec r12
    mov sil, 0x41
    call fx_b
    lea esi, [r12 + 0x5C]       ; pop new value into r12+i
    call fx_b
    jmp .si_ld
.si_body:
    inc qword [fx_si]
    push qword [fx_nsret]       ; this level's returns start here
    push qword [fx_allow]
    mov rax, [fx_self]
    mov rdi, [rax + ASTNode.child2]
    call fx_gen_stmts
    mov sil, 0x31               ; falling off the end returns 0
    call fx_b
    mov sil, 0xC0
    call fx_b
    dec qword [fx_si]
    pop qword [fx_allow]
    mov r12, [rsp]
.si_patch:
    cmp r12, [fx_nsret]
    jae .si_restore
    mov rdi, [fx_sret + r12*8]
    call fx_patch_here
    inc r12
    jmp .si_patch
.si_restore:
    pop qword [fx_nsret]
    mov r12, [fx_nvars]
.si_rs:
    test r12, r12
    jz .out
    dec r12
    mov sil, 0x41
    call fx_b
    lea esi, [r12 + 0x5C]
    call fx_b
    jmp .si_rs
.not_self:
    ; tiny pure callee: expand its expression here, no call at all
    cmp qword [fx_inl], 0
    jne .no_inline
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    test rax, rax
    jz .no_inline
    mov r13, [rax + FN_NODE]
    mov rdi, r13
    mov rsi, rbx
    call fx_can_inline
    test eax, eax
    jz .no_inline
    mov [fx_inl], r13
    mov [fx_inl_call], rbx
    mov rax, [r13 + ASTNode.child2]
    mov rax, [rax + ASTNode.child1]
    mov rdi, [rax + ASTNode.child1]
    call fx_gen_expr
    mov qword [fx_inl], 0
    jmp .out
.no_inline:
    ; no argument contains a call -> evaluate straight into the arg registers
    mov r13, [rbx + ASTNode.child1]
.scan:
    test r13, r13
    jz .direct
    mov rdi, r13
    call fx_has_call
    test eax, eax
    jnz .stack_args
    mov rdi, r13
    call fx_has_div
    test eax, eax
    jnz .stack_args
    mov r13, [r13 + ASTNode.next]
    jmp .scan
.direct:
    xor r12, r12
    mov r13, [rbx + ASTNode.child1]
.dloop:
    test r13, r13
    jz .emit_call
    mov rdi, r13
    call fx_gen_expr
    mov sil, 0x48
    call fx_b
    mov sil, 0x89
    call fx_b
    lea rax, [arg_mv]
    movzx esi, byte [rax + r12]
    call fx_b
    inc r12
    mov r13, [r13 + ASTNode.next]
    jmp .dloop
.stack_args:
    xor r12, r12                ; arg count
    mov r13, [rbx + ASTNode.child1]
.push_args:
    test r13, r13
    jz .pushed
    mov rdi, r13
    call fx_gen_expr
    mov sil, 0x50               ; push rax
    call fx_b
    inc r12
    mov r13, [r13 + ASTNode.next]
    jmp .push_args
.pushed:
    mov r13, r12
.pop_args:
    test r13, r13
    jz .emit_call
    dec r13
    ; pop into rdi/rsi/rdx/rcx by position
    lea rax, [pop_tab]
    movzx esi, byte [rax + r13]
    call fx_b
    jmp .pop_args
.emit_call:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call find_fn_symbol
    mov r12, rax
    mov sil, 0xE8
    call fx_b
    call fx_pos
    add rax, 4
    sub r12, rax
    mov rdi, [fx_buf]
    mov esi, r12d
    call emit_dword
.out:
    pop r13
    pop r12
    pop rbx
    ret


; edi = class (7 '/', 8 '%'), rsi = right operand node; left value in rax -> result in rax.
; Matches the tagged tier: truncating division, "division by zero" trap,
; INT_MIN / -1 is an "integer overflow" trap, INT_MIN % -1 is 0.
fx_div:
    push rbx
    push r12
    push r13
    mov r12d, edi
    mov rbx, rsi
    cmp qword [fx_inl], 0
    je .noinl
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .noinl
    mov rdi, rbx
    call fx_inl_resolve
    test rax, rax
    jz .noinl
    mov rbx, rax
.noinl:
    xor r13d, r13d              ; 1 = divisor is a literal known to be non-zero
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_LITERAL
    je .lit
    jmp .general
.ident:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    mov r13, rax
    mov sil, 0x4C               ; mov rcx, r12+j
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r13*8 + 0xE1]
    call fx_b
    xor r13d, r13d
    jmp .checks
.lit:
    mov rdi, rbx
    call fx_lit_val
    mov rbx, rax
    cmp r12d, 9
    jae .lit_shift
    ; division / modulo by a power of two: shifts instead of idiv (truncating, like idiv)
    cmp rbx, 2
    jb .lit_plain
    lea rax, [rbx - 1]
    test rax, rbx
    jnz .lit_plain
    cmp rbx, 0x40000000
    ja .lit_plain
    bsf r13, rbx                ; k = log2(divisor)
    lea rsi, [mov_rcx_rax]      ; mov rcx, rax
    mov edx, 3
    call fx_emit
    mov sil, 0x48               ; sar rcx, 63
    call fx_b
    mov sil, 0xC1
    call fx_b
    mov sil, 0xF9
    call fx_b
    mov sil, 63
    call fx_b
    mov sil, 0x48               ; shr rcx, 64-k
    call fx_b
    mov sil, 0xC1
    call fx_b
    mov sil, 0xE9
    call fx_b
    mov esi, 64
    sub esi, r13d
    call fx_b
    mov sil, 0x48               ; add rax, rcx
    call fx_b
    mov sil, 0x01
    call fx_b
    mov sil, 0xC8
    call fx_b
    cmp r12d, 8
    je .pow2_mod
    mov sil, 0x48               ; sar rax, k
    call fx_b
    mov sil, 0xC1
    call fx_b
    mov sil, 0xF8
    call fx_b
    mov esi, r13d
    call fx_b
    jmp .out
.pow2_mod:
    mov sil, 0x48               ; and rax, 2^k - 1
    call fx_b
    mov sil, 0x25
    call fx_b
    lea esi, [rbx - 1]
    mov rdi, [fx_buf]
    call emit_dword
    mov sil, 0x48               ; sub rax, rcx
    call fx_b
    mov sil, 0x29
    call fx_b
    mov sil, 0xC8
    call fx_b
    jmp .out
.lit_shift:                     ; shl/sar rax, imm8 (count masked to 6 bits)
    mov sil, 0x48
    call fx_b
    mov sil, 0xC1
    call fx_b
    mov sil, 0xE0
    cmp r12d, 9
    je .ls_emit
    mov sil, 0xF8
.ls_emit:
    call fx_b
    mov esi, ebx
    and esi, 63
    call fx_b
    jmp .out
.lit_plain:
    xor r13d, r13d
    test rbx, rbx
    setnz r13b
    mov rax, rbx
    shr rax, 31
    jnz .lit_big
    mov sil, 0x48               ; mov rcx, imm32
    call fx_b
    mov sil, 0xC7
    call fx_b
    mov sil, 0xC1
    call fx_b
    mov rdi, [fx_buf]
    mov esi, ebx
    call emit_dword
    jmp .checks
.lit_big:
    mov sil, 0x48               ; mov rcx, imm64
    call fx_b
    mov sil, 0xB9
    call fx_b
    mov rdi, [fx_buf]
    mov rsi, rbx
    call emit_qword
    jmp .checks
.general:
    mov rdi, rbx
    call fx_has_call
    test eax, eax
    jnz .push_path
    mov rax, [fx_depth]
    cmp rax, 3
    jae .push_path
    mov r13, rax
    mov sil, 0x49               ; mov r8+d, rax
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r13 + 0xC0]
    call fx_b
    inc qword [fx_depth]
    mov rdi, rbx
    call fx_gen_expr
    dec qword [fx_depth]
    lea rsi, [mov_rcx_rax]
    mov edx, 3
    call fx_emit
    mov sil, 0x4C               ; mov rax, r8+d
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r13*8 + 0xC0]
    call fx_b
    xor r13d, r13d
    jmp .checks
.push_path:
    mov sil, 0x50
    call fx_b
    mov rdi, rbx
    call fx_gen_expr
    lea rsi, [mov_rcx_rax]
    mov edx, 3
    call fx_emit
    mov sil, 0x58
    call fx_b
    xor r13d, r13d
.checks:
    cmp r12d, 9
    jae .shift
    test r13d, r13d
    jnz .do
    mov sil, 0x48               ; test rcx, rcx
    call fx_b
    mov sil, 0x85
    call fx_b
    mov sil, 0xC9
    call fx_b
    mov sil, 0x0F               ; je division-by-zero trap
    call fx_b
    mov sil, 0x84
    call fx_b
    call fx_pos
    mov rcx, [fx_divz]
    sub rcx, rax
    sub rcx, 4
    mov rdi, [fx_buf]
    mov esi, ecx
    call emit_dword
    mov sil, 0x48               ; cmp rcx, -1
    call fx_b
    mov sil, 0x83
    call fx_b
    mov sil, 0xF9
    call fx_b
    mov sil, 0xFF
    call fx_b
    cmp r12d, 7
    jne .mod_m1
    mov sil, 0x75               ; jne over the INT_MIN test
    call fx_b
    mov sil, 19
    call fx_b
    mov sil, 0x49               ; mov r11, 0x8000000000000000
    call fx_b
    mov sil, 0xBB
    call fx_b
    mov rdi, [fx_buf]
    xor esi, esi
    call emit_dword
    mov esi, 0x80000000
    call emit_dword
    mov sil, 0x4C               ; cmp rax, r11
    call fx_b
    mov sil, 0x39
    call fx_b
    mov sil, 0xD8
    call fx_b
    mov sil, 0x0F               ; je integer-overflow trap
    call fx_b
    mov sil, 0x84
    call fx_b
    call fx_pos
    mov rcx, [fx_ovf]
    sub rcx, rax
    sub rcx, 4
    mov rdi, [fx_buf]
    mov esi, ecx
    call emit_dword
    jmp .do
.mod_m1:
    mov sil, 0x75               ; x % -1 == 0 (and must not reach idiv)
    call fx_b
    mov sil, 4
    call fx_b
    mov sil, 0x31
    call fx_b
    mov sil, 0xC0
    call fx_b
    mov sil, 0xEB
    call fx_b
    mov sil, 8
    call fx_b
.do:
    mov sil, 0x48               ; cqo
    call fx_b
    mov sil, 0x99
    call fx_b
    mov sil, 0x48               ; idiv rcx
    call fx_b
    mov sil, 0xF7
    call fx_b
    mov sil, 0xF9
    call fx_b
    cmp r12d, 8
    jne .out
    mov sil, 0x48               ; mov rax, rdx
    call fx_b
    mov sil, 0x89
    call fx_b
    mov sil, 0xD0
    call fx_b
    jmp .out
.shift:                         ; shl/sar rax, cl (count masked to 6 bits, as on the tagged tier)
    mov sil, 0x48
    call fx_b
    mov sil, 0xD3
    call fx_b
    mov sil, 0xE0               ; shl
    cmp r12d, 9
    je .sh_emit
    mov sil, 0xF8               ; sar
.sh_emit:
    call fx_b
.out:
    pop r13
    pop r12
    pop rbx
    ret

; edi = op class, rsi = right operand node: rax = rax <op> right
; compare classes (>=11) use the cmp opcode and leave flags
fx_apply:
    push rbx
    push r12
    push r13
    mov r12d, edi
    mov rbx, rsi
    cmp qword [fx_inl], 0
    je .noinl
    cmp qword [rbx + ASTNode.type], AST_IDENT
    jne .noinl
    mov rdi, rbx
    call fx_inl_resolve
    test rax, rax
    jz .noinl
    mov rbx, rax
.noinl:
    mov r13d, r12d
    cmp r13d, 11
    jb .have
    xor r13d, r13d              ; table index 0 = cmp
.have:
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_IDENT
    je .ident
    cmp rax, AST_LITERAL
    jne .general
    ; literal that fits a sign-extended imm32?
    mov rdi, rbx
    mov rsi, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    mov r8, [rbx + ASTNode.line]
    mov rdi, rsi
    call parse_dec_int
    mov rcx, rax
    shr rcx, 31
    jnz .general_big
    mov sil, 0x48
    call fx_b
    lea rcx, [imm_op]
    movzx esi, byte [rcx + r13]
    call fx_b
    cmp r13d, 3
    jne .imm_val
    mov sil, 0xC0               ; imul rax, rax, imm32 modrm
    call fx_b
.imm_val:
    mov rdi, [fx_buf]
    mov esi, eax
    call emit_dword
    jmp .out
.general_big:
    ; mov r11, imm64 ; op rax, r11
    mov rbx, rax
    mov sil, 0x49
    call fx_b
    mov sil, 0xBB
    call fx_b
    mov rdi, [fx_buf]
    mov rsi, rbx
    call emit_qword
    mov sil, 0x49
    call fx_b
    cmp r13d, 3
    jne .g_plain
    mov sil, 0x0F
    call fx_b
.g_plain:
    lea rcx, [rr_op]
    movzx esi, byte [rcx + r13]
    call fx_b
    mov sil, 0xC3
    call fx_b
    jmp .out
.ident:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    mov rbx, rax
    mov sil, 0x49               ; op rax, r12+i
    call fx_b
    cmp r13d, 3
    jne .id_plain
    mov sil, 0x0F
    call fx_b
.id_plain:
    lea rcx, [rr_op]
    movzx esi, byte [rcx + r13]
    call fx_b
    lea esi, [rbx + 0xC4]
    call fx_b
    jmp .out
.general:
    mov rdi, rbx
    call fx_has_call
    test eax, eax
    jnz .push_path
    mov rax, [fx_depth]
    cmp rax, 3
    jae .push_path
    ; keep the left value in temp register r8+depth instead of the stack
    mov r12, rax
    mov sil, 0x49
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r12 + 0xC0]       ; mov r8+d, rax
    call fx_b
    inc qword [fx_depth]
    mov rdi, rbx
    call fx_gen_expr
    dec qword [fx_depth]
    cmp r13d, 2
    je .t_sub
    test r13d, r13d
    jz .t_cmp
    mov sil, 0x49
    call fx_b
    cmp r13d, 3
    jne .t_plain
    mov sil, 0x0F
    call fx_b
.t_plain:
    lea rcx, [rr_op]
    movzx esi, byte [rcx + r13]
    call fx_b
    lea esi, [r12 + 0xC0]       ; op rax, r8+d (commutative ops only)
    call fx_b
    jmp .out
.t_sub:                         ; r8+d = r8+d - rax ; rax = r8+d
    mov sil, 0x49
    call fx_b
    mov sil, 0x29
    call fx_b
    lea esi, [r12 + 0xC0]
    call fx_b
    mov sil, 0x4C
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r12*8 + 0xC0]     ; mov rax, r8+d
    call fx_b
    jmp .out
.t_cmp:                         ; cmp r8+d, rax  (left - right)
    mov sil, 0x49
    call fx_b
    mov sil, 0x39
    call fx_b
    lea esi, [r12 + 0xC0]
    call fx_b
    jmp .out
.push_path:
    mov sil, 0x50               ; push rax
    call fx_b
    mov rdi, rbx
    call fx_gen_expr
    lea rsi, [mov_rcx_rax]
    mov edx, 3
    call fx_emit
    mov sil, 0x58               ; pop rax
    call fx_b
.rcx_op:
    mov sil, 0x48
    call fx_b
    cmp r13d, 3
    jne .rc_plain
    mov sil, 0x0F
    call fx_b
.rc_plain:
    lea rcx, [rr_op]
    movzx esi, byte [rcx + r13]
    call fx_b
    mov sil, 0xC1
    call fx_b
.out:
    pop r13
    pop r12
    pop rbx
    ret

; ---- conditions: jump lists
; fx_pl is a stack of pending rel32 patch positions. fx_cond(node, want_true) emits code
; that falls through when `node` is NOT want_true and jumps (position pushed) when it is.
fx_pl_push:                     ; rax = position
    mov rcx, [fx_npl]
    mov [fx_pl + rcx*8], rax
    inc qword [fx_npl]
    ret

; rdi = base: patch every pending jump from base up to here, drop them
fx_patch_list:
    push rbx
    push r12
    mov r12, rdi
    mov rbx, [fx_npl]
.lp:
    cmp rbx, r12
    jbe .done
    dec rbx
    mov rdi, [fx_pl + rbx*8]
    call fx_patch_here
    jmp .lp
.done:
    mov [fx_npl], r12
    pop r12
    pop rbx
    ret

; rdi = base, rsi = mid: patch entries [base,mid) to here and close the gap
fx_patch_range:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov r13, rsi
    mov rbx, r12
.lp:
    cmp rbx, r13
    jae .shift
    mov rdi, [fx_pl + rbx*8]
    call fx_patch_here
    inc rbx
    jmp .lp
.shift:
    mov rcx, r13
    mov rdx, r12
.sh:
    cmp rcx, [fx_npl]
    jae .fin
    mov rax, [fx_pl + rcx*8]
    mov [fx_pl + rdx*8], rax
    inc rcx
    inc rdx
    jmp .sh
.fin:
    mov [fx_npl], rdx
    pop r13
    pop r12
    pop rbx
    ret

; rdi = condition: jump when it is FALSE. rax = list base (pass to fx_patch_list)
fx_cond_jfalse:
    mov rax, [fx_npl]
    push rax
    xor esi, esi
    call fx_cond
    pop rax
    ret

; rdi = node, esi = want_true (0: jump when false, 1: jump when true)
fx_cond:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12d, esi
    cmp qword [rbx + ASTNode.type], AST_UN_OP
    jne .binop
    call fx_is_not
    test eax, eax
    jz .leaf
    mov rdi, [rbx + ASTNode.child1]
    mov esi, r12d
    xor esi, 1
    call fx_cond
    jmp .out
.binop:
    cmp qword [rbx + ASTNode.type], AST_BIN_OP
    jne .leaf
    mov rdi, rbx
    call fx_opclass
    mov r13d, eax
    cmp eax, 21
    je .and
    cmp eax, 22
    je .or
    cmp eax, 11
    jb .leaf
    ; comparison
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov edi, r13d
    mov rsi, [rbx + ASTNode.child2]
    call fx_apply
    lea rax, [jcc_inv]
    test r12d, r12d
    jz .cmp_j
    lea rax, [jcc_tab]
.cmp_j:
    movzx edi, byte [rax + r13 - 11]
    call fx_jcc
    call fx_pl_push
    jmp .out
.and:
    test r12d, r12d
    jnz .and_true
    mov rdi, [rbx + ASTNode.child1]
    xor esi, esi
    call fx_cond
    mov rdi, [rbx + ASTNode.child2]
    xor esi, esi
    call fx_cond
    jmp .out
.and_true:
    mov r14, [fx_npl]
    mov rdi, [rbx + ASTNode.child1]
    xor esi, esi
    call fx_cond
    mov r13, [fx_npl]
    mov rdi, [rbx + ASTNode.child2]
    mov esi, 1
    call fx_cond
    mov rdi, r14
    mov rsi, r13
    call fx_patch_range
    jmp .out
.or:
    test r12d, r12d
    jz .or_false
    mov rdi, [rbx + ASTNode.child1]
    mov esi, 1
    call fx_cond
    mov rdi, [rbx + ASTNode.child2]
    mov esi, 1
    call fx_cond
    jmp .out
.or_false:
    mov r14, [fx_npl]
    mov rdi, [rbx + ASTNode.child1]
    mov esi, 1
    call fx_cond
    mov r13, [fx_npl]
    mov rdi, [rbx + ASTNode.child2]
    xor esi, esi
    call fx_cond
    mov rdi, r14
    mov rsi, r13
    call fx_patch_range
    jmp .out
.leaf:
    mov rdi, rbx
    call fx_gen_expr
    lea rsi, [test_rax]
    mov edx, 3
    call fx_emit
    mov edi, 0x84               ; je: jump when zero (false)
    test r12d, r12d
    jz .leaf_j
    mov edi, 0x85               ; jne: jump when non-zero (true)
.leaf_j:
    call fx_jcc
    call fx_pl_push
.out:
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

fx_epilogue:
    push rbx
    mov rax, [fx_sdepth]
    test rax, rax
    jz .nopop
    shl eax, 3
    mov ebx, eax
    mov sil, 0x48               ; add rsp, 8*depth
    call fx_b
    mov sil, 0x83
    call fx_b
    mov sil, 0xC4
    call fx_b
    mov esi, ebx
    call fx_b
.nopop:
    cmp qword [fx_acc], 0
    je .noacc
    FXB 0x5B                    ; pop rbx
.noacc:
    mov rbx, [fx_nvars]
.lp:
    test rbx, rbx
    jz .tail
    dec rbx
    mov sil, 0x41
    call fx_b
    lea esi, [rbx + 0x5C]       ; pop r12+i
    call fx_b
    jmp .lp
.tail:
    mov sil, 0xBA               ; mov edx, 1 (INT tag for tagged callers)
    call fx_b
    mov rdi, [fx_buf]
    mov esi, 1
    call emit_dword
    mov sil, 0xC3
    call fx_b
    pop rbx
    ret


; rdi = base: patch every break jump recorded since base to here
fx_patch_breaks:
    push rbx
    push r12
    mov r12, rdi
    mov rbx, [fx_nbrk]
.lp:
    cmp rbx, r12
    jbe .done
    dec rbx
    mov rdi, [fx_brk + rbx*8]
    call fx_patch_here
    jmp .lp
.done:
    mov [fx_nbrk], r12
    pop r12
    pop rbx
    ret

; rdi = FOR node. The loop variable is a normal register variable; `stop` is
; evaluated once; the variable ends at the first value that fails the test.
fx_gen_for:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    mov r12, rax                ; loop variable register index
    mov r13, [rbx + ASTNode.child1]
    mov r13, [r13 + ASTNode.child1]       ; first range argument
    ; count args and locate start / stop / step
    xor ecx, ecx
    mov rax, r13
.cnt:
    test rax, rax
    jz .cnt_d
    inc ecx
    mov rax, [rax + ASTNode.next]
    jmp .cnt
.cnt_d:
    mov r14, r13                ; stop node (default: first arg)
    xor r15d, r15d              ; start node (0 = literal 0)
    cmp ecx, 1
    je .have
    mov r15, r13
    mov r14, [r13 + ASTNode.next]
.have:
    ; unroll short constant ranges in array code; every bounds check stays
    cmp ecx, 1
    jne .no_unroll
    cmp qword [fx_narr], 0
    je .no_unroll
    cmp qword [r14 + ASTNode.type], AST_LITERAL
    jne .no_unroll
    push rcx
    mov rdi, r14
    call fx_small_lit
    pop rcx
    cmp rax, 16
    ja .no_unroll               ; unsigned: also rejects -1
    mov r14, rax
    mov rax, [rbx + ASTNode.child2]
    cmp qword [rax + ASTNode.type], AST_BLOCK
    jne .shape
    mov rax, [rax + ASTNode.child1]
.shape:                         ; assignments only: no break / continue / nesting
    test rax, rax
    jz .unroll
    cmp qword [rax + ASTNode.type], AST_VAR_DECL
    jne .keep_loop
    mov rax, [rax + ASTNode.next]
    jmp .shape
.keep_loop:
    mov r14, r13
    jmp .no_unroll
.unroll:
    xor r15d, r15d
.u:
    mov sil, 0x49               ; mov r12+v, imm32
    call fx_b
    mov sil, 0xC7
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    mov rdi, r15
    call fx_dw
    cmp r15, r14
    je .u_done                  ; var finishes equal to the stop value
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_stmts
    inc r15
    jmp .u
.u_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret
.no_unroll:
    push rcx                    ; arg count
    ; init: v = start (or 0)
    test r15, r15
    jnz .init_expr
    mov sil, 0x49               ; mov r12+v, 0
    call fx_b
    mov sil, 0xC7
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    mov rdi, [fx_buf]
    xor esi, esi
    call emit_dword
    jmp .init_done
.init_expr:
    mov rdi, r15
    call fx_gen_expr
    mov sil, 0x49               ; mov r12+v, rax
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
.init_done:
    pop rcx
    ; step
    mov r15d, 1                 ; step value
    cmp ecx, 3
    jne .step_done
    mov rdi, [r14 + ASTNode.next]
    call fx_step_val
    mov r15, rax
.step_done:
    ; stop: literal that fits imm32 is compared directly, otherwise kept on the stack
    xor eax, eax                ; r? mode flag kept in rax -> save in stack slot below
    push rax                    ; [rsp] = 0 imm mode / 1 stack mode
    cmp qword [r14 + ASTNode.type], AST_LITERAL
    jne .stop_stack
    mov rdi, r14
    call fx_lit_val
    mov rcx, rax
    shr rcx, 31
    jnz .stop_stack
    mov r14, rax                ; stop value (imm)
    jmp .head
.stop_stack:
    mov rdi, r14
    call fx_gen_expr
    mov sil, 0x50               ; push rax
    call fx_b
    inc qword [fx_sdepth]
    mov qword [rsp], 1
.head:
    call fx_pos
    mov rcx, rax
    push rcx                    ; loop head
    push qword [fx_nbrk]
    ; compare v with stop
    cmp qword [rsp + 16], 0
    jne .cmp_mem
    mov sil, 0x49               ; cmp r12+v, imm32
    call fx_b
    mov sil, 0x81
    call fx_b
    lea esi, [r12 + 0xFC]
    call fx_b
    mov rdi, [fx_buf]
    mov esi, r14d
    call emit_dword
    jmp .cmp_done
.cmp_mem:
    mov sil, 0x4C               ; cmp r12+v, [rsp]
    call fx_b
    mov sil, 0x3B
    call fx_b
    lea esi, [r12*8 + 0x24]
    call fx_b
    mov sil, 0x24
    call fx_b
.cmp_done:
    mov edi, 0x8D               ; positive step: leave when v >= stop
    test r15, r15
    jns .jx
    mov edi, 0x8E               ; negative step: leave when v <= stop
.jx:
    call fx_jcc
    push rax                    ; exit patch
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_stmts
    ; v += step
    mov sil, 0x49
    call fx_b
    mov rax, r15
    cmp rax, 127
    jg .st32
    cmp rax, -128
    jl .st32
    mov sil, 0x83
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    mov esi, r15d
    call fx_b
    jmp .st_done
.st32:
    mov sil, 0x81
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    mov rdi, [fx_buf]
    mov esi, r15d
    call emit_dword
.st_done:
    mov rdi, [rsp + 16]         ; loop head
    call fx_jmp_back
    pop rdi                     ; exit patch
    call fx_patch_here
    pop rdi                     ; break base
    call fx_patch_breaks
    pop rcx                     ; loop head (unused now)
    pop rax                     ; mode
    test rax, rax
    jz .done
    mov sil, 0x48               ; add rsp, 8
    call fx_b
    mov sil, 0x83
    call fx_b
    mov sil, 0xC4
    call fx_b
    mov sil, 8
    call fx_b
    dec qword [fx_sdepth]
.done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = IF/ELIF/ELSE node
fx_gen_if:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    cmp qword [rbx + ASTNode.type], AST_ELSE
    jne .cond
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_stmts
    jmp .out
.cond:
    mov rdi, [rbx + ASTNode.child1]
    call fx_cond_jfalse
    mov r12, rax
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_stmts
    cmp qword [rbx + ASTNode.child3], 0
    jne .chain
    mov rdi, r12
    call fx_patch_list
    jmp .out
.chain:
    call fx_jmp
    mov r13, rax
    mov rdi, r12
    call fx_patch_list
    mov rdi, [rbx + ASTNode.child3]
    call fx_gen_if
    mov rdi, r13
    call fx_patch_here
.out:
    pop r13
    pop r12
    pop rbx
    ret

fx_gen_stmts:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
.lp:
    test rbx, rbx
    jz .out
    mov rax, [rbx + ASTNode.type]
    cmp rax, AST_BLOCK
    je .block
    cmp rax, AST_VAR_DECL
    je .var
    cmp rax, AST_RETURN
    je .ret
    cmp rax, AST_IF
    je .if
    cmp rax, AST_ELIF
    je .if
    cmp rax, AST_WHILE
    je .while
    cmp rax, AST_LOOP
    je .loop
    cmp rax, AST_BREAK
    je .break
    cmp rax, AST_FOR
    je .for
    cmp rax, AST_EXPR_STMT
    je .expr
    jmp .nx
.block:
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_stmts
    jmp .nx
.var:
    mov rax, [rbx + ASTNode.child1]
    cmp qword [rax + ASTNode.type], AST_LIST_LIT
    jne .not_array
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_arr
    mov rdi, rax
    call fx_emit_table          ; emitted once, at the declaration
    jmp .nx
.not_array:
    mov rax, [rbx + ASTNode.child1]
    cmp qword [rax + ASTNode.type], AST_STRUCT_LIT
    jne .not_struct
    mov rdi, rbx
    call fx_gen_sdecl
    jmp .nx
.not_struct:
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call fx_find_var
    mov r12, rax                ; destination register index
    mov r13, [rbx + ASTNode.child1]
    cmp qword [r13 + ASTNode.ty], TY_FLOAT
    je .v_general               ; the shortcuts below are integer-only
    cmp qword [r13 + ASTNode.type], AST_LITERAL
    jne .v_bin
    mov rdi, r13
    call fx_lit_val
    mov rcx, rax
    shr rcx, 31
    jnz .v_general
    mov r14, rax
    mov sil, 0x49               ; mov r12+i, imm32 (sign-extended)
    call fx_b
    mov sil, 0xC7
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    mov rdi, [fx_buf]
    mov esi, r14d
    call emit_dword
    jmp .nx
.v_bin:
    cmp qword [r13 + ASTNode.type], AST_BIN_OP
    jne .v_general
    mov rdi, r13
    call fx_opclass
    cmp eax, 1
    jb .v_general
    cmp eax, 6
    ja .v_general
    cmp eax, 3
    je .v_general
    mov r14d, eax               ; class
    mov rdi, [r13 + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_IDENT
    jne .v_general
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    call fx_find_var
    cmp rax, r12
    jne .v_general
    ; x = x <op> rhs, done in place on the register
    mov r15, [r13 + ASTNode.child2]
    cmp qword [r15 + ASTNode.type], AST_LITERAL
    je .v_lit
    cmp qword [r15 + ASTNode.type], AST_IDENT
    je .v_reg
    mov rdi, r15                ; general rhs: rax, then op r12+i, rax
    call fx_gen_expr
    mov sil, 0x49
    call fx_b
    lea rax, [st_op]
    movzx esi, byte [rax + r14]
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    jmp .nx
.v_reg:
    mov rdi, [r15 + ASTNode.val]
    mov rsi, [r15 + ASTNode.val_len]
    call fx_find_var
    mov r15, rax
    mov sil, 0x4D
    call fx_b
    lea rax, [st_op]
    movzx esi, byte [rax + r14]
    call fx_b
    lea esi, [r15*8 + 0xE0]     ; reg field = r12+j
    add esi, r12d
    add esi, 4
    call fx_b
    jmp .nx
.v_lit:
    mov rdi, r15
    call fx_lit_val
    mov rcx, rax
    shr rcx, 31
    jnz .v_big
    mov r15, rax
    mov sil, 0x49
    call fx_b
    lea rax, [st_ext]
    movzx ecx, byte [rax + r14]
    shl ecx, 3
    lea ecx, [rcx + r12 + 0xC4]
    cmp r15, 128
    jae .v_imm32
    mov sil, 0x83
    call fx_b
    mov esi, ecx
    call fx_b
    mov esi, r15d
    call fx_b
    jmp .nx
.v_imm32:
    mov sil, 0x81
    call fx_b
    mov esi, ecx
    call fx_b
    mov rdi, [fx_buf]
    mov esi, r15d
    call emit_dword
    jmp .nx
.v_big:
    mov rdi, r15
    call fx_gen_lit
    mov sil, 0x49
    call fx_b
    lea rax, [st_op]
    movzx esi, byte [rax + r14]
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    jmp .nx
.v_general:
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov sil, 0x49               ; mov r12+i, rax
    call fx_b
    mov sil, 0x89
    call fx_b
    lea esi, [r12 + 0xC4]
    call fx_b
    jmp .nx
.ret:
    cmp qword [fx_si], 0
    jne .iret
    cmp qword [fx_acc], 0
    je .plain
    mov rdi, [rbx + ASTNode.child1]
    cmp qword [rdi + ASTNode.type], AST_BIN_OP
    jne .plain
    mov rax, [rdi + ASTNode.val]
    cmp qword [rdi + ASTNode.val_len], 1
    jne .plain
    cmp byte [rax], '+'
    jne .plain
    mov rdi, [rdi + ASTNode.child2]
    cmp qword [rdi + ASTNode.type], AST_CALL
    jne .plain
    mov rax, [fx_self]
    mov rsi, [rdi + ASTNode.val_len]
    mov rdi, [rdi + ASTNode.val]
    mov rdx, [rax + ASTNode.val]
    mov rcx, [rax + ASTNode.val_len]
    call fx_name_eq
    test eax, eax
    jz .plain
    push r12
    push r13
    mov qword [fx_allow], 1
    mov rdi, [rbx + ASTNode.child1]
    mov rdi, [rdi + ASTNode.child1]
    call fx_gen_expr
    FXB 0x48, 0x01, 0xC3        ; add rbx, rax
    mov qword [fx_allow], 0
    mov r13, [rbx + ASTNode.child1]
    mov r13, [r13 + ASTNode.child2]
    mov r13, [r13 + ASTNode.child1]
.ta:
    test r13, r13
    jz .tl
    mov rdi, r13
    call fx_gen_expr
    FXB 0x50
    mov r13, [r13 + ASTNode.next]
    jmp .ta
.tl:
    mov r12, [fx_nvars]
.tp:
    test r12, r12
    jz .tj
    dec r12
    FXB 0x41
    lea esi, [r12 + 0x5C]
    call fx_b
    jmp .tp
.tj:
    FXB 0xE9
    call fx_pos
    mov rdi, [fx_top]
    sub rdi, rax
    sub rdi, 4
    call fx_dw
    pop r13
    pop r12
    jmp .nx
.plain:
    mov qword [fx_allow], 1
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov qword [fx_allow], 0
    cmp qword [fx_acc], 0
    je .ep
    FXB 0x48, 0x01, 0xD8        ; add rax, rbx
.ep:
    call fx_epilogue
    jmp .nx
.iret:                          ; inside an inlined body: value in rax, jump to its end
    mov qword [fx_allow], 1
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
    mov qword [fx_allow], 0
    call fx_jmp
    mov rcx, [fx_nsret]
    mov [fx_sret + rcx*8], rax
    inc qword [fx_nsret]
    jmp .nx
.if:
    mov rdi, rbx
    call fx_gen_if
    jmp .nx
.while:
    call fx_pos
    mov r12, rax                ; loop head
    mov r14, [fx_nbrk]
    mov rdi, [rbx + ASTNode.child1]
    call fx_cond_jfalse
    mov r13, rax
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_stmts
    mov rdi, r12
    call fx_jmp_back
    mov rdi, r13
    call fx_patch_list
    mov rdi, r14
    call fx_patch_breaks
    jmp .nx
.loop:
    call fx_pos
    mov r12, rax
    mov r14, [fx_nbrk]
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_stmts
    mov rdi, r12
    call fx_jmp_back
    mov rdi, r14
    call fx_patch_breaks
    jmp .nx
.break:
    call fx_jmp
    mov rcx, [fx_nbrk]
    mov [fx_brk + rcx*8], rax
    inc qword [fx_nbrk]
    jmp .nx
.for:
    mov rdi, rbx
    call fx_gen_for
    jmp .nx
.expr:
    mov rdi, [rbx + ASTNode.child1]
    call fx_gen_expr
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; ------------------------------------------------------------------- driver
; rdi = fn decl node, rsi = CodeBuf*, rdx = print_int stub offset
; Returns eax = 1 when the function was emitted here, 0 when ineligible
; (nothing was emitted in that case).
x86_fast_emit:
    push rbx
    push r12
    push r13
    mov rbx, rdi
    mov [fx_buf], rsi
    mov [fx_print], rdx
    mov [fx_divz], rcx
    mov [fx_ovf], r8
    mov qword [fx_sdepth], 0
    mov qword [fx_cdepth], 0
    mov qword [fx_npl], 0
    mov qword [fx_nbrk], 0
    cmp qword [tc_saw_input], 0
    jne .no
    cmp qword [rbx + ASTNode.extra], 1
    je .no                      ; naked/asm functions stay on the tagged path
    mov qword [fx_nvars], 0
%assign i 0
%rep 8
    mov qword [fx_vkind + i*8], 0
%assign i i+1
%endrep
    ; the type pass must agree this is an all-int function
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    test rax, rax
    jz .no
    cmp qword [rax + FN_RET], TY_INT
    jne .no
    mov r12, rax
    ; params
    mov r13, [rbx + ASTNode.child1]
    xor rcx, rcx
.params:
    test r13, r13
    jz .pdone
    cmp qword [r13 + ASTNode.child1], 0
    jne .no                     ; typed/struct parameter
    cmp rcx, MAXV
    jae .no
    cmp qword [r12 + FN_PT + rcx*8], TY_INT
    jne .no
    push rcx
    mov rdi, [r13 + ASTNode.val]
    mov rsi, [r13 + ASTNode.val_len]
    call fx_get_var
    pop rcx
    cmp rax, -1
    je .no
    inc rcx
    mov r13, [r13 + ASTNode.next]
    jmp .params
.pdone:
    cmp rcx, [r12 + FN_NP]
    jne .no
    mov qword [fx_narr], 0
    mov qword [fx_nsv], 0
    mov qword [fx_nbnd], 0
    ; register this function first so that self-recursive calls are eligible
    mov rcx, [fx_nfast]
    cmp rcx, MAXFAST
    jae .no
    shl rcx, 4
    mov rax, [rbx + ASTNode.val]
    mov [fx_fast + rcx], rax
    mov rax, [rbx + ASTNode.val_len]
    mov [fx_fast + rcx + 8], rax
    inc qword [fx_nfast]
    mov rdi, [rbx + ASTNode.child2]
    call fx_check_stmts
    test eax, eax
    jnz .checked
    dec qword [fx_nfast]        ; not eligible after all
    jmp .no
.checked:
    mov [fx_self], rbx
    mov qword [fx_allow], 0
    mov qword [fx_si], 0

    ; ---- emit ----
    xor r13, r13
.pp:
    cmp r13, [fx_nvars]
    jae .ppd
    mov sil, 0x41
    call fx_b
    lea esi, [r13 + 0x54]       ; push r12+i
    call fx_b
    inc r13
    jmp .pp
.ppd:
    mov qword [fx_acc], 0
    mov rdi, [rbx + ASTNode.child2]
    xor esi, esi
    call fx_self_shape
    test eax, eax
    jz .no_acc
    mov qword [fx_acc], 1
    FXB 0x53, 0x31, 0xDB        ; push rbx ; xor ebx, ebx
.no_acc:
    xor r13, r13
    mov rax, [rbx + ASTNode.child1]
.mv:
    test rax, rax
    jz .body
    push rax
    mov sil, 0x49
    call fx_b
    mov sil, 0x89
    call fx_b
    lea rax, [param_mv]
    movzx esi, byte [rax + r13]
    call fx_b
    pop rax
    inc r13
    mov rax, [rax + ASTNode.next]
    jmp .mv
.body:
    call fx_pos
    mov [fx_top], rax
    mov rdi, [rbx + ASTNode.child2]
    call fx_gen_stmts
    lea rsi, [xor_eax]          ; fell off the end: return 0
    mov edx, 2
    call fx_emit
    cmp qword [fx_acc], 0
    je .fall
    FXB 0x48, 0x01, 0xD8        ; add rax, rbx
.fall:
    call fx_epilogue
.yes:
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r13
    pop r12
    pop rbx
    ret

section .data
pop_tab: db 0x5F, 0x5E, 0x5A, 0x59      ; pop rdi / rsi / rdx / rcx
