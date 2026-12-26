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

; src/mono.asm - Phase 2 of tag removal: monomorphization.
;
; A function whose parameter was seen with different concrete types (TY_POLY,
; found by typeck.asm) is cloned once per distinct argument-type signature, e.g.
; add(a, b) -> add__ii and add__ff. Each call site is renamed to its clone and
; the pass re-infers until nothing is left to specialize. The original poly
; function is then dropped, so every remaining function has one concrete type
; per variable, which is what lets Phase 3 emit untagged code.

%include "src/ast.inc"

global monomorphize_program
extern typecheck_program, tc_fn_find, tc_fn_tab, tc_fn_count
extern malloc_bytes

%define FN_NODE   0
%define FN_NAME   8
%define FN_LEN    16
%define FN_RET    24
%define FN_NP     32
%define FN_PT     40
%define FN_SIZE   (40 + 8*16)

%define MAX_CLONES 256
%define MAX_ITERS  8
; clone entry: orig name, orig len, sig[16], mangled ptr, mangled len
%define C_ONAME 0
%define C_OLEN  8
%define C_SIG   16
%define C_MPTR  32
%define C_MLEN  40
%define C_SIZE  48

section .data
; which of child1/child2/child3 are AST nodes (bit0/1/2), indexed by node type
mask_tab:
    db 0                ; 0
    db 1                ; PROGRAM
    db 0                ; IMPORT
    db 0                ; CONST
    db 3                ; VAR_DECL
    db 3                ; FN_DECL
    db 0                ; STRUCT_DECL
    db 0                ; FIELD_DECL
    db 1                ; DEFER
    db 1                ; RETURN
    db 0                ; BREAK
    db 7                ; IF
    db 7                ; ELIF
    db 1                ; ELSE
    db 3                ; FOR
    db 3                ; WHILE
    db 1                ; LOOP
    db 0                ; ASM_BLOCK
    db 1                ; EXPR_STMT
    db 3                ; BIN_OP
    db 1                ; UN_OP
    db 0                ; LITERAL
    db 0                ; IDENT
    db 1                ; ALLOC
    db 1                ; STRUCT_LIT
    db 1                ; FIELD_INIT
    db 1                ; CALL
    db 3                ; INDEX
    db 1                ; BLOCK
    db 0                ; PARAM
    db 1                ; FIELD_ACCESS
    db 3                ; FIELD_ASSIGN
    db 7                ; TERNARY
    db 1                ; LIST_LIT
    db 0                ; DICT_LIT
%define MASK_MAX 34

; TY_* -> signature letter
sig_tab: db '?','i','f','s','b','l','d','t','v','s','?','p','?','y'

section .bss
clones:       resb C_SIZE * MAX_CLONES
clone_count:  resq 1
mono_changed: resq 1

section .text

mask_of:                        ; rdi=node -> eax mask
    mov rax, [rdi + ASTNode.type]
    cmp rax, MASK_MAX
    ja .z
    movzx eax, byte [mask_tab + rax]
    ret
.z: xor eax, eax
    ret

; ---------------------------------------------------------------- cloning
; rdi=node -> rax deep copy of that node only (next = 0)
clone_one:
    push rbx
    push r12
    push r13
    mov r12, rdi
    mov rdi, ASTNode_size
    call malloc_bytes
    mov rbx, rax
    mov rsi, r12
    mov rdi, rbx
    mov rcx, ASTNode_size / 8
    rep movsq
    mov qword [rbx + ASTNode.next], 0
    mov rdi, r12
    call mask_of
    mov r13d, eax
    test r13d, 1
    jz .c2
    mov rdi, [r12 + ASTNode.child1]
    call clone_list
    mov [rbx + ASTNode.child1], rax
.c2:
    test r13d, 2
    jz .c3
    mov rdi, [r12 + ASTNode.child2]
    call clone_list
    mov [rbx + ASTNode.child2], rax
.c3:
    test r13d, 4
    jz .done
    mov rdi, [r12 + ASTNode.child3]
    call clone_list
    mov [rbx + ASTNode.child3], rax
.done:
    mov rax, rbx
    pop r13
    pop r12
    pop rbx
    ret

; rdi=first node of a .next chain (may be 0) -> rax cloned chain
clone_list:
    test rdi, rdi
    jnz .go
    xor rax, rax
    ret
.go:
    push rbx
    push r12
    push r13
    mov r12, rdi
    xor rbx, rbx                ; head
    xor r13, r13                ; tail
.lp:
    test r12, r12
    jz .out
    mov rdi, r12
    call clone_one
    test rbx, rbx
    jnz .app
    mov rbx, rax
    jmp .set
