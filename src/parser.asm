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

; src/parser.asm - Recursive Descent Parser for CAP v0.1 in NASM x86_64
default rel

%include "src/tokens.inc"
%include "src/ast.inc"

section .data
err_syntax: db "SyntaxError: Unexpected token", 10, 0
err_expected_colon: db "SyntaxError: Expected ':'", 10, 0
err_expected_colon_ternary: db "SyntaxError: expected ':' in ternary (line ", 0
err_python_if_expr: db "SyntaxError: CAP uses 'cond ? a : b' for conditional expressions", 0
err_expected_indent: db "SyntaxError: Expected indented block", 10, 0
err_expected_ident: db "SyntaxError: Expected identifier after '.'", 10, 0
err_inc_stmt_only: db "SyntaxError: '++' is only valid as a statement (line ", 0
err_index_assign_not_supported: db "SyntaxError: index assignment is not supported (line ", 0
err_dict_key_must_be_string: db "SyntaxError: dictionary key must be a string (line ", 0
s_plus_str: db "+", 0
s_one_str:  db "1", 0
s_zero_str: db "0", 0
s_type_is: db "Token type: ", 0
s_line_is: db "Token line: ", 0
s_val_is: db "Token val: ", 0
s_prog_peek: db "Program peek token type: ", 0
s_fstring: db "fstring", 0
s_amp_mut: db "&mut", 0
err_fstr_unexpected_colon: db "SyntaxError: unexpected ':' in f-string expression (line ", 0
err_fstr_unterminated: db "SyntaxError: unterminated f-string expression (line ", 0
s_newline: db 10, 0
s_close_paren_nl: db ")", 10, 0

section .text
global parse_program
extern tokenize_source, lexer_next_token, lexer_peek_token, lexer_rewind, lookup_keyword
extern save_lexer_state, restore_lexer_state, malloc_bytes
extern create_ast_node, print_err, print_err_num, print_str, sys_exit, sys_write, print_char, print_num

parse_program:
    push rbx
    push r12
    push r13

    mov rdi, AST_PROGRAM
    call create_ast_node
    mov r12, rax

    xor r13, r13

.stmt_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_EOF
    je .done_program

    cmp rcx, TOKEN_NEWLINE
    je .skip_top_nl
    cmp rcx, TOKEN_INDENT
    je .skip_top_nl
    cmp rcx, TOKEN_DEDENT
    je .skip_top_nl
    jmp .not_nl

.skip_top_nl:
    call lexer_next_token
    jmp .stmt_loop

.not_nl:
    call parse_statement
    test rax, rax
    jz .stmt_loop

    test r13, r13
    jnz .append_stmt
    mov [r12 + ASTNode.child1], rax
    mov r13, rax
    jmp .stmt_loop

.append_stmt:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .stmt_loop

.done_program:
    mov rax, r12
    pop r13
    pop r12
    pop rbx
    ret

parse_statement:
    push rbx
    push r12

    call lexer_peek_token
    mov rbx, rax
    mov rcx, [rbx + Token.type]

    cmp rcx, TOKEN_EOF
    je .no_stmt
    cmp rcx, TOKEN_INDENT
    je .no_stmt
    cmp rcx, TOKEN_DEDENT
    je .no_stmt
    cmp rcx, TOKEN_NEWLINE
    je .no_stmt

    cmp rcx, TOKEN_KEYWORD
    je .handle_kw

    call parse_var_assign_or_expr_stmt
    pop r12
    pop rbx
    ret

.no_stmt:
    xor rax, rax
    pop r12
    pop rbx
    ret

.handle_kw:
    mov rsi, [rbx + Token.val]
    mov rdx, [rbx + Token.len]
    call lookup_keyword
    mov rdx, rax

    cmp rdx, KW_IMPORT
    je .p_import
    cmp rdx, KW_CONST
    je .p_const
    cmp rdx, KW_RAW
    je .p_raw_var
    cmp rdx, KW_NAKED
    je .p_naked
    cmp rdx, KW_FN
    je .p_fn
    cmp rdx, KW_STRUCT
    je .p_struct
    cmp rdx, KW_DEFER
    je .p_defer
    cmp rdx, KW_RETURN
    je .p_return
    cmp rdx, KW_BREAK
    je .p_break
    cmp rdx, KW_IF
    je .p_if
    cmp rdx, KW_FOR
    je .p_for
    cmp rdx, KW_WHILE
    je .p_while
    cmp rdx, KW_LOOP
    je .p_loop
    cmp rdx, KW_ASM
    je .p_asm
    cmp rdx, KW_ELIF
    je .p_elif_else_top
    cmp rdx, KW_ELSE
    je .p_elif_else_top

    call parse_expr_stmt
    pop r12
    pop rbx
    ret

.p_elif_else_top:
    xor rax, rax
    pop r12
    pop rbx
    ret

.p_naked:
    call lexer_next_token
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_KEYWORD
    jne .p_naked_not_fn

    mov rsi, [rax + Token.val]
    mov rdx, [rax + Token.len]
    call lookup_keyword
    cmp rax, KW_FN
    jne .p_naked_not_fn

    call parse_fn_decl_stmt
    mov qword [rax + ASTNode.extra], 1
    pop r12
    pop rbx
    ret

.p_naked_not_fn:
    call lexer_rewind
    call parse_var_assign_or_expr_stmt
    pop r12
    pop rbx
    ret

.p_import:
    call parse_import_stmt
    pop r12
    pop rbx
    ret
.p_const:
    call parse_const_stmt
    pop r12
    pop rbx
    ret
.p_raw_var:
    call parse_raw_var_stmt
    pop r12
    pop rbx
    ret
.p_fn:
    call parse_fn_decl_stmt
    pop r12
    pop rbx
    ret
.p_struct:
    call parse_struct_decl_stmt
    pop r12
    pop rbx
    ret
.p_defer:
    call parse_defer_stmt
    pop r12
    pop rbx
    ret
.p_return:
    call parse_return_stmt
    pop r12
    pop rbx
    ret
.p_break:
    call parse_break_stmt
    pop r12
    pop rbx
    ret
.p_if:
    call parse_if_stmt
    pop r12
    pop rbx
    ret
.p_for:
    call parse_for_stmt
    pop r12
    pop rbx
    ret
.p_while:
    call parse_while_stmt
    pop r12
    pop rbx
    ret
.p_loop:
    call parse_loop_stmt
    pop r12
    pop rbx
    ret
.p_asm:
    call parse_asm_block_stmt
    pop r12
    pop rbx
    ret

parse_import_stmt:
    push rbx
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    mov rdi, AST_IMPORT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    push rax
    call consume_optional_newline
    pop rax
    pop rbx
    ret

parse_const_stmt:
    push rbx
    push r12
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    call lexer_next_token
    call parse_expr
    mov r12, rax
    mov rdi, AST_CONST
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    push rax
    call consume_optional_newline
    pop rax
    pop r12
    pop rbx
    ret

parse_raw_var_stmt:
    push rbx
    push r12
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_COLON
    jne .no_type
    call lexer_next_token
    call lexer_next_token
.no_type:
    call lexer_next_token
    call parse_expr
    mov r12, rax
    mov rdi, AST_VAR_DECL
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    mov qword [rax + ASTNode.extra], 1
    push rax
    call consume_optional_newline
    pop rax
    pop r12
    pop rbx
    ret

parse_var_assign_or_expr_stmt:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    call lexer_peek_token
    mov rbx, rax
    cmp qword [rbx + Token.type], TOKEN_IDENT
    jne .is_expr_stmt_fallback

    call lexer_next_token          ; consume IDENT
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COLON
    je .handle_colon_decl

    cmp qword [rax + Token.type], TOKEN_OP
    jne .not_inc_decl

    cmp qword [rax + Token.len], 2
    jne .not_inc_decl

    mov rdx, [rax + Token.val]
    cmp byte [rdx], '+'
    jne .not_inc_decl
    cmp byte [rdx + 1], '+'
    jne .not_inc_decl

    ; --- Handle name++ statement ---
    call lexer_next_token          ; consume '++'

    ; Build AST_IDENT(name)
    mov rdi, AST_IDENT
    call create_ast_node
    mov r12, rax
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [r12 + ASTNode.val], rdx
    mov [r12 + ASTNode.val_len], rcx
    mov rcx, [rbx + Token.line]
    mov [r12 + ASTNode.line], rcx

    ; Build AST_LITERAL("1")
    mov rdi, AST_LITERAL
    call create_ast_node
    mov r13, rax
    mov qword [r13 + ASTNode.val], s_one_str
    mov qword [r13 + ASTNode.val_len], 1
    mov rcx, [rbx + Token.line]
    mov [r13 + ASTNode.line], rcx

    ; Build AST_BIN_OP("+")
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov r14, rax
    mov qword [r14 + ASTNode.val], s_plus_str
    mov qword [r14 + ASTNode.val_len], 1
    mov [r14 + ASTNode.child1], r12
    mov [r14 + ASTNode.child2], r13
    mov rcx, [rbx + Token.line]
    mov [r14 + ASTNode.line], rcx

    ; Build AST_VAR_DECL(name)
    mov rdi, AST_VAR_DECL
    call create_ast_node
    mov r15, rax
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [r15 + ASTNode.val], rdx
    mov [r15 + ASTNode.val_len], rcx
    mov [r15 + ASTNode.child1], r14
    mov rcx, [rbx + Token.line]
    mov [r15 + ASTNode.line], rcx

    push r15
    call consume_optional_newline
    pop rax
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.not_inc_decl:
    call lexer_rewind              ; rewind to IDENT

.is_expr_stmt_fallback:
    call parse_expr
    mov rbx, rax                   ; rbx = lhs_expr

    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .make_expr_stmt

    mov rdx, [rax + Token.val]
    mov rcx, [rax + Token.len]
    cmp rcx, 1
    jne .make_expr_stmt
    cmp byte [rdx], '='
    jne .make_expr_stmt

    call lexer_next_token          ; consume '='
    call parse_expr
    mov r12, rax                   ; r12 = rhs_expr

    cmp qword [rbx + ASTNode.type], AST_INDEX
    je .err_index_assign

    cmp qword [rbx + ASTNode.type], AST_FIELD_ACCESS
    je .make_field_assign

    mov rdi, AST_VAR_DECL
    call create_ast_node
    mov r13, rax
    mov rdx, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    mov [r13 + ASTNode.val], rdx
    mov [r13 + ASTNode.val_len], rcx
    mov [r13 + ASTNode.child1], r12 ; child1 = RHS
    jmp .done_assign_node