.app:
    mov [r13 + ASTNode.next], rax
.set:
    mov r13, rax
    mov r12, [r12 + ASTNode.next]
    jmp .lp
.out:
    mov rax, rbx
    pop r13
    pop r12
    pop rbx
    ret

; ------------------------------------------------------------ call rewriting
; rdi=call node. If it calls a poly function with fully concrete argument types,
; redirect it to the matching clone, creating the clone if needed.
mono_call:
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 32                 ; signature buffer (16) + scratch
    mov rbx, rdi
    mov rdi, [rbx + ASTNode.val]
    mov rsi, [rbx + ASTNode.val_len]
    call tc_fn_find
    test rax, rax
    jz .out
    mov r12, rax                ; fn entry
    ; poly?
    xor rcx, rcx
    xor r8, r8
    mov rdx, [r12 + FN_NP]
.pchk:
    cmp rcx, rdx
    jae .pdone
    cmp qword [r12 + FN_PT + rcx*8], TY_POLY
    jne .pnx
    mov r8, 1
.pnx:
    inc rcx
    jmp .pchk
.pdone:
    test r8, r8
    jz .out
    ; build the signature from the argument types
    mov qword [rsp], 0
    mov qword [rsp + 8], 0
    mov r13, [rbx + ASTNode.child1]
    xor r14, r14
.sg:
    test r13, r13
    jz .sgd
    cmp r14, 8
    jae .out
    mov rax, [r13 + ASTNode.ty]
    cmp rax, TY_DYN
    ja .out
    movzx ecx, byte [sig_tab + rax]
    cmp cl, '?'
    je .out                     ; not concrete yet; retry next iteration
    mov [rsp + r14], cl
    inc r14
    mov r13, [r13 + ASTNode.next]
    jmp .sg
.sgd:
    cmp r14, [r12 + FN_NP]
    jne .out
    ; existing clone?
    lea r13, [clones]
    mov r15, [clone_count]
.find:
    test r15, r15
    jz .make
    mov rax, [r13 + C_ONAME]
    cmp [r12 + FN_NAME], rax
    jne .fnx
    mov rax, [r13 + C_SIG]
    cmp rax, [rsp]
    jne .fnx
    mov rax, [r13 + C_SIG + 8]
    cmp rax, [rsp + 8]
    je .use
.fnx:
    add r13, C_SIZE
    dec r15
    jmp .find

.make:
    cmp qword [clone_count], MAX_CLONES
    jae .out
    imul rax, [clone_count], C_SIZE
    lea r13, [clones + rax]
    inc qword [clone_count]
    mov rax, [r12 + FN_NAME]
    mov [r13 + C_ONAME], rax
    mov rax, [r12 + FN_LEN]
    mov [r13 + C_OLEN], rax
    mov rax, [rsp]
    mov [r13 + C_SIG], rax
    mov rax, [rsp + 8]
    mov [r13 + C_SIG + 8], rax
    ; mangled name = name "__" sig
    lea rdi, [r14 + 16]
    add rdi, [r12 + FN_LEN]
    call malloc_bytes
    mov r15, rax
    mov rsi, [r12 + FN_NAME]
    mov rcx, [r12 + FN_LEN]
    mov rdi, r15
    rep movsb
    mov byte [rdi], '_'
    mov byte [rdi + 1], '_'
    add rdi, 2
    lea rsi, [rsp]
    mov rcx, r14
    rep movsb
    mov byte [rdi], 0
    mov [r13 + C_MPTR], r15
    mov rax, [r12 + FN_LEN]
    lea rax, [rax + r14 + 2]
    mov [r13 + C_MLEN], rax
    ; deep-copy the function and splice it in right after the original
    mov rdi, [r12 + FN_NODE]
    mov r15, rdi
    call clone_one
    mov rcx, [r13 + C_MPTR]
    mov [rax + ASTNode.val], rcx
    mov rcx, [r13 + C_MLEN]
    mov [rax + ASTNode.val_len], rcx
    mov rcx, [r15 + ASTNode.next]
    mov [rax + ASTNode.next], rcx
    mov [r15 + ASTNode.next], rax

.use:
    mov rax, [r13 + C_MPTR]
    mov [rbx + ASTNode.val], rax
    mov rax, [r13 + C_MLEN]
    mov [rbx + ASTNode.val_len], rax
    mov qword [mono_changed], 1
.out:
    add rsp, 32
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi=first node of a chain: visit every node, rewrite calls
mono_walk:
    push rbx
    push r12
    mov rbx, rdi
.lp:
    test rbx, rbx
    jz .out
    mov rdi, rbx
    call mask_of
    mov r12d, eax
    test r12d, 1
    jz .w2
    mov rdi, [rbx + ASTNode.child1]
    call mono_walk
.w2:
    test r12d, 2
    jz .w3
    mov rdi, [rbx + ASTNode.child2]
    call mono_walk
.w3:
    test r12d, 4
    jz .w4
    mov rdi, [rbx + ASTNode.child3]
    call mono_walk
.w4:
    cmp qword [rbx + ASTNode.type], AST_CALL
    jne .nx
    mov rdi, rbx
    call mono_call
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.out:
    pop r12
    pop rbx
    ret

; ------------------------------------------------------------------ driver
; rdi = AST root. Leaves the tree monomorphic and fully typed (ty fields fresh).
monomorphize_program:
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov qword [clone_count], 0
    xor r12, r12
.iter:
    mov rdi, rbx
    call typecheck_program
    mov qword [mono_changed], 0
    mov rdi, [rbx + ASTNode.child1]
    call mono_walk
    cmp qword [mono_changed], 0
    je .drop
    inc r12
    cmp r12, MAX_ITERS
    jb .iter

.drop:
    xor r12d, r12d                      ; removed anything this round?
.drop_round:
    ; remove original poly functions that now have clones
    lea r13, [rbx + ASTNode.child1]     ; "prev->next" slot, starting at the head
.dl:
    mov rax, [r13]
    test rax, rax
    jz .final
    cmp qword [rax + ASTNode.type], AST_FN_DECL
    jne .adv
    mov rdi, rax
    call has_clone
    test rax, rax
    jz .adv
    ; keep the original while any call still names it (an argument whose type was not
    ; concrete could not be redirected to a clone)
    mov r14, [r13]
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, [r14 + ASTNode.val]
    mov rdx, [r14 + ASTNode.val_len]
    mov rcx, r14
    call mono_refs
    test eax, eax
    jnz .adv
    mov rax, [r13]
    mov rax, [rax + ASTNode.next]
    mov [r13], rax                      ; unlink
    mov r12d, 1
    jmp .dl
.adv:
    mov rax, [r13]
    lea r13, [rax + ASTNode.next]
    jmp .dl
.final:
    test r12d, r12d                     ; dropping a caller can free its callees: go again
    jz .really_final
    xor r12d, r12d
    jmp .drop_round
.really_final:
    mov rdi, rbx
    call typecheck_program
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi = first node of a chain, rsi/rdx = name/len, rcx = FN_DECL to skip
; -> eax 1 if some call elsewhere in the chain (recursively) still has that name
mono_refs:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    mov r12, rsi
    mov r13, rdx
    mov r14, rcx
.lp:
    test rbx, rbx
    jz .no
    cmp rbx, r14
    je .nx
    cmp qword [rbx + ASTNode.type], AST_CALL
    jne .rec
    cmp [rbx + ASTNode.val_len], r13
    jne .rec
    mov rdi, [rbx + ASTNode.val]
    mov rsi, r12
    mov rcx, r13
    xor eax, eax
.cmp:
    cmp rax, rcx
    jae .yes
    mov dl, [rdi + rax]
    cmp dl, [rsi + rax]
    jne .rec
    inc rax
    jmp .cmp
.rec:
    mov rdi, rbx
    call mask_of
    mov r15d, eax
    test r15d, 1
    jz .r2
    mov rdi, [rbx + ASTNode.child1]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call mono_refs
    test eax, eax
    jnz .out
.r2:
    test r15d, 2
    jz .r3
    mov rdi, [rbx + ASTNode.child2]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call mono_refs
    test eax, eax
    jnz .out
.r3:
    test r15d, 4
    jz .nx
    mov rdi, [rbx + ASTNode.child3]
    mov rsi, r12
    mov rdx, r13
    mov rcx, r14
    call mono_refs
    test eax, eax
    jnz .out
.nx:
    mov rbx, [rbx + ASTNode.next]
    jmp .lp
.yes:
    mov eax, 1
    jmp .out
.no:
    xor eax, eax
.out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; rdi=fn decl node -> rax 1 if it is the original of a registered clone
has_clone:
    mov rsi, [rdi + ASTNode.val]
    mov rdx, [rdi + ASTNode.val_len]
    lea rcx, [clones]
    mov r8, [clone_count]
.lp:
    test r8, r8
    jz .no
    cmp [rcx + C_ONAME], rsi
    jne .nx
    cmp [rcx + C_OLEN], rdx
    je .yes
.nx:
    add rcx, C_SIZE
    dec r8
    jmp .lp
.yes:
    mov rax, 1
    ret
.no:
    xor rax, rax
    ret