.err_index_assign:
    mov rsi, err_index_assign_not_supported
    call print_err
    mov rdi, [rbx + ASTNode.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.make_field_assign:
    mov rdi, AST_FIELD_ASSIGN
    call create_ast_node
    mov r13, rax
    mov rdx, [rbx + ASTNode.val]
    mov rcx, [rbx + ASTNode.val_len]
    mov [r13 + ASTNode.val], rdx
    mov [r13 + ASTNode.val_len], rcx
    mov [r13 + ASTNode.child1], r12 ; child1 = RHS
    mov [r13 + ASTNode.child2], rbx ; child2 = LHS (FieldAccess)

.done_assign_node:
    push r13
    call consume_optional_newline
    pop rax
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.make_expr_stmt:
    mov rdi, AST_EXPR_STMT
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    push rax
    call consume_optional_newline
    pop rax
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.handle_colon_decl:
    call lexer_next_token          ; consume ':'
    call lexer_next_token          ; consume TYPE
    call lexer_next_token          ; consume '='
    call parse_expr
    mov r12, rax
    mov rdi, AST_VAR_DECL
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    push rax
    call consume_optional_newline
    pop rax
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

parse_fn_decl_stmt:
    push rbx
    push r12
    push r13
    push r14
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    call lexer_next_token

    xor r12, r12
    xor r13, r13
.param_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_RPAREN
    je .done_params
    cmp rcx, TOKEN_COMMA
    jne .parse_one_param
    call lexer_next_token
    jmp .param_loop

.parse_one_param:
    call lexer_next_token
    mov rdx, rax
    mov rdi, AST_PARAM
    call create_ast_node
    mov r14, rax
    mov r8, [rdx + Token.val]
    mov r9, [rdx + Token.len]
    mov [r14 + ASTNode.val], r8
    mov [r14 + ASTNode.val_len], r9

    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COLON
    jne .no_param_type
    call lexer_next_token
    call lexer_next_token
    mov r8, [rax + Token.val]
    mov r9, [rax + Token.len]
    mov [r14 + ASTNode.child1], r8
    mov [r14 + ASTNode.child2], r9
.no_param_type:
    test r13, r13
    jnz .app_param
    mov r12, r14
    mov r13, r14
    jmp .param_loop
.app_param:
    mov [r13 + ASTNode.next], r14
    mov r13, r14
    jmp .param_loop

.done_params:
    call lexer_next_token
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov r13, rax

    mov rdi, AST_FN_DECL
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    mov [rax + ASTNode.child2], r13
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

parse_struct_decl_stmt:
    push rbx
    push r12
    push r13
    push r14
    push r15
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    call lexer_next_token
    call consume_optional_newline

    call lexer_next_token
    xor r12, r12
    xor r13, r13

.field_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_DEDENT
    je .done_struct
    cmp rcx, TOKEN_NEWLINE
    jne .parse_field
    call lexer_next_token
    jmp .field_loop

.parse_field:
    call lexer_next_token
    mov r14, [rax + Token.val]
    mov r15, [rax + Token.len]
    call lexer_next_token
    call lexer_next_token
    mov r8, [rax + Token.val]
    mov r9, [rax + Token.len]

    mov rdi, AST_FIELD_DECL
    call create_ast_node
    mov [rax + ASTNode.val], r14
    mov [rax + ASTNode.val_len], r15
    mov [rax + ASTNode.child1], r8
    mov [rax + ASTNode.child2], r9

    test r13, r13
    jnz .app_field
    mov r12, rax
    mov r13, rax
    jmp .field_loop
.app_field:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .field_loop

.done_struct:
    call lexer_next_token
    mov rdi, AST_STRUCT_DECL
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    push rax
    call consume_optional_newline
    pop rax
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

parse_defer_stmt:
    call lexer_next_token          ; consume 'defer'
    call parse_statement
    mov rbx, rax
    mov rdi, AST_DEFER
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    push rax
    call consume_optional_newline
    pop rax
    ret

parse_return_stmt:
    call lexer_next_token
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_NEWLINE
    je .ret_no_val
    cmp rcx, TOKEN_DEDENT
    je .ret_no_val
    cmp rcx, TOKEN_EOF
    je .ret_no_val

    call parse_expr
    mov rbx, rax
    jmp .create_ret
.ret_no_val:
    xor rbx, rbx
.create_ret:
    mov rdi, AST_RETURN
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    push rax
    call consume_optional_newline
    pop rax
    ret

parse_break_stmt:
    call lexer_next_token
    mov rdi, AST_BREAK
    call create_ast_node
    push rax
    call consume_optional_newline
    pop rax
    ret

parse_if_stmt:
    push rbx
    push r12
    push r13
    call lexer_next_token
    call parse_expr
    mov rbx, rax
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov r12, rax

    call parse_elif_or_else_branches
    mov r13, rax

    mov rdi, AST_IF
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov [rax + ASTNode.child3], r13
    pop r13
    pop r12
    pop rbx
    ret

parse_elif_or_else_branches:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_KEYWORD
    jne .no_branch
    mov rsi, [rax + Token.val]
    mov rdx, [rax + Token.len]
    call lookup_keyword
    mov rdx, rax
    cmp rdx, KW_ELIF
    je .p_elif
    cmp rdx, KW_ELSE
    je .p_else

.no_branch:
    xor rax, rax
    ret

.p_elif:
    push rbx
    push r12
    push r13
    call lexer_next_token
    call parse_expr
    mov rbx, rax
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov r12, rax
    call parse_elif_or_else_branches
    mov r13, rax

    mov rdi, AST_ELIF
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov [rax + ASTNode.child3], r13
    pop r13
    pop r12
    pop rbx
    ret

.p_else:
    push rbx
    call lexer_next_token
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov rbx, rax

    mov rdi, AST_ELSE
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    pop rbx
    ret

parse_for_stmt:
    push rbx
    push r12
    push r13
    call lexer_next_token
    call lexer_next_token
    mov rbx, rax
    call lexer_next_token
    call parse_expr
    mov r12, rax
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov r13, rax

    mov rdi, AST_FOR
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    mov [rax + ASTNode.child2], r13
    pop r13
    pop r12
    pop rbx
    ret

parse_while_stmt:
    push rbx
    push r12
    call lexer_next_token
    call parse_expr
    mov rbx, rax
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov r12, rax

    mov rdi, AST_WHILE
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    pop r12
    pop rbx
    ret

parse_loop_stmt:
    push rbx
    call lexer_next_token
    call lexer_next_token
    call consume_optional_newline
    call parse_block
    mov rbx, rax

    mov rdi, AST_LOOP
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    pop rbx
    ret

parse_asm_block_stmt:
    push rbx
    push r12
    push r13
    call lexer_next_token
    call lexer_next_token
    call consume_optional_newline

    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_INDENT
    jne .no_asm_indent
    call lexer_next_token
.no_asm_indent:

    xor r12, r12
    xor r13, r13
.asm_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_NEWLINE
    jne .check_asm_line
    call lexer_next_token
    jmp .asm_loop

.check_asm_line:
    cmp rcx, TOKEN_ASM_LINE
    jne .done_asm

    call lexer_next_token
    mov rbx, rax
    mov rdi, AST_EXPR_STMT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx

    test r13, r13
    jnz .app_asm
    mov r12, rax
    mov r13, rax
    jmp .asm_loop
.app_asm:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .asm_loop

.done_asm:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_DEDENT
    jne .skip_asm_dedent
    call lexer_next_token
.skip_asm_dedent:
    mov rdi, AST_ASM_BLOCK
    call create_ast_node
    mov [rax + ASTNode.child1], r12
    pop r13
    pop r12
    pop rbx
    ret

parse_expr_stmt:
    push rbx
    call parse_expr
    mov rbx, rax
    mov rdi, AST_EXPR_STMT
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    push rax
    call consume_optional_newline
    pop rax
    pop rbx
    ret

parse_block:
    push rbx
    push r12
    push r13
    call lexer_next_token
    xor r12, r12
    xor r13, r13

.block_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]
    cmp rcx, TOKEN_DEDENT
    je .done_block
    cmp rcx, TOKEN_EOF
    je .done_block
    cmp rcx, TOKEN_NEWLINE
    jne .parse_block_stmt
    call lexer_next_token
    jmp .block_loop

.parse_block_stmt:
    call parse_statement
    test rax, rax
    jz .done_block

    test r13, r13
    jnz .app_block_stmt
    mov r12, rax
    mov r13, rax
    jmp .block_loop
.app_block_stmt:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .block_loop

.done_block:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_DEDENT
    jne .skip_dedent_consume
    call lexer_next_token
.skip_dedent_consume:
    mov rdi, AST_BLOCK
    call create_ast_node
    mov [rax + ASTNode.child1], r12
    pop r13
    pop r12
    pop rbx
    ret

parse_expr:
    call parse_ternary_expr
    ret

parse_ternary_expr:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    call parse_equality_expr
    mov rbx, rax

    call lexer_peek_token
    mov r12, rax
    cmp qword [r12 + Token.type], TOKEN_KEYWORD
    jne .chk_question

    mov rsi, [r12 + Token.val]
    mov rdx, [r12 + Token.len]
    call lookup_keyword
    cmp rax, KW_IF
    jne .chk_question

    ; Python-style 'if' expression rejected
    mov rsi, err_python_if_expr
    call print_err
    mov rdi, [r12 + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.chk_question:
    cmp qword [r12 + Token.type], TOKEN_OP
    jne .ternary_done

    mov rdx, [r12 + Token.val]
    mov rcx, [r12 + Token.len]
    cmp rcx, 1
    jne .ternary_done
    cmp byte [rdx], '?'
    jne .ternary_done

    call lexer_next_token          ; consume '?'
    call parse_expr
    mov r13, rax                   ; true branch (child2)

    call lexer_peek_token
    mov r12, rax
    cmp qword [r12 + Token.type], TOKEN_COLON
    je .has_colon

    mov rsi, err_expected_colon_ternary
    call print_err
    mov rdi, [r12 + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.has_colon:
    call lexer_next_token          ; consume ':'
    call parse_ternary_expr
    mov r12, rax                   ; false branch (child3)

    mov rdi, AST_TERNARY
    call create_ast_node
    mov [rax + ASTNode.child1], rbx ; cond
    mov [rax + ASTNode.child2], r13 ; true branch
    mov [rax + ASTNode.child3], r12 ; false branch
    mov rbx, rax

.ternary_done:
    mov rax, rbx
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

parse_equality_expr:
    push rbx
    push r12
    call parse_relational_expr
    mov rbx, rax

.eq_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .eq_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    mov ch, [rdx + 1]
    cmp cl, '='
    jne .chk_ne
    cmp ch, '='
    je .is_eq_op
.chk_ne:
    cmp cl, '!'
    jne .eq_done
    cmp ch, '='
    jne .eq_done

.is_eq_op:
    call lexer_next_token
    push rax
    call parse_relational_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .eq_loop

.eq_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_relational_expr:
    push rbx
    push r12
    call parse_bitwise_or_expr
    mov rbx, rax

.rel_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .rel_done
    mov rdx, [rax + Token.val]
    mov rcx, [rax + Token.len]
    cmp rcx, 1
    je .rel_1char
    cmp rcx, 2
    je .rel_2char
    jmp .rel_done

.rel_1char:
    mov cl, [rdx]
    cmp cl, '<'
    je .is_rel_op
    cmp cl, '>'
    je .is_rel_op
    jmp .rel_done

.rel_2char:
    mov cl, [rdx]
    mov ch, [rdx + 1]
    cmp ch, '='
    jne .rel_done
    cmp cl, '<'
    je .is_rel_op
    cmp cl, '>'
    je .is_rel_op
    jmp .rel_done

.is_rel_op:
    call lexer_next_token
    push rax
    call parse_bitwise_or_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .rel_loop

.rel_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_bitwise_or_expr:
    push rbx
    push r12
    call parse_bitwise_xor_expr
    mov rbx, rax

.bor_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .bor_done
    mov rcx, [rax + Token.len]
    cmp rcx, 1
    jne .bor_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '|'
    jne .bor_done

.is_bor_op:
    call lexer_next_token
    push rax
    call parse_bitwise_xor_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .bor_loop

.bor_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_bitwise_xor_expr:
    push rbx
    push r12
    call parse_bitwise_and_expr
    mov rbx, rax

.bxor_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .bxor_done
    mov rcx, [rax + Token.len]
    cmp rcx, 1
    jne .bxor_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '^'
    jne .bxor_done

.is_bxor_op:
    call lexer_next_token
    push rax
    call parse_bitwise_and_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .bxor_loop

.bxor_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_bitwise_and_expr:
    push rbx
    push r12
    call parse_shift_expr
    mov rbx, rax

.band_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .band_done
    mov rcx, [rax + Token.len]
    cmp rcx, 1
    jne .band_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '&'
    jne .band_done

.is_band_op:
    call lexer_next_token
    push rax
    call parse_shift_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .band_loop

.band_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_shift_expr:
    push rbx
    push r12
    call parse_additive_expr
    mov rbx, rax

.sh_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .sh_done
    mov rcx, [rax + Token.len]
    cmp rcx, 2
    jne .sh_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    mov ch, [rdx + 1]
    cmp cl, '<'
    je .chk_shl
    cmp cl, '>'
    je .chk_shr
    jmp .sh_done

.chk_shl:
    cmp ch, '<'
    je .is_sh_op
    jmp .sh_done

.chk_shr:
    cmp ch, '>'
    je .is_sh_op
    jmp .sh_done

.is_sh_op:
    call lexer_next_token
    push rax
    call parse_additive_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .sh_loop

.sh_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

; ---------------------------------------------------------------------------
; Constant folding (no external backend; runs while the AST is being built)
; fold_parse_dec: rdi = AST node. Returns rax = value, rdx = 1 on success,
;                 rdx = 0 if the node is not a plain decimal int literal
;                 (1..18 digits, so every value is below 10^18).
; ---------------------------------------------------------------------------
fold_parse_dec:
    xor edx, edx
    cmp qword [rdi + ASTNode.type], AST_LITERAL
    jne .fpd_fail
    mov rsi, [rdi + ASTNode.val]
    mov rcx, [rdi + ASTNode.val_len]
    test rsi, rsi
    jz .fpd_fail
    cmp rcx, 1
    jl .fpd_fail
    cmp rcx, 18
    jg .fpd_fail
    xor eax, eax
.fpd_loop:
    movzx r8d, byte [rsi]
    sub r8d, '0'
    cmp r8d, 9
    ja .fpd_fail
    imul rax, rax, 10
    add rax, r8
    inc rsi
    dec rcx
    jnz .fpd_loop
    mov edx, 1
    ret
.fpd_fail:
    xor eax, eax
    xor edx, edx
    ret

; try_fold_binop: rdi = AST_BIN_OP node (children already set).
; Returns rax = the same node rewritten in place as an AST_LITERAL when both
; operands are plain decimal int literals and the operator is + - * / % and
; the result is non-negative, below 2^63 and trap-free; otherwise rax = rdi
; unchanged so the runtime keeps its exact semantics (traps, overflow).
try_fold_binop:
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov rbx, rdi
    cmp qword [rbx + ASTNode.type], AST_BIN_OP
    jne .tf_no
    cmp qword [rbx + ASTNode.val_len], 1
    jne .tf_no
    mov rdi, [rbx + ASTNode.child1]
    test rdi, rdi
    jz .tf_no
    call fold_parse_dec
    test rdx, rdx
    jz .tf_no
    mov r14, rax                    ; left value
    mov rdi, [rbx + ASTNode.child2]
    test rdi, rdi
    jz .tf_no
    call fold_parse_dec
    test rdx, rdx
    jz .tf_no
    mov r15, rax                    ; right value
    mov rsi, [rbx + ASTNode.val]
    movzx ecx, byte [rsi]
    mov rax, r14
    cmp cl, '+'
    je .tf_add
    cmp cl, '-'
    je .tf_sub
    cmp cl, '*'
    je .tf_mul
    cmp cl, '/'
    je .tf_div
    cmp cl, '%'
    je .tf_mod
    jmp .tf_no
.tf_add:
    add rax, r15
    jmp .tf_have
.tf_sub:
    cmp r14, r15
    jb .tf_no
    sub rax, r15
    jmp .tf_have
.tf_mul:
    mul r15
    test rdx, rdx
    jnz .tf_no
    jmp .tf_have
.tf_div:
    test r15, r15
    jz .tf_no                       ; keep the runtime division-by-zero trap
    xor edx, edx
    div r15
    jmp .tf_have
.tf_mod:
    test r15, r15
    jz .tf_no
    xor edx, edx
    div r15
    mov rax, rdx
.tf_have:
    bt rax, 63
    jc .tf_no                       ; must stay a non-negative int64
    mov r12, rax
    mov rdi, 24
    call malloc_bytes
    mov r13, rax
    mov rax, r12
    lea rsi, [r13 + 23]
    mov byte [rsi], 0
    mov rcx, 10
.tf_digits:
    xor edx, edx
    div rcx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    test rax, rax
    jnz .tf_digits
    lea rax, [r13 + 23]
    sub rax, rsi
    mov qword [rbx + ASTNode.type], AST_LITERAL
    mov [rbx + ASTNode.val], rsi
    mov [rbx + ASTNode.val_len], rax
    mov qword [rbx + ASTNode.child1], 0
    mov qword [rbx + ASTNode.child2], 0
.tf_no:
    mov rax, rbx
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

parse_additive_expr:
    push rbx
    push r12
    call parse_multiplicative_expr
    mov rbx, rax

.add_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .add_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '+'
    je .is_add_op
    cmp cl, '-'
    je .is_add_op
    jmp .add_done

.is_add_op:
    call lexer_next_token
    push rax
    call parse_multiplicative_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rdi, rax
    call try_fold_binop
    mov rbx, rax
    jmp .add_loop

.add_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_multiplicative_expr:
    push rbx
    push r12
    call parse_unary_expr
    mov rbx, rax

.mul_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .mul_done
    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '*'
    je .is_mul_op
    cmp cl, '/'
    je .is_mul_op
    cmp cl, '%'
    je .is_mul_op
    jmp .mul_done

.is_mul_op:
    call lexer_next_token
    push rax
    call parse_unary_expr
    mov r12, rax
    pop r8
    mov rdi, AST_BIN_OP
    call create_ast_node
    mov rdx, [r8 + Token.val]
    mov rcx, [r8 + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rdi, rax
    call try_fold_binop
    mov rbx, rax
    jmp .mul_loop

.mul_done:
    mov rax, rbx
    pop r12
    pop rbx
    ret

parse_unary_expr:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_OP
    jne .not_unary

    cmp qword [rax + Token.len], 2
    je .chk_prefix_inc

    mov rdx, [rax + Token.val]
    mov cl, [rdx]
    cmp cl, '-'
    je .is_un_op
    cmp cl, '&'
    je .is_un_op
    cmp cl, '~'
    je .is_un_op
    jmp .not_unary

.chk_prefix_inc:
    mov rdx, [rax + Token.val]
    cmp byte [rdx], '+'
    jne .not_unary
    cmp byte [rdx + 1], '+'
    jne .not_unary

    push rax
    mov rsi, err_inc_stmt_only
    call print_err
    pop rax
    mov rdi, [rax + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.is_un_op:
    push r13
    xor r13d, r13d                 ; 1 when written as '&mut'
    call lexer_next_token
    mov rbx, rax
    mov rdx, [rbx + Token.val]
    cmp byte [rdx], '&'
    jne .un_go
    cmp qword [rbx + Token.len], 1
    jne .un_go
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_IDENT
    jne .un_go
    cmp qword [rax + Token.len], 3
    jne .un_go
    mov rdx, [rax + Token.val]
    cmp byte [rdx], 'm'
    jne .un_go
    cmp byte [rdx + 1], 'u'
    jne .un_go
    cmp byte [rdx + 2], 't'
    jne .un_go
    call lexer_next_token          ; consume 'mut'
    mov r13d, 1
.un_go:
    call parse_unary_expr
    mov r12, rax
    mov rdi, AST_UN_OP
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    test r13d, r13d
    jz .un_store
    mov rdx, s_amp_mut
    mov ecx, 4
.un_store:
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.not_unary:
    call parse_primary_expr
    pop r12
    pop rbx
    pop rbp
    ret

parse_primary_expr:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    call lexer_peek_token
    mov rbx, rax
    mov rcx, [rbx + Token.type]

    cmp rcx, TOKEN_INT
    je .p_lit
    cmp rcx, TOKEN_FLOAT
    je .p_lit
    cmp rcx, TOKEN_STRING
    je .p_lit
    cmp rcx, TOKEN_KEYWORD
    je .p_kw
    cmp rcx, TOKEN_IDENT
    je .p_ident_or_call_or_struct
    cmp rcx, TOKEN_LPAREN
    je .p_paren
    cmp rcx, TOKEN_LBRACKET
    je .p_list_lit
    cmp rcx, TOKEN_LBRACE
    je .p_dict_lit

    push rbx
    mov rsi, err_syntax
    call print_err
    pop rbx
    mov rsi, s_type_is
    call print_str
    mov rdi, [rbx + Token.type]
    call print_num
    mov rdi, 10
    call print_char
    mov rsi, s_line_is
    call print_str
    mov rdi, [rbx + Token.line]
    call print_num
    mov rdi, 10
    call print_char
    mov rsi, s_val_is
    call print_str
    mov rsi, [rbx + Token.val]
    mov rdx, [rbx + Token.len]
    test rsi, rsi
    jz .err_out2
    test rdx, rdx
    jz .err_out2
    mov rdi, 1
    call sys_write
.err_out2:
    mov rdi, 10
    call print_char
    mov rdi, 1
    call sys_exit

.p_lit:
    call lexer_next_token
    mov rbx, rax
    mov rdi, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    test rdi, rdi
    jz .make_standard_lit
    cmp rcx, 3
    jl .make_standard_lit
    cmp byte [rdi], 'f'
    jne .make_standard_lit
    cmp byte [rdi + 1], '"'
    je .parse_fstr

.make_standard_lit:
    mov rdi, [rbx + Token.val]
    mov rsi, [rbx + Token.len]
    call create_unescaped_standard_literal_node
    mov rbx, rax
    jmp .postfix_loop

.parse_fstr:
    mov rdi, rbx
    call parse_fstring
    mov rbx, rax
    jmp .postfix_loop

.p_kw:
    mov rsi, [rbx + Token.val]
    mov rdx, [rbx + Token.len]
    call lookup_keyword
    mov rdx, rax
    cmp rdx, KW_ALLOC
    je .p_alloc
    cmp rdx, KW_RANGE
    je .p_range
    cmp rdx, KW_TRUE
    je .p_true
    cmp rdx, KW_FALSE
    je .p_false
    jmp .p_ident_or_call_or_struct

.p_true:
    mov r12, s_one_str
    jmp .p_bool
.p_false:
    mov r12, s_zero_str
.p_bool:
    call lexer_next_token          ; consume True/False
    mov r13, rax
    mov rdi, AST_LITERAL
    call create_ast_node
    mov [rax + ASTNode.val], r12
    mov qword [rax + ASTNode.val_len], 1
    mov qword [rax + ASTNode.extra], 6   ; BOOL literal
    mov rcx, [r13 + Token.line]
    mov [rax + ASTNode.line], rcx
    mov rbx, rax
    jmp .postfix_loop

.p_alloc:
    call lexer_next_token          ; consume 'alloc'
    call lexer_next_token          ; consume '('
    call parse_expr
    mov r12, rax                   ; size expr
    call lexer_next_token          ; consume ')'

    mov rdi, AST_ALLOC
    call create_ast_node
    mov [rax + ASTNode.child1], r12
    mov rbx, rax
    jmp .postfix_loop

.p_range:
    call lexer_next_token
    call lexer_next_token
    call parse_expr
    mov rbx, rax
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .one_arg_range
    call lexer_next_token
    call parse_expr
    mov r12, rax
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .two_arg_range
    call lexer_next_token
    call parse_expr
    mov r13, rax
    call lexer_next_token
    jmp .build_range_call

.one_arg_range:
    call lexer_next_token
    xor r12, r12
    xor r13, r13
    jmp .build_range_call

.two_arg_range:
    call lexer_next_token
    xor r13, r13

.build_range_call:
    mov rdi, AST_CALL
    call create_ast_node
    mov qword [rax + ASTNode.val], range_str
    mov qword [rax + ASTNode.val_len], 5
    mov [rax + ASTNode.child1], rbx
    test r12, r12
    jz .range_done
    mov [rbx + ASTNode.next], r12
    test r13, r13
    jz .range_done
    mov [r12 + ASTNode.next], r13
.range_done:
    mov rbx, rax
    jmp .postfix_loop

.p_ident_or_call_or_struct:
    call lexer_next_token
    mov rbx, rax
    call lexer_peek_token
    mov rcx, [rax + Token.type]

    cmp rcx, TOKEN_LPAREN
    je .p_call
    cmp rcx, TOKEN_LBRACE
    je .p_struct_lit
    cmp rcx, TOKEN_LBRACKET
    je .p_index

    mov rdi, AST_IDENT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov rbx, rax
    jmp .postfix_loop

.p_call:
    call lexer_next_token
    xor r12, r12
    xor r13, r13
.call_arg_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RPAREN
    je .done_call_args
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .parse_arg
    call lexer_next_token
    jmp .call_arg_loop

.parse_arg:
    call parse_expr
    test r13, r13
    jnz .app_arg
    mov r12, rax
    mov r13, rax
    jmp .call_arg_loop
.app_arg:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .call_arg_loop

.done_call_args:
    call lexer_next_token
    mov rdi, AST_CALL
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    mov rbx, rax
    jmp .postfix_loop

.p_struct_lit:
    push r14
    push r15
    call lexer_next_token
    xor r12, r12
    xor r13, r13

.field_init_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RBRACE
    je .done_struct_fields
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .parse_field_init
    call lexer_next_token
    jmp .field_init_loop

.parse_field_init:
    call lexer_next_token
    mov r14, [rax + Token.val]
    mov r15, [rax + Token.len]
    call lexer_next_token
    call parse_expr
    push rax

    mov rdi, AST_FIELD_INIT
    call create_ast_node
    mov [rax + ASTNode.val], r14
    mov [rax + ASTNode.val_len], r15
    pop r9
    mov [rax + ASTNode.child1], r9

    test r13, r13
    jnz .app_finit
    mov r12, rax
    mov r13, rax
    jmp .field_init_loop
.app_finit:
    mov [r13 + ASTNode.next], rax
    mov r13, rax
    jmp .field_init_loop

.done_struct_fields:
    call lexer_next_token
    mov rdi, AST_STRUCT_LIT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov [rax + ASTNode.child1], r12
    pop r15
    pop r14
    mov rbx, rax
    jmp .postfix_loop

.p_dict_lit:
    push r14
    push r15
    call lexer_next_token          ; consume '{'
    xor r12, r12                   ; entry head = NULL
    xor r13, r13                   ; entry tail = NULL

.dict_entry_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RBRACE
    je .done_dict_entries

    cmp qword [rax + Token.type], TOKEN_STRING
    je .key_is_str

    mov rsi, err_dict_key_must_be_string
    call print_err
    mov rdi, [rax + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.key_is_str:
    call parse_expr
    mov r14, rax                   ; r14 = key expr node

    call lexer_next_token          ; consume ':'
    call parse_expr
    mov r15, rax                   ; r15 = val expr node

    mov rdi, AST_FIELD_INIT
    call create_ast_node
    mov [rax + ASTNode.child1], r15 ; child1 = val expr node
    mov [rax + ASTNode.child2], r14 ; child2 = key expr node

    test r13, r13
    jnz .app_dict_entry
    mov r12, rax
    mov r13, rax
    jmp .chk_dict_comma

.app_dict_entry:
    mov [r13 + ASTNode.next], rax
    mov r13, rax

.chk_dict_comma:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .check_dict_close

    call lexer_next_token          ; consume ','
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RBRACE
    je .err_trailing_dict_comma    ; trailing comma before '}' is SyntaxError
    jmp .dict_entry_loop

.check_dict_close:
    cmp qword [rax + Token.type], TOKEN_RBRACE
    je .done_dict_entries

    mov rsi, err_syntax
    call print_err
    mov rdi, 1
    call sys_exit

.err_trailing_dict_comma:
    mov rsi, err_syntax
    call print_err
    mov rdi, 1
    call sys_exit

.done_dict_entries:
    call lexer_next_token          ; consume '}'
    mov rdi, AST_DICT_LIT
    call create_ast_node
    mov [rax + ASTNode.child1], r12
    pop r15
    pop r14
    mov rbx, rax
    jmp .postfix_loop

.p_index:
    call lexer_next_token
    call parse_expr
    mov r12, rax
    call lexer_next_token

    mov rdi, AST_IDENT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    mov rbx, rax

    mov rdi, AST_INDEX
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .postfix_loop

.p_paren:
    call lexer_next_token
    call parse_expr
    mov rbx, rax
    call lexer_next_token
    jmp .postfix_loop

.p_list_lit:
    push r14
    push r15
    call lexer_next_token          ; consume '['
    xor r12, r12                   ; element head = NULL
    xor r13, r13                   ; element tail = NULL

.list_elem_loop:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RBRACKET
    je .done_list_elems

    call parse_expr
    mov r14, rax                   ; element expr node

    test r13, r13
    jnz .app_list_elem
    mov r12, r14
    mov r13, r14
    jmp .chk_list_comma

.app_list_elem:
    mov [r13 + ASTNode.next], r14
    mov r13, r14

.chk_list_comma:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_COMMA
    jne .check_list_close

    call lexer_next_token          ; consume ','
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_RBRACKET
    je .err_trailing_comma          ; trailing comma before ']' is SyntaxError
    jmp .list_elem_loop

.check_list_close:
    cmp qword [rax + Token.type], TOKEN_RBRACKET
    je .done_list_elems

    mov rsi, err_syntax
    call print_err
    mov rdi, 1
    call sys_exit

.err_trailing_comma:
    mov rsi, err_syntax
    call print_err
    mov rdi, 1
    call sys_exit

.done_list_elems:
    call lexer_next_token          ; consume ']'
    mov rdi, AST_LIST_LIT
    call create_ast_node
    mov [rax + ASTNode.child1], r12
    pop r15
    pop r14
    mov rbx, rax
    jmp .postfix_loop

.postfix_loop:
    call lexer_peek_token
    mov rcx, [rax + Token.type]

    cmp rcx, TOKEN_DOT
    je .postfix_dot
    cmp rcx, TOKEN_LBRACKET
    je .postfix_index
    cmp rcx, TOKEN_OP
    je .chk_postfix_inc

    mov rax, rbx
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.chk_postfix_inc:
    cmp qword [rax + Token.len], 2
    jne .postfix_done
    mov rdx, [rax + Token.val]
    cmp byte [rdx], '+'
    jne .postfix_done
    cmp byte [rdx + 1], '+'
    jne .postfix_done

    push rax
    mov rsi, err_inc_stmt_only
    call print_err
    pop rax
    mov rdi, [rax + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.postfix_done:
    mov rax, rbx
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.postfix_dot:
    call lexer_next_token          ; consume '.'
    call lexer_peek_token          ; peek token after '.'
    cmp qword [rax + Token.type], TOKEN_IDENT
    jne .err_expected_ident

    call lexer_next_token          ; consume field ident token
    mov r12, [rax + Token.val]     ; IMMEDIATELY extract val
    mov r13, [rax + Token.len]     ; IMMEDIATELY extract len

    mov rdi, AST_FIELD_ACCESS
    call create_ast_node
    mov [rax + ASTNode.val], r12
    mov [rax + ASTNode.val_len], r13
    mov [rax + ASTNode.child1], rbx
    mov rbx, rax
    jmp .postfix_loop

.err_expected_ident:
    mov rsi, err_expected_ident
    call print_err
    mov rdi, 1
    call sys_exit

.postfix_index:
    call lexer_next_token          ; consume '['
    call parse_expr
    mov r12, rax
    call lexer_next_token          ; consume ']'

    mov rdi, AST_INDEX
    call create_ast_node
    mov [rax + ASTNode.child1], rbx
    mov [rax + ASTNode.child2], r12
    mov rbx, rax
    jmp .postfix_loop

parse_ident_as_expr:
    call lexer_next_token
    mov rbx, rax
    mov rdi, AST_IDENT
    call create_ast_node
    mov rdx, [rbx + Token.val]
    mov rcx, [rbx + Token.len]
    mov [rax + ASTNode.val], rdx
    mov [rax + ASTNode.val_len], rcx
    ret

consume_optional_newline:
    call lexer_peek_token
    cmp qword [rax + Token.type], TOKEN_NEWLINE
    jne .no_nl
    call lexer_next_token
.no_nl:
    ret

section .data
range_str: db "range", 0

section .text

create_unescaped_standard_literal_node:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi
    mov r13, rsi
    mov rdi, r13
    inc rdi
    call malloc_bytes
    mov r14, rax

    xor r15, r15
    xor rbx, rbx

.std_loop:
    cmp r15, r13
    jge .std_done

    mov al, [r12 + r15]
    cmp al, 92
    jne .std_copy

    lea r8, [r15 + 1]
    cmp r8, r13
    jge .std_copy
    mov al, [r12 + r8]

    cmp al, 'n'
    je .std_newline
    cmp al, 't'
    je .std_tab
    cmp al, 'r'
    je .std_return
    cmp al, 92
    je .std_backslash
    cmp al, '"'
    je .std_quote
    jmp .std_copy

.std_newline:
    mov al, 10
    jmp .std_escape
.std_tab:
    mov al, 9
    jmp .std_escape
.std_return:
    mov al, 13
    jmp .std_escape
.std_backslash:
    mov al, 92
    jmp .std_escape
.std_quote:
    mov al, 34

.std_escape:
    mov [r14 + rbx], al
    inc rbx
    add r15, 2
    jmp .std_loop

.std_copy:
    mov al, [r12 + r15]
    mov [r14 + rbx], al
    inc rbx
    inc r15
    jmp .std_loop

.std_done:
    mov byte [r14 + rbx], 0
    mov rdi, AST_LITERAL
    call create_ast_node
    mov [rax + ASTNode.val], r14
    mov [rax + ASTNode.val_len], rbx

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

create_unescaped_literal_node:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi             ; seg_start_ptr
    mov r13, rsi             ; seg_len

    mov rdi, r13
    inc rdi
    call malloc_bytes
    mov r14, rax             ; r14 = unescaped_buf

    xor r15, r15             ; src_i = 0
    xor rbx, rbx             ; dst_i = 0

.unescape_loop:
    cmp r15, r13
    jge .unescape_done

    mov al, [r12 + r15]
    cmp al, 92
    jne .chk_open
    lea r8, [r15 + 1]
    cmp r8, r13
    jge .chk_open
    mov al, [r12 + r8]
    cmp al, 'n'
    je .escape_newline
    cmp al, 't'
    je .escape_tab
    cmp al, 'r'
    je .escape_return
    cmp al, 92
    je .escape_backslash
    cmp al, '"'
    je .escape_quote
    jmp .chk_open

.escape_newline:
    mov al, 10
    jmp .store_escape
.escape_tab:
    mov al, 9
    jmp .store_escape
.escape_return:
    mov al, 13
    jmp .store_escape
.escape_backslash:
    mov al, 92
    jmp .store_escape
.escape_quote:
    mov al, 34
.store_escape:
    mov [r14 + rbx], al
    inc rbx
    add r15, 2
    jmp .unescape_loop

.chk_open:
    mov al, [r12 + r15]
    cmp al, '{'
    jne .chk_close
    mov r8, r15
    inc r8
    cmp r8, r13
    jge .copy_char
    cmp byte [r12 + r8], '{'
    jne .copy_char
    mov byte [r14 + rbx], '{'
    inc rbx
    add r15, 2
    jmp .unescape_loop

.chk_close:
    cmp al, '}'
    jne .copy_char
    mov r8, r15
    inc r8
    cmp r8, r13
    jge .copy_char
    cmp byte [r12 + r8], '}'
    jne .copy_char
    mov byte [r14 + rbx], '}'
    inc rbx
    add r15, 2
    jmp .unescape_loop

.copy_char:
    mov [r14 + rbx], al
    inc rbx
    inc r15
    jmp .unescape_loop

.unescape_done:
    mov byte [r14 + rbx], 0

    mov rdi, AST_LITERAL
    call create_ast_node
    mov [rax + ASTNode.val], r14
    mov [rax + ASTNode.val_len], rbx

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret


global parse_fstring
parse_fstring:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov rbx, rdi             ; Token
    mov r12, [rbx + Token.val]
    mov r13, [rbx + Token.len]

    ; Skip f" (add 2) and trailing " (sub 3)
    add r12, 2
    sub r13, 3

    xor r14, r14             ; segment head
    xor r15, r15             ; segment tail
    xor rcx, rcx             ; curr idx
    mov r8, r12              ; seg start ptr

.fstr_scan:
    cmp rcx, r13
    jge .fstr_done_seg

    mov al, [r12 + rcx]
    cmp al, '{'
    je .fstr_open_brace
    cmp al, '}'
    je .fstr_close_brace
    inc rcx
    jmp .fstr_scan

.fstr_open_brace:
    mov r9, rcx
    inc r9
    cmp r9, r13
    jge .do_open_brace
    cmp byte [r12 + r9], '{'
    jne .do_open_brace

    ; Escaped {{
    add rcx, 2
    jmp .fstr_scan

.do_open_brace:
    mov r9, r12
    add r9, rcx
    sub r9, r8
    jz .parse_expr_span

    push rcx
    push r8
    mov rdi, r8
    mov rsi, r9
    call create_unescaped_literal_node
    pop r8
    pop rcx

    test r15, r15
    jnz .app_lit_seg
    mov r14, rax
    mov r15, rax
    jmp .parse_expr_span
.app_lit_seg:
    mov [r15 + ASTNode.next], rax
    mov r15, rax

.parse_expr_span:
    inc rcx                  ; skip '{'
    mov r8, r12
    add r8, rcx              ; expr_start_ptr
    xor r9, r9               ; expr_len = 0
    mov r10, 1               ; brace_depth = 1
    xor r11, r11             ; in_str = 0
    push r14
    push r15
    xor r14, r14             ; paren_depth = 0
    xor r15, r15             ; question_depth = 0

.scan_close:
    cmp rcx, r13
    jge .check_unterminated

    mov al, [r12 + rcx]

    test r11, r11
    jnz .in_string_mode

    cmp al, '"'
    je .enter_string_mode

    cmp al, '('
    je .inc_paren
    cmp al, ')'
    je .dec_paren

    cmp al, '{'
    je .inc_brace
    cmp al, '}'
    je .chk_rbrace

    cmp al, '?'
    je .chk_question

    cmp al, ':'
    je .chk_colon

    jmp .inc_expr

.enter_string_mode:
    mov r11, 1
    jmp .inc_expr

.in_string_mode:
    cmp al, '"'
    jne .inc_expr
    xor r11, r11
    jmp .inc_expr

.inc_paren:
    inc r14
    jmp .inc_expr

.dec_paren:
    test r14, r14
    jz .inc_expr
    dec r14
    jmp .inc_expr

.inc_brace:
    inc r10
    jmp .inc_expr

.chk_rbrace:
    dec r10
    jz .finish_expr_span
    jmp .inc_expr

.chk_question:
    test r14, r14
    jnz .inc_expr
    cmp r10, 1
    jne .inc_expr
    inc r15                  ; question_depth++
    jmp .inc_expr

.chk_colon:
    test r14, r14
    jnz .inc_expr
    cmp r10, 1
    jne .inc_expr

    test r15, r15
    jnz .match_question

    ; Stray ':' at depth 0
    mov rsi, err_fstr_unexpected_colon
    call print_err
    mov rdi, [rbx + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.match_question:
    dec r15
    jmp .inc_expr

.inc_expr:
    inc rcx
    inc r9
    jmp .scan_close

.check_unterminated:
    test r10, r10
    jz .finish_expr_span
    mov rsi, err_fstr_unterminated
    call print_err
    mov rdi, [rbx + Token.line]
    call print_err_num
    mov rsi, s_close_paren_nl
    call print_err
    mov rdi, 1
    call sys_exit

.finish_expr_span:
    pop r15
    pop r14
    cmp rcx, r13
    jge .done_expr_parse
    inc rcx                  ; skip '}'

.done_expr_parse:
    push rcx
    push r8
    push r9
    mov rdi, r8
    mov rsi, r9
    call parse_span_expr
    pop r9
    pop r8
    pop rcx

    test r15, r15
    jnz .app_expr_seg
    mov r14, rax
    mov r15, rax
    jmp .reset_seg_start
.app_expr_seg:
    mov [r15 + ASTNode.next], rax
    mov r15, rax

.reset_seg_start:
    mov r8, r12
    add r8, rcx
    jmp .fstr_scan

.fstr_close_brace:
    mov r9, rcx
    inc r9
    cmp r9, r13
    jge .next_c_brace
    cmp byte [r12 + r9], '}'
    jne .next_c_brace
    inc rcx
.next_c_brace:
    inc rcx
    jmp .fstr_scan

.fstr_done_seg:
    mov r9, r12
    add r9, r13
    sub r9, r8
    jz .build_fstr_node

    push r8
    push r9
    mov rdi, r8
    mov rsi, r9
    call create_unescaped_literal_node
    pop r9
    pop r8

    test r15, r15
    jnz .app_tail_seg
    mov r14, rax
    mov r15, rax
    jmp .build_fstr_node
.app_tail_seg:
    mov [r15 + ASTNode.next], rax
    mov r15, rax

.build_fstr_node:
    mov rdi, AST_CALL
    call create_ast_node
    mov qword [rax + ASTNode.val], s_fstring
    mov qword [rax + ASTNode.val_len], 7
    mov [rax + ASTNode.child1], r14

    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret


parse_span_expr:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    sub rsp, 600

    mov r12, rdi             ; span_ptr
    mov r13, rsi             ; span_len

    mov rdi, r13
    inc rdi
    call malloc_bytes
    mov rbx, rax

    xor rcx, rcx
.copy_span:
    cmp rcx, r13
    jge .span_copied
    mov al, [r12 + rcx]
    mov [rbx + rcx], al
    inc rcx
    jmp .copy_span
.span_copied:
    mov byte [rbx + r13], 0

    mov rdi, rsp
    call save_lexer_state

    mov rdi, rbx
    call tokenize_source

    call parse_expr
    mov r12, rax

    mov rdi, rsp
    call restore_lexer_state

    mov rax, r12
    add rsp, 600
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
