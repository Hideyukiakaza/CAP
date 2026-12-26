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

; src/codegen/runtime_stubs.asm - Runtime Stubs for CAP v0.1 Executables
default rel

%include "src/codegen/target.inc"

section .text
global emit_x86_bars, emit_x86_window, emit_x86_iws, emit_x86_write, emit_x86_print_int, emit_x86_print_float, emit_x86_print_str, emit_x86_div_zero_trap, emit_x86_overflow_trap, emit_x86_alloc, emit_x86_free, emit_x86_input, emit_x86_type_mismatch_trap, emit_x86_format_int, emit_x86_format_value, emit_x86_oob_trap, emit_x86_print_list, emit_x86_dict_missing_trap, emit_x86_print_dict, emit_x86_bool_str
global _stub_x86_format_value_call_int_off, _stub_x86_print_list_fmt_off, _stub_x86_print_dict_fmt_off, _stub_x86_print_dict_list_off, _stub_x86_print_dict_self_off
global _stub_arm_format_value_call_int_off
global emit_arm_format_value
global emit_arm_bars, emit_arm_window, emit_arm_iws, emit_arm_write, emit_arm_print_int, emit_arm_print_float, emit_arm_print_str, emit_arm_div_zero_trap, emit_arm_overflow_trap, emit_arm_alloc, emit_arm_free, emit_arm_input, emit_arm_type_mismatch_trap, emit_arm_format_int, emit_arm_oob_trap, emit_arm_print_list, emit_arm_dict_missing_trap, emit_arm_print_dict
extern emit_bytes

emit_x86_print_int:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    mov r12, rdi         ; CodeBuf ptr

    lea rsi, [rel _stub_x86_print_int]
    mov rdx, _stub_x86_print_int_end - _stub_x86_print_int
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbx
    pop rbp
    ret


emit_x86_print_float:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_print_float]
    mov rdx, _stub_x86_print_float_end - _stub_x86_print_float
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_arm_print_float:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_pf]
    mov rdx, .bytes_arm_pf_end - .bytes_arm_pf
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_pf:
    db 0xFD, 0x7B, 0xB8, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF7, 0x63, 0x03, 0xA9
    db 0x13, 0xFC, 0x7F, 0xD3
    db 0x0D, 0x00, 0xF0, 0xD2
    db 0x09, 0x00, 0x2D, 0x8A
    db 0x20, 0x01, 0x67, 0x9E
    db 0x14, 0x00, 0x78, 0x9E
    db 0x81, 0x02, 0x62, 0x9E
    db 0x00, 0x38, 0x61, 0x1E
    db 0x0D, 0x90, 0xD0, 0xD2
    db 0xCD, 0x25, 0xE8, 0xF2
    db 0xA2, 0x01, 0x67, 0x9E
    db 0x00, 0x08, 0x62, 0x1E
    db 0x0D, 0xFC, 0xE7, 0xD2
    db 0xA3, 0x01, 0x67, 0x9E
    db 0x00, 0x28, 0x63, 0x1E
    db 0x15, 0x00, 0x78, 0x9E
    db 0xEA, 0xFF, 0x01, 0x91
    db 0x4B, 0x01, 0x80, 0x52
    db 0x4B, 0x01, 0x00, 0x39
    db 0x2C, 0x00, 0x80, 0xD2
    db 0xEF, 0xA7, 0x01, 0x91
    db 0x56, 0x01, 0x80, 0xD2
    db 0xCE, 0x00, 0x80, 0xD2
    db 0xB7, 0x0A, 0xD6, 0x9A
    db 0xF8, 0xD6, 0x16, 0x9B
    db 0x18, 0xC3, 0x00, 0x11
    db 0xF8, 0x01, 0x00, 0x39
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xF5, 0x03, 0x17, 0xAA
    db 0xCE, 0x05, 0x00, 0xF1
    db 0x21, 0xFF, 0xFF, 0x54
    db 0xEF, 0xA7, 0x01, 0x91
    db 0xCE, 0x00, 0x80, 0xD2
    db 0xDF, 0x05, 0x00, 0xF1
    db 0xED, 0x00, 0x00, 0x54
    db 0xEB, 0x01, 0x40, 0x39
    db 0x7F, 0xC1, 0x00, 0x71
    db 0x81, 0x00, 0x00, 0x54
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xCE, 0x05, 0x00, 0xD1
    db 0xF9, 0xFF, 0xFF, 0x17
    db 0xEB, 0x01, 0x40, 0x39
    db 0x4A, 0x05, 0x00, 0xD1
    db 0x4B, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xCE, 0x05, 0x00, 0xF1
    db 0x41, 0xFF, 0xFF, 0x54
    db 0xCB, 0x05, 0x80, 0x52
    db 0x4A, 0x05, 0x00, 0xD1
    db 0x4B, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0x56, 0x01, 0x80, 0xD2
    db 0x9F, 0x02, 0x00, 0xF1
    db 0xC1, 0x00, 0x00, 0x54
    db 0x4A, 0x05, 0x00, 0xD1
    db 0x0B, 0x06, 0x80, 0x52
    db 0x4B, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0x09, 0x00, 0x00, 0x14
    db 0x97, 0x0A, 0xD6, 0x9A
    db 0xF8, 0xD2, 0x16, 0x9B
    db 0x18, 0xC3, 0x00, 0x11
    db 0x4A, 0x05, 0x00, 0xD1
    db 0x58, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0xF4, 0x03, 0x17, 0xAA
    db 0x34, 0xFF, 0xFF, 0xB5
    db 0xB3, 0x00, 0x00, 0xB4
    db 0xAB, 0x05, 0x80, 0x52
    db 0x4A, 0x05, 0x00, 0xD1
    db 0x4B, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0x20, 0x00, 0x80, 0xD2
    db 0xE1, 0x03, 0x0A, 0xAA
    db 0xE2, 0x03, 0x0C, 0xAA
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xF7, 0x63, 0x43, 0xA9
    db 0xFD, 0x7B, 0xC8, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
.bytes_arm_pf_end:


emit_x86_print_str:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_print_str]
    mov rdx, _stub_x86_print_str_end - _stub_x86_print_str
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

emit_x86_dict_missing_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_dict_missing]
    mov rdx, _stub_x86_dict_missing_end - _stub_x86_dict_missing
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

emit_x86_print_dict:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_print_dict]
    mov rdx, _stub_x86_print_dict_end - _stub_x86_print_dict
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

; bool_str: rax = 0/1 -> rax = pointer to "False" / "True" (clobbers r11)
_stub_x86_bool_str:
    lea r11, [rel .strs]
    test rax, rax
    mov rax, r11
    jz .done
    add rax, 6
.done:
    ret
.strs:
    db "False", 0, "True", 0
_stub_x86_bool_str_end:

emit_x86_bool_str:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi
    lea rsi, [rel _stub_x86_bool_str]
    mov rdx, _stub_x86_bool_str_end - _stub_x86_bool_str
    mov rdi, r12
    call emit_bytes
    pop r12
    pop rbp
    ret

emit_x86_print_list:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_print_list]
    mov rdx, _stub_x86_print_list_end - _stub_x86_print_list
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

emit_x86_oob_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_oob]
    mov rdx, _stub_x86_oob_end - _stub_x86_oob
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_free:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_free]
    mov rdx, _stub_x86_free_end - _stub_x86_free
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_input:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_input]
    mov rdx, _stub_x86_input_end - _stub_x86_input
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_type_mismatch_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_type_mismatch]
    mov rdx, _stub_x86_type_mismatch_end - _stub_x86_type_mismatch
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_overflow_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_overflow]
    mov rdx, _stub_x86_overflow_end - _stub_x86_overflow
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_format_int:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_format_int]
    mov rdx, _stub_x86_format_int_end - _stub_x86_format_int
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_format_value:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi
    lea rsi, [rel _stub_x86_format_value]
    mov rdx, _stub_x86_format_value_end - _stub_x86_format_value
    mov rdi, r12
    call emit_bytes
    pop r12
    pop rbp
    ret

emit_x86_alloc:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_alloc]
    mov rdx, _stub_x86_alloc_end - _stub_x86_alloc
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_div_zero_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_div_zero]
    mov rdx, _stub_x86_div_zero_end - _stub_x86_div_zero
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_arm_print_int:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_pi]
    mov rdx, .bytes_arm_pi_end - .bytes_arm_pi
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_pi:
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xE9, 0x03, 0x00, 0xAA
    db 0xEF, 0xBF, 0x00, 0x91
    db 0x4B, 0x01, 0x80, 0x52
    db 0xEB, 0x01, 0x00, 0x39
    db 0x2C, 0x00, 0x80, 0xD2
    db 0x4D, 0x01, 0x80, 0xD2
    db 0x3F, 0x01, 0x00, 0xF1
    db 0xC1, 0x00, 0x00, 0x54
    db 0xEF, 0x05, 0x00, 0xD1
    db 0x0B, 0x06, 0x80, 0x52
    db 0xEB, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0x13, 0x00, 0x00, 0x14
    db 0x0A, 0x00, 0x80, 0xD2
    db 0x3F, 0x01, 0x00, 0xF1
    db 0x6A, 0x00, 0x00, 0x54
    db 0x2A, 0x00, 0x80, 0xD2
    db 0xE9, 0x03, 0x09, 0xCB
    db 0x2E, 0x09, 0xCD, 0x9A
    db 0xCB, 0xA5, 0x0D, 0x9B
    db 0x6B, 0xC1, 0x00, 0x11
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xEB, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0xE9, 0x03, 0x0E, 0xAA
    db 0x29, 0xFF, 0xFF, 0xB5
    db 0xAA, 0x00, 0x00, 0xB4
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xAB, 0x05, 0x80, 0x52
    db 0xEB, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0x20, 0x00, 0x80, 0xD2
    db 0xE1, 0x03, 0x0F, 0xAA
    db 0xE2, 0x03, 0x0C, 0xAA
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
.bytes_arm_pi_end:


emit_arm_print_str:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_ps]
    mov rdx, .bytes_arm_ps_end - .bytes_arm_ps
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_ps:
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xE9, 0x03, 0x00, 0xAA
    db 0x0C, 0x00, 0x80, 0xD2
    db 0x2B, 0x69, 0x6C, 0x38
    db 0x6B, 0x00, 0x00, 0x34
    db 0x8C, 0x05, 0x00, 0x91
    db 0xFD, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0xE1, 0x03, 0x09, 0xAA
    db 0xE2, 0x03, 0x0C, 0xAA
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xEF, 0xBF, 0x00, 0x91
    db 0x4B, 0x01, 0x80, 0x52
    db 0xEB, 0x01, 0x00, 0x39
    db 0x20, 0x00, 0x80, 0xD2
    db 0xE1, 0x03, 0x0F, 0xAA
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
.bytes_arm_ps_end:


emit_arm_format_value:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi
    lea rsi, [rel stub_arm_format_value_bytes]
    mov rdx, stub_arm_format_value_bytes_end - stub_arm_format_value_bytes
    mov rdi, r12
    call emit_bytes
    pop r12
    pop rbp
    ret

emit_arm_format_int:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_fmt]
    mov rdx, .bytes_arm_fmt_end - .bytes_arm_fmt
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_fmt:
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x0B, 0x00, 0xF9
    db 0xF4, 0x0F, 0x00, 0xF9
    db 0xE9, 0x03, 0x00, 0xAA
    db 0xEA, 0x03, 0x01, 0xAA
    db 0x3F, 0x01, 0x00, 0xF1
    db 0xC1, 0x00, 0x00, 0x54
    db 0x0B, 0x06, 0x80, 0x52
    db 0x4B, 0x01, 0x00, 0x39
    db 0x5F, 0x05, 0x00, 0x39
    db 0x20, 0x00, 0x80, 0xD2
    db 0x1F, 0x00, 0x00, 0x14
    db 0x10, 0x00, 0x80, 0xD2
    db 0x3F, 0x01, 0x00, 0xF1
    db 0x6A, 0x00, 0x00, 0x54
    db 0x30, 0x00, 0x80, 0xD2
    db 0xE9, 0x03, 0x09, 0xCB
    db 0xEF, 0x03, 0x00, 0x91
    db 0x0C, 0x00, 0x80, 0xD2
    db 0x4D, 0x01, 0x80, 0xD2
    db 0x2E, 0x09, 0xCD, 0x9A
    db 0xCB, 0xA5, 0x0D, 0x9B
    db 0x6B, 0xC1, 0x00, 0x11
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xEB, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0xE9, 0x03, 0x0E, 0xAA
    db 0x29, 0xFF, 0xFF, 0xB5
    db 0xB0, 0x00, 0x00, 0xB4
    db 0xEF, 0x05, 0x00, 0xD1
    db 0xAB, 0x05, 0x80, 0x52
    db 0xEB, 0x01, 0x00, 0x39
    db 0x8C, 0x05, 0x00, 0x91
    db 0xE0, 0x03, 0x0C, 0xAA
    db 0x0D, 0x00, 0x80, 0xD2
    db 0xBF, 0x01, 0x0C, 0xEB
    db 0xAA, 0x00, 0x00, 0x54
    db 0xEB, 0x69, 0x6D, 0x38
    db 0x4B, 0x69, 0x2D, 0x38
    db 0xAD, 0x05, 0x00, 0x91
    db 0xFB, 0xFF, 0xFF, 0x17
    db 0x5F, 0x69, 0x2C, 0x38
    db 0xF3, 0x0B, 0x40, 0xF9
    db 0xF4, 0x0F, 0x40, 0xF9
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
.bytes_arm_fmt_end:


emit_arm_alloc:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_alloc]
    mov rdx, .bytes_arm_alloc_end - .bytes_arm_alloc
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_alloc:
    db 0xFD, 0x7B, 0xBE, 0xA9    ; stp x29, x30, [sp, #-32]!
    db 0xFD, 0x03, 0x00, 0x91    ; mov x29, sp
    db 0xE0, 0x0B, 0x00, 0xF9    ; str x0, [sp, #16]
    db 0x01, 0x20, 0x00, 0x91    ; add x1, x0, #8
    db 0x00, 0x00, 0x80, 0xD2    ; mov x0, #0
    db 0x62, 0x00, 0x80, 0xD2    ; mov x2, #3 (PROT_READ|PROT_WRITE)
    db 0x43, 0x04, 0x80, 0xD2    ; mov x3, #34 (MAP_PRIVATE|MAP_ANONYMOUS)
    db 0x04, 0x00, 0x80, 0x92    ; mov x4, #-1
    db 0x05, 0x00, 0x80, 0xD2    ; mov x5, #0
    db 0xC8, 0x1B, 0x80, 0xD2    ; mov x8, #222 (sys_mmap)
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db 0xE1, 0x0B, 0x40, 0xF9    ; ldr x1, [sp, #16]
    db 0x01, 0x00, 0x00, 0xF9    ; str x1, [x0]
    db 0x00, 0x20, 0x00, 0x91    ; add x0, x0, #8
    db 0xFD, 0x7B, 0xC2, 0xA8    ; ldp x29, x30, [sp], #32
    db 0xC0, 0x03, 0x5F, 0xD6    ; ret
.bytes_arm_alloc_end:


emit_arm_free:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_free]
    mov rdx, .bytes_arm_free_end - .bytes_arm_free
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_free:
    db 0xFD, 0x7B, 0xBF, 0xA9    ; stp x29, x30, [sp, #-16]!
    db 0xFD, 0x03, 0x00, 0x91    ; mov x29, sp
    db 0xC0, 0x00, 0x00, 0xB4    ; cbz x0, +6
    db 0x01, 0x80, 0x5F, 0xF8    ; ldur x1, [x0, #-8]
    db 0x21, 0x20, 0x00, 0x91    ; add x1, x1, #8
    db 0x00, 0x20, 0x00, 0xD1    ; sub x0, x0, #8
    db 0xE8, 0x1A, 0x80, 0xD2    ; mov x8, #215 (sys_munmap)
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db 0xFD, 0x7B, 0xC1, 0xA8    ; ldp x29, x30, [sp], #16
    db 0xC0, 0x03, 0x5F, 0xD6    ; ret
.bytes_arm_free_end:


emit_arm_div_zero_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_dz]
    mov rdx, .bytes_arm_dz_end - .bytes_arm_dz
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_dz:
    db 0x40, 0x00, 0x80, 0xD2    ; mov x0, #2
    db 0xE1, 0x00, 0x00, 0x10    ; adr x1, +28
    db 0xE2, 0x03, 0x80, 0xD2    ; mov x2, #31
    db 0x08, 0x08, 0x80, 0xD2    ; mov x8, #64
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db 0xA0, 0x0C, 0x80, 0xD2    ; mov x0, #101
    db 0xC8, 0x0B, 0x80, 0xD2    ; mov x8, #94 (sys_exit_group)
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db "RuntimeError: division by zero", 10, 0
.bytes_arm_dz_end:


emit_arm_overflow_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_ovf]
    mov rdx, .bytes_arm_ovf_end - .bytes_arm_ovf
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_ovf:
    db 0x40, 0x00, 0x80, 0xD2    ; mov x0, #2
    db 0xE1, 0x00, 0x00, 0x10    ; adr x1, +28
    db 0xE2, 0x03, 0x80, 0xD2    ; mov x2, #31
    db 0x08, 0x08, 0x80, 0xD2    ; mov x8, #64
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db 0xA0, 0x0C, 0x80, 0xD2    ; mov x0, #101
    db 0xC8, 0x0B, 0x80, 0xD2    ; mov x8, #94 (sys_exit_group)
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db "RuntimeError: integer overflow", 10, 0
.bytes_arm_ovf_end:


emit_arm_type_mismatch_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_tm]
    mov rdx, .bytes_arm_tm_end - .bytes_arm_tm
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_tm:
    db 0x40, 0x00, 0x80, 0xD2    ; mov x0, #2
    db 0xE1, 0x00, 0x00, 0x10    ; adr x1, +28
    db 0x82, 0x06, 0x80, 0xD2    ; mov x2, #52
    db 0x08, 0x08, 0x80, 0xD2    ; mov x8, #64
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db 0xA0, 0x0C, 0x80, 0xD2    ; mov x0, #101
    db 0xC8, 0x0B, 0x80, 0xD2    ; mov x8, #94 (sys_exit_group)
    db 0x01, 0x00, 0x00, 0xD4    ; svc #0
    db "RuntimeError: type mismatch in arithmetic operation", 10, 0, 0, 0, 0
.bytes_arm_tm_end:


emit_arm_input:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_inp]
    mov rdx, .bytes_arm_inp_end - .bytes_arm_inp
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

; NOTE: Inter-stub dependency — emit_arm_input calls emit_arm_alloc.
; The BL instruction at offset +0x44 inside .bytes_arm_inp is dynamically back-patched
; in arm_emit.asm using patch_dword.
.bytes_arm_inp:
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x0B, 0x00, 0xF9
    db 0xF4, 0x0F, 0x00, 0xF9
    db 0xF5, 0x13, 0x00, 0xF9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0xF4, 0x03, 0x01, 0xAA
    db 0x7F, 0x02, 0x00, 0xF1
    db 0x00, 0x01, 0x00, 0x54
    db 0x9F, 0x02, 0x00, 0xF1
    db 0xC0, 0x00, 0x00, 0x54
    db 0x20, 0x00, 0x80, 0xD2
    db 0xE1, 0x03, 0x13, 0xAA
    db 0xE2, 0x03, 0x14, 0xAA
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x00, 0x20, 0x80, 0xD2
    db 0x00, 0x00, 0x00, 0x94    ; +0x44: BL alloc placeholder
    db 0xF5, 0x03, 0x00, 0xAA
    db 0x13, 0x00, 0x80, 0xD2
    db 0x7F, 0xFA, 0x03, 0xF1
    db 0x2A, 0x02, 0x00, 0x54
    db 0x00, 0x00, 0x80, 0xD2
    db 0xA1, 0x02, 0x13, 0x8B
    db 0x22, 0x00, 0x80, 0xD2
    db 0xE8, 0x07, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x04, 0x00, 0xF1
    db 0x41, 0x01, 0x00, 0x54
    db 0xAB, 0x6A, 0x73, 0x38
    db 0x7F, 0x29, 0x00, 0x71
    db 0xA0, 0x00, 0x00, 0x54
    db 0x7F, 0x35, 0x00, 0x71
    db 0x60, 0x00, 0x00, 0x54
    db 0x73, 0x06, 0x00, 0x91
    db 0xF1, 0xFF, 0xFF, 0x17
    db 0xBF, 0x6A, 0x33, 0x38
    db 0x02, 0x00, 0x00, 0x14
    db 0xBF, 0x6A, 0x33, 0x38
    db 0xF3, 0x08, 0x00, 0xB4
    db 0x0D, 0x00, 0x80, 0xD2
    db 0xAB, 0x02, 0x40, 0x39
    db 0x7F, 0xB5, 0x00, 0x71
    db 0x81, 0x00, 0x00, 0x54
    db 0x2D, 0x00, 0x80, 0xD2
    db 0x7F, 0x06, 0x00, 0xF1
    db 0x00, 0x08, 0x00, 0x54
    db 0x0C, 0x00, 0x80, 0xD2
    db 0x0E, 0x00, 0x80, 0xD2
    db 0xEF, 0x03, 0x0D, 0xAA
    db 0xFF, 0x01, 0x13, 0xEB
    db 0xAA, 0x01, 0x00, 0x54
    db 0xAB, 0x6A, 0x6F, 0x38
    db 0x7F, 0xB9, 0x00, 0x71
    db 0x61, 0x00, 0x00, 0x54
    db 0x8C, 0x05, 0x00, 0x91
    db 0x06, 0x00, 0x00, 0x14
    db 0x7F, 0xC1, 0x00, 0x71
    db 0x8B, 0x06, 0x00, 0x54
    db 0x7F, 0xE5, 0x00, 0x71
    db 0x4C, 0x06, 0x00, 0x54
    db 0xCE, 0x05, 0x00, 0x91
    db 0xEF, 0x05, 0x00, 0x91
    db 0xF3, 0xFF, 0xFF, 0x17
    db 0xCE, 0x05, 0x00, 0xB4
    db 0x9F, 0x01, 0x00, 0xF1
    db 0x80, 0x00, 0x00, 0x54
    db 0x9F, 0x05, 0x00, 0xF1
    db 0xA0, 0x02, 0x00, 0x54
    db 0x29, 0x00, 0x00, 0x14
    db 0x00, 0x00, 0x80, 0xD2
    db 0xAF, 0x02, 0x0D, 0x8B
    db 0x4A, 0x01, 0x80, 0xD2
    db 0xEB, 0x01, 0x40, 0x39
    db 0x2B, 0x01, 0x00, 0x34
    db 0x7F, 0xC1, 0x00, 0x71
    db 0xEB, 0x00, 0x00, 0x54
    db 0x7F, 0xE5, 0x00, 0x71
    db 0xAC, 0x00, 0x00, 0x54
    db 0x6B, 0xC1, 0x00, 0x51
    db 0x00, 0x2C, 0x0A, 0x9B
    db 0xEF, 0x05, 0x00, 0x91
    db 0xF7, 0xFF, 0xFF, 0x17
    db 0xAB, 0x02, 0x40, 0x39
    db 0x7F, 0xB5, 0x00, 0x71
    db 0x41, 0x00, 0x00, 0x54
    db 0xE0, 0x03, 0x00, 0xCB
    db 0x21, 0x00, 0x80, 0xD2
    db 0x18, 0x00, 0x00, 0x14
    db 0x00, 0x00, 0x80, 0xD2
    db 0xAF, 0x02, 0x0D, 0x8B
    db 0x4A, 0x01, 0x80, 0xD2
    db 0xEB, 0x01, 0x40, 0x39
    db 0x6B, 0x01, 0x00, 0x34
    db 0x7F, 0xB9, 0x00, 0x71
    db 0x20, 0x01, 0x00, 0x54
    db 0x7F, 0xC1, 0x00, 0x71
    db 0xEB, 0x00, 0x00, 0x54
    db 0x7F, 0xE5, 0x00, 0x71
    db 0xAC, 0x00, 0x00, 0x54
    db 0x6B, 0xC1, 0x00, 0x51
    db 0x00, 0x2C, 0x0A, 0x9B
    db 0xEF, 0x05, 0x00, 0x91
    db 0xF5, 0xFF, 0xFF, 0x17
    db 0xAB, 0x02, 0x40, 0x39
    db 0x7F, 0xB5, 0x00, 0x71
    db 0x41, 0x00, 0x00, 0x54
    db 0xE0, 0x03, 0x00, 0xCB
    db 0x41, 0x00, 0x80, 0xD2
    db 0x03, 0x00, 0x00, 0x14
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x61, 0x00, 0x80, 0xD2
    db 0xF3, 0x0B, 0x40, 0xF9
    db 0xF4, 0x0F, 0x40, 0xF9
    db 0xF5, 0x13, 0x40, 0xF9
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
.bytes_arm_inp_end:


; Machine code template routines
_stub_x86_print_int:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov rax, rdi
    lea rsi, [rbp - 1]
    mov byte [rsi], 10
    mov rcx, 1
    mov rbx, 10

    test rax, rax
    jnz .p_check_neg
    dec rsi
    mov byte [rsi], '0'
    inc rcx
    jmp .p_write

.p_check_neg:
    xor r8, r8               ; is_neg = 0
    test rax, rax
    jns .p_loop
    mov r8, 1                ; is_neg = 1
    neg rax                  ; abs(n)

.p_loop:
    test rax, rax
    jz .p_check_sign
    xor rdx, rdx
    div rbx
    add dl, '0'
    dec rsi
    mov [rsi], dl
    inc rcx
    jmp .p_loop

.p_check_sign:
    test r8, r8
    jz .p_write
    dec rsi
    mov byte [rsi], '-'
    inc rcx

.p_write:
    mov rdx, rcx
    mov rdi, 1
    mov rax, 1
    syscall
    mov rsp, rbp
    pop rbp
    ret
_stub_x86_print_int_end:


_stub_x86_print_float:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 128

    movq xmm0, rdi
    movq rax, xmm0

    lea rdi, [rbp - 1]
    mov byte [rdi], 10
    mov rcx, 1

    bt rax, 63
    jnc .pf_pos
    mov rbx, 0x7FFFFFFFFFFFFFFF
    movq xmm1, rbx
    andpd xmm0, xmm1
    mov r8, 1
    jmp .pf_split

.pf_pos:
    xor r8, r8

.pf_split:
    cvttsd2si rax, xmm0
    mov r11, rax
    cvtsi2sd xmm1, rax
    subsd xmm0, xmm1

    mov rbx, 0x412E848000000000
    movq xmm2, rbx
    mulsd xmm0, xmm2
    mov rbx, 0x3FE0000000000000
    movq xmm3, rbx
    addsd xmm0, xmm3
    cvttsd2si rbx, xmm0

    lea rsi, [rbp - 27]
    mov r9, 6
    mov r10, 10
.pf_frac_loop:
    xor rdx, rdx
    mov rax, rbx
    div r10
    mov rbx, rax
    add dl, '0'
    mov [rsi], dl
    dec rsi
    dec r9
    jnz .pf_frac_loop

    lea rsi, [rbp - 27]
    mov r9, 6
.pf_strip_loop:
    cmp r9, 1
    jle .pf_strip_done
    cmp byte [rsi], '0'
    jne .pf_strip_done
    dec rsi
    dec r9
    jmp .pf_strip_loop

.pf_strip_done:
    mov r10, r9
.pf_copy_frac:
    mov al, [rbp - 33 + r10]
    dec rdi
    mov [rdi], al
    inc rcx
    dec r10
    jnz .pf_copy_frac

    dec rdi
    mov byte [rdi], '.'
    inc rcx

    mov rax, r11
    mov r10, 10
    test rax, rax
    jnz .pf_int_loop
    dec rdi
    mov byte [rdi], '0'
    inc rcx
    jmp .pf_chk_sign

.pf_int_loop:
    test rax, rax
    jz .pf_chk_sign
    xor rdx, rdx
    div r10
    add dl, '0'
    dec rdi
    mov [rdi], dl
    inc rcx
    jmp .pf_int_loop

.pf_chk_sign:
    test r8, r8
    jz .pf_write
    dec rdi
    mov byte [rdi], '-'
    inc rcx

.pf_write:
    mov rdx, rcx
    mov rsi, rdi
    mov rdi, 1
    mov rax, 1
    syscall

    add rsp, 128
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_print_float_end:


_stub_x86_print_str:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov r12, rdi             ; str_ptr
    xor rcx, rcx             ; len = 0
.ps_len_loop:
    cmp byte [r12 + rcx], 0
    je .ps_len_done
    inc rcx
    jmp .ps_len_loop
.ps_len_done:
    ; string + newline in one writev syscall
    sub rsp, 48
    mov [rsp], r12           ; iov[0].base
    mov [rsp + 8], rcx       ; iov[0].len
    mov byte [rsp + 32], 10
    lea rax, [rsp + 32]
    mov [rsp + 16], rax      ; iov[1].base
    mov qword [rsp + 24], 1  ; iov[1].len
    mov rdi, 1               ; STDOUT
    mov rsi, rsp
    mov rdx, 2
    mov rax, 20              ; sys_writev
    syscall
    add rsp, 48

    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_print_str_end:



; rdi=value, rsi=tag, rdx=destination; returns rax=next destination.
; Tags: 1=int, 2=float (current runtime's integer fallback), 3=string,
; 4=list, 5=dict.  The helper never writes to stdout.

stub_arm_format_value_bytes:
    db 0x3F, 0x18, 0x00, 0xF1, 0x61, 0x01, 0x00, 0x54, 0xE9, 0x00, 0x00, 0x10, 0x1F, 0x00, 0x00, 0xF1
    db 0xCA, 0x00, 0x80, 0xD2, 0x4A, 0x11, 0x9F, 0x9A, 0x20, 0x01, 0x0A, 0x8B, 0x61, 0x00, 0x80, 0xD2
    db 0x04, 0x00, 0x00, 0x14, 0x46, 0x61, 0x6C, 0x73, 0x65, 0x00, 0x54, 0x72, 0x75, 0x65, 0x00, 0x00
    db 0xFD, 0x7B, 0xBC, 0xA9, 0xFD, 0x03, 0x00, 0x91, 0xF3, 0x53, 0x01, 0xA9, 0xF5, 0x5B, 0x02, 0xA9
    db 0xF7, 0x63, 0x03, 0xA9, 0xF3, 0x03, 0x00, 0xAA, 0xF4, 0x03, 0x01, 0xAA, 0xF7, 0x03, 0x02, 0xAA
    db 0x9F, 0x0E, 0x00, 0xF1, 0x80, 0x01, 0x00, 0x54, 0x9F, 0x36, 0x00, 0xF1, 0xE0, 0x01, 0x00, 0x54
    db 0x9F, 0x12, 0x00, 0xF1, 0xE0, 0x02, 0x00, 0x54, 0x9F, 0x16, 0x00, 0xF1, 0x00, 0x06, 0x00, 0x54
    db 0xE0, 0x03, 0x13, 0xAA, 0xE1, 0x03, 0x17, 0xAA, 0x00, 0x00, 0x00, 0x94, 0xF7, 0x02, 0x00, 0x8B
    db 0x52, 0x00, 0x00, 0x14, 0xF8, 0x03, 0x13, 0xAA, 0x0A, 0x17, 0x40, 0x38, 0xEA, 0x09, 0x00, 0x34
    db 0xEA, 0x16, 0x00, 0x38, 0xFD, 0xFF, 0xFF, 0x17, 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38
    db 0xF8, 0x03, 0x13, 0xAA, 0x0A, 0x17, 0x40, 0x38, 0x6A, 0x00, 0x00, 0x34, 0xEA, 0x16, 0x00, 0x38
    db 0xFD, 0xFF, 0xFF, 0x17, 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x43, 0x00, 0x00, 0x14
    db 0x6A, 0x0B, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0xD3, 0x02, 0x00, 0xB4, 0x76, 0x02, 0x40, 0xF9
    db 0x15, 0x00, 0x80, 0xD2, 0xBF, 0x02, 0x16, 0xEB, 0x42, 0x02, 0x00, 0x54, 0xB5, 0x00, 0x00, 0xB4
    db 0x8A, 0x05, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x0A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38
    db 0x78, 0x12, 0x15, 0x8B, 0x18, 0x43, 0x00, 0x91, 0x00, 0x03, 0x40, 0xF9, 0x01, 0x07, 0x40, 0xF9
    db 0x3F, 0x0C, 0x00, 0xF1, 0x41, 0x00, 0x00, 0x54, 0xA1, 0x01, 0x80, 0xD2, 0xE2, 0x03, 0x17, 0xAA
    db 0xBC, 0xFF, 0xFF, 0x97, 0xF7, 0x03, 0x00, 0xAA, 0xB5, 0x06, 0x00, 0x91, 0xEE, 0xFF, 0xFF, 0x17
    db 0xAA, 0x0B, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x28, 0x00, 0x00, 0x14, 0x6A, 0x0F, 0x80, 0x52
    db 0xEA, 0x16, 0x00, 0x38, 0x73, 0x04, 0x00, 0xB4, 0x76, 0x02, 0x40, 0xF9, 0x15, 0x00, 0x80, 0xD2
    db 0xBF, 0x02, 0x16, 0xEB, 0xE2, 0x03, 0x00, 0x54, 0xB5, 0x00, 0x00, 0xB4, 0x8A, 0x05, 0x80, 0x52
    db 0xEA, 0x16, 0x00, 0x38, 0x0A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x78, 0x16, 0x15, 0x8B
    db 0x18, 0x43, 0x00, 0x91, 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x0B, 0x03, 0x40, 0xF9
    db 0x6A, 0x15, 0x40, 0x38, 0x6A, 0x00, 0x00, 0x34, 0xEA, 0x16, 0x00, 0x38, 0xFD, 0xFF, 0xFF, 0x17
    db 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x4A, 0x07, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38
    db 0x0A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x00, 0x0B, 0x40, 0xF9, 0x01, 0x0F, 0x40, 0xF9
    db 0x3F, 0x0C, 0x00, 0xF1, 0x41, 0x00, 0x00, 0x54, 0xA1, 0x01, 0x80, 0xD2, 0xE2, 0x03, 0x17, 0xAA
    db 0x94, 0xFF, 0xFF, 0x97, 0xF7, 0x03, 0x00, 0xAA, 0xB5, 0x06, 0x00, 0x91, 0xE1, 0xFF, 0xFF, 0x17
    db 0xAA, 0x0F, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0xE0, 0x03, 0x17, 0xAA, 0xF7, 0x63, 0x43, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9, 0xF3, 0x53, 0x41, 0xA9, 0xFD, 0x7B, 0xC4, 0xA8, 0xC0, 0x03, 0x5F, 0xD6
stub_arm_format_value_bytes_end:
_stub_arm_format_value_call_int_off equ 0x78

_stub_x86_format_value:
.fv_self:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8                ; align stack before helper/recursive calls
    mov r12, rdi              ; value / collection pointer
    mov r13, rsi              ; tag
    mov r15, rdx              ; destination cursor

    cmp r13, 6                ; BOOL -> "False" / "True"
    jne .fv_not_bool
    test r12, r12
    lea r12, [rel .fv_bool_strs]
    jz .fv_bool_done
    add r12, 6
.fv_bool_done:
    mov r13, 3
.fv_not_bool:
    cmp r13, 3
    je .fv_string_plain
    cmp r13, 13               ; internal tag: quote strings inside collections
    je .fv_string_quoted
    cmp r13, 4
    je .fv_list
    cmp r13, 5
    je .fv_dict
    mov rdi, r12
    mov rsi, r15
.fv_call_int:
    call _stub_x86_format_int
_stub_x86_format_value_call_int_off equ .fv_call_int - _stub_x86_format_value
    add r15, rax
    jmp .fv_done

.fv_string_plain:
    mov rbx, r12
.fv_string_loop:
    mov al, [rbx]
    test al, al
    jz .fv_string_end
    mov [r15], al
    inc rbx
    inc r15
    jmp .fv_string_loop
.fv_string_end:
    jmp .fv_done

.fv_string_quoted:
    mov byte [r15], '"'
    inc r15
    mov rbx, r12
.fv_string_quoted_loop:
    mov al, [rbx]
    test al, al
    jz .fv_string_quoted_end
    mov [r15], al
    inc rbx
    inc r15
    jmp .fv_string_quoted_loop
.fv_string_quoted_end:
    mov byte [r15], '"'
    inc r15
    jmp .fv_done

.fv_list:
    mov byte [r15], '['
    inc r15
    test r12, r12
    jz .fv_list_end
    mov r14, [r12]            ; element count
    xor rbx, rbx              ; index
.fv_list_loop:
    cmp rbx, r14
    jae .fv_list_end
    test rbx, rbx
    jz .fv_list_item
    mov word [r15], 0x202C    ; ", "
    add r15, 2
.fv_list_item:
    mov rdi, rbx
    shl rdi, 4
    add rdi, r12
    add rdi, 16
    mov rsi, [rdi + 8]
    cmp rsi, 3
    jne .fv_list_tag_ready
    mov rsi, 13
.fv_list_tag_ready:
    mov rdi, [rdi]
    mov rdx, r15
    ; Keep index/count/collection in callee-saved registers across recursion.
    call .fv_self
    mov r15, rax
    inc rbx
    jmp .fv_list_loop
.fv_list_end:
    mov byte [r15], ']'
    inc r15
    jmp .fv_done

.fv_dict:
    mov byte [r15], '{'
    inc r15
    test r12, r12
    jz .fv_dict_end
    mov r14, [r12]
    xor rbx, rbx
.fv_dict_loop:
    cmp rbx, r14
    jae .fv_dict_end
    test rbx, rbx
    jz .fv_dict_key
    mov word [r15], 0x202C
    add r15, 2
.fv_dict_key:
    mov byte [r15], '"'
    inc r15
    mov rsi, rbx
    shl rsi, 5
    add rsi, r12
    add rsi, 16
    mov rdi, [rsi]
    mov r13, rsi
.fv_dict_key_loop:
    mov al, [rdi]
    test al, al
    jz .fv_dict_key_end
    mov [r15], al
    inc rdi
    inc r15
    jmp .fv_dict_key_loop
.fv_dict_key_end:
    mov byte [r15], '"'
    mov word [r15 + 1], 0x203A ; ": "
    add r15, 3
    mov rdi, [r13 + 16]
    mov rsi, [r13 + 24]
    cmp rsi, 3
    jne .fv_dict_tag_ready
    mov rsi, 13
.fv_dict_tag_ready:
    mov rdx, r15
    call .fv_self
    mov r15, rax
    ; Recover index from entry address (entry offset is 16 + index*32).
    mov rbx, r13
    sub rbx, r12
    sub rbx, 16
    shr rbx, 5
    inc rbx
    jmp .fv_dict_loop
.fv_dict_end:
    mov byte [r15], '}'
    inc r15

.fv_done:
    mov rax, r15
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
.fv_bool_strs:
    db "False", 0, "True", 0
_stub_x86_format_value_end:

_stub_x86_print_list:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi              ; r12 = list_ptr
    test r12, r12
    jz .pl_done

    sub rsp, 16
    mov byte [rsp], 0x5B
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    mov r13, [r12]
    xor r14, r14

.pl_elem_loop:
    cmp r14, r13
    jge .pl_loop_done

    mov rbx, r14
    shl rbx, 4
    add rbx, r12
    add rbx, 16
    mov r15, [rbx]
    mov rcx, [rbx + 8]

    cmp rcx, 3
    je .pl_elem_str
    cmp rcx, 4
    je .pl_elem_list
    cmp rcx, 6
    je .pl_elem_bool

    mov rdi, r15
    sub rsp, 64
    lea rsi, [rsp + 32]
.pl_call_fmt:
    call _stub_x86_format_int
    mov rdx, rax
    mov rdi, 1
    mov rax, 1
    syscall
    add rsp, 64
    jmp .pl_check_comma

.pl_elem_bool:
    test r15, r15
    lea rsi, [rel .pl_bool_strs]
    mov edx, 5
    jz .pl_bool_out
    add rsi, 6
    mov edx, 4
.pl_bool_out:
    mov edi, 1
    mov eax, 1
    syscall
    jmp .pl_check_comma

.pl_elem_str:
    sub rsp, 16
    mov byte [rsp], 0x22
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    mov rdi, r15
    xor rdx, rdx
.pl_str_len:
    cmp byte [rdi + rdx], 0
    je .pl_str_write
    inc rdx
    jmp .pl_str_len
.pl_str_write:
    mov rsi, r15
    mov rdi, 1
    mov rax, 1
    syscall

    sub rsp, 16
    mov byte [rsp], 0x22
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16
    jmp .pl_check_comma

.pl_elem_list:
    mov rdi, r15
    call _stub_x86_print_list
    jmp .pl_check_comma

.pl_check_comma:
    inc r14
    cmp r14, r13
    jge .pl_loop_done

    sub rsp, 16
    mov word [rsp], 0x202C
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 2
    mov rax, 1
    syscall
    add rsp, 16
    jmp .pl_elem_loop

.pl_loop_done:
    sub rsp, 16
    mov byte [rsp], 0x5D
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

.pl_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
.pl_bool_strs:
    db "False", 0, "True", 0
_stub_x86_print_list_end:
_stub_x86_print_list_fmt_off equ _stub_x86_print_list.pl_call_fmt - _stub_x86_print_list


_stub_x86_div_zero:
    mov rdi, 2          ; STDERR
    lea rsi, [rel .msg]
    mov rdx, 31         ; len
    mov rax, 1          ; sys_write
    syscall
    mov rdi, 101        ; exit code 101
    mov rax, 60         ; sys_exit
    syscall
.msg: db "RuntimeError: division by zero", 10
_stub_x86_div_zero_end:


_stub_x86_oob:
    mov rdi, 2          ; STDERR
    lea rsi, [rel .msg]
    mov rdx, 32         ; len ("RuntimeError: index out of range\n")
    mov rax, 1          ; sys_write
    syscall
    mov rdi, 101        ; exit code 101
    mov rax, 60         ; sys_exit
    syscall
.msg: db "RuntimeError: index out of range", 10
_stub_x86_oob_end:


_stub_x86_dict_missing:
    mov rdi, 2          ; STDERR
    lea rsi, [rel .msg]
    mov rdx, 27         ; len ("RuntimeError: key not found\n")
    mov rax, 1          ; sys_write
    syscall
    mov rdi, 101        ; exit code 101
    mov rax, 60         ; sys_exit
    syscall
.msg: db "RuntimeError: key not found", 10
_stub_x86_dict_missing_end:


_stub_x86_print_dict:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi              ; r12 = dict_ptr
    test r12, r12
    jz .pd_done

    sub rsp, 16
    mov byte [rsp], 0x7B      ; '{'
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    mov r13, [r12]
    xor r14, r14

.pd_elem_loop:
    cmp r14, r13
    jge .pd_loop_done

    mov rbx, r14
    shl rbx, 5
    add rbx, r12
    add rbx, 16

    sub rsp, 16
    mov byte [rsp], 0x22      ; '"'
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    mov rdi, [rbx]
    xor rdx, rdx
.pd_key_len:
    cmp byte [rdi + rdx], 0
    je .pd_key_write
    inc rdx
    jmp .pd_key_len
.pd_key_write:
    mov rsi, rdi
    mov rdi, 1
    mov rax, 1
    syscall

    sub rsp, 16
    mov byte [rsp], 0x22      ; '"'
    mov byte [rsp + 1], 0x3A  ; ':'
    mov byte [rsp + 2], 0x20  ; ' '
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 3
    mov rax, 1
    syscall
    add rsp, 16

    mov r15, [rbx + 16]
    mov rcx, [rbx + 24]

    cmp rcx, 3
    je .pd_val_str
    cmp rcx, 4
    je .pd_val_list
    cmp rcx, 5
    je .pd_val_dict
    cmp rcx, 6
    je .pd_val_bool

    mov rdi, r15
    sub rsp, 64
    lea rsi, [rsp + 32]
.pd_call_fmt:
    call _stub_x86_format_int
    mov rdx, rax
    mov rdi, 1
    mov rax, 1
    syscall
    add rsp, 64
    jmp .pd_check_comma

.pd_val_bool:
    test r15, r15
    lea rsi, [rel .pd_bool_strs]
    mov edx, 5
    jz .pd_bool_out
    add rsi, 6
    mov edx, 4
.pd_bool_out:
    mov edi, 1
    mov eax, 1
    syscall
    jmp .pd_check_comma

.pd_val_str:
    sub rsp, 16
    mov byte [rsp], 0x22
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    mov rdi, r15
    xor rdx, rdx
.pd_str_len:
    cmp byte [rdi + rdx], 0
    je .pd_str_write
    inc rdx
    jmp .pd_str_len
.pd_str_write:
    mov rsi, r15
    mov rdi, 1
    mov rax, 1
    syscall

    sub rsp, 16
    mov byte [rsp], 0x22
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16
    jmp .pd_check_comma

.pd_val_list:
    mov rdi, r15
.pd_call_list:
    call _stub_x86_print_list
    jmp .pd_check_comma

.pd_val_dict:
    mov rdi, r15
.pd_call_dict:
    call _stub_x86_print_dict
    jmp .pd_check_comma

.pd_check_comma:
    inc r14
    cmp r14, r13
    jge .pd_loop_done

    sub rsp, 16
    mov word [rsp], 0x202C    ; ", "
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 2
    mov rax, 1
    syscall
    add rsp, 16
    jmp .pd_elem_loop

.pd_loop_done:
    sub rsp, 16
    mov byte [rsp], 0x7D      ; '}'
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

.pd_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
.pd_bool_strs:
    db "False", 0, "True", 0
_stub_x86_print_dict_end:
_stub_x86_print_dict_fmt_off equ _stub_x86_print_dict.pd_call_fmt - _stub_x86_print_dict
_stub_x86_print_dict_list_off equ _stub_x86_print_dict.pd_call_list - _stub_x86_print_dict
_stub_x86_print_dict_self_off equ _stub_x86_print_dict.pd_call_dict - _stub_x86_print_dict


_stub_x86_overflow:
    mov rdi, 2          ; STDERR
    lea rsi, [rel .msg]
    mov rdx, 31         ; len ("RuntimeError: integer overflow\n")
    mov rax, 1          ; sys_write
    syscall
    mov rdi, 101        ; exit code 101
    mov rax, 60         ; sys_exit
    syscall
.msg: db "RuntimeError: integer overflow", 10
_stub_x86_overflow_end:


_stub_x86_type_mismatch:
    mov rdi, 2          ; STDERR
    lea rsi, [rel .msg]
    mov rdx, 52         ; len ("RuntimeError: type mismatch in arithmetic operation\n")
    mov rax, 1          ; sys_write
    syscall
    mov rdi, 101        ; exit code 101
    mov rax, 60         ; sys_exit
    syscall
.msg: db "RuntimeError: type mismatch in arithmetic operation", 10
_stub_x86_type_mismatch_end:


; NOTE: Inter-stub dependency — _stub_x86_input calls _stub_x86_alloc.
; The call instruction below (at +0x34 from _stub_x86_input) is back-patched
; dynamically in x86_emit.asm using patch_dword so that stub emission order
; changes do not alter or break the target displacement.
_stub_x86_input:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rdi             ; prompt_ptr
    mov r13, rsi             ; prompt_len

    test r12, r12
    jz .input_read
    test r13, r13
    jz .input_read

    mov rdi, 1               ; STDOUT
    mov rsi, r12
    mov rdx, r13
    mov rax, 1               ; sys_write
    syscall

.input_read:
    mov rdi, 256
    call _stub_x86_alloc
    mov r14, rax             ; r14 = buf_ptr

    xor r15, r15             ; bytes_read = 0
.read_byte_loop:
    cmp r15, 254
    jge .read_done

    mov rdi, 0               ; STDIN
    lea rsi, [r14 + r15]
    mov rdx, 1
    mov rax, 0               ; sys_read
    syscall
    test rax, rax
    jle .read_done

    mov cl, [r14 + r15]
    cmp cl, 10               ; '\n'
    je .chop_nl
    cmp cl, 13               ; '\r'
    je .read_byte_loop
    inc r15
    jmp .read_byte_loop

.chop_nl:
    mov byte [r14 + r15], 0
    jmp .read_done_term

.read_done:
    mov byte [r14 + r15], 0  ; null terminate

.read_done_term:
    test r15, r15
    jz .input_is_str

    xor rcx, rcx             ; start_idx = 0
    mov rsi, r14
    mov al, [rsi]
    cmp al, '-'
    jne .check_digits
    mov rcx, 1               ; start_idx = 1
    cmp r15, 1
    je .input_is_str         ; "-" alone is str

.check_digits:
    xor r8, r8               ; dot_count = 0
    xor r9, r9               ; digit_count = 0
    mov rbx, rcx             ; start_idx

.scan_loop:
    cmp rbx, r15
    jge .scan_done
    mov al, [rsi + rbx]
    cmp al, '.'
    jne .chk_digit
    inc r8
    jmp .next_char

.chk_digit:
    cmp al, '0'
    jl .input_is_str
    cmp al, '9'
    jg .input_is_str
    inc r9

.next_char:
    inc rbx
    jmp .scan_loop

.scan_done:
    test r9, r9
    jz .input_is_str         ; no digits

    cmp r8, 0
    je .input_is_int
    cmp r8, 1
    je .input_is_float
    jmp .input_is_str

.input_is_int:
    xor rax, rax
    mov rdi, r14
    add rdi, rcx
.parse_int_loop:
    mov bl, [rdi]
    test bl, bl
    jz .parse_int_done
    cmp bl, '0'
    jl .parse_int_done
    cmp bl, '9'
    jg .parse_int_done
    sub bl, '0'
    imul rax, 10
    movzx rbx, bl
    add rax, rbx
    inc rdi
    jmp .parse_int_loop

.parse_int_done:
    cmp byte [r14], '-'
    jne .int_pos
    neg rax
.int_pos:
    mov rdx, 1               ; tag = 1 (INT)
    jmp .input_done

.input_is_float:
    xor rax, rax
    mov rdi, r14
    add rdi, rcx
.parse_float_loop:
    mov bl, [rdi]
    test bl, bl
    jz .parse_float_done
    cmp bl, '.'
    je .parse_float_done
    cmp bl, '0'
    jl .parse_float_done
    cmp bl, '9'
    jg .parse_float_done
    sub bl, '0'
    imul rax, 10
    movzx rbx, bl
    add rax, rbx
    inc rdi
    jmp .parse_float_loop

.parse_float_done:
    cmp byte [r14], '-'
    jne .float_pos
    neg rax
.float_pos:
    mov rdx, 2               ; tag = 2 (FLOAT)
    jmp .input_done

.input_empty:
.input_is_str:
    mov rax, r14             ; val = string ptr
    mov rdx, 3               ; tag = 3 (STRING)

.input_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_input_end:

emit_arm_oob_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_oob]
    mov rdx, .bytes_arm_oob_end - .bytes_arm_oob
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_oob:
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0x02, 0x04, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
.msg_oob: db "RuntimeError: index out of range", 10, 0, 0, 0
.bytes_arm_oob_end:

emit_arm_dict_missing_trap:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_dm]
    mov rdx, .bytes_arm_dm_end - .bytes_arm_dm
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_dm:
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0x82, 0x03, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
.msg_dm: db "RuntimeError: key not found", 10, 0, 0, 0, 0
.bytes_arm_dm_end:

emit_arm_print_dict:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_pd]
    mov rdx, .bytes_arm_pd_end - .bytes_arm_pd
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_pd:
    db 0xFD, 0x7B, 0xBD, 0xA9, 0xFD, 0x03, 0x00, 0x91, 0xF3, 0x53, 0x01, 0xA9, 0xF5, 0x5B, 0x02, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA, 0x73, 0x0F, 0x00, 0xB4, 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1
    db 0x61, 0x0F, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0x74, 0x02, 0x40, 0xF9
    db 0x15, 0x00, 0x80, 0xD2, 0xBF, 0x02, 0x14, 0xEB, 0xAA, 0x0C, 0x00, 0x54, 0x76, 0x42, 0x00, 0x91
    db 0xD6, 0x16, 0x15, 0x8B, 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1, 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0xC1, 0x02, 0x40, 0xF9, 0x02, 0x00, 0x80, 0xD2
    db 0x23, 0x68, 0x62, 0x38, 0x63, 0x00, 0x00, 0x34, 0x42, 0x04, 0x00, 0x91, 0xFD, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1, 0x41, 0x04, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0x41, 0x07, 0x80, 0x52
    db 0xE1, 0x07, 0x00, 0x39, 0x01, 0x04, 0x80, 0x52, 0xE1, 0x0B, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91
    db 0x62, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91
    db 0xC0, 0x0A, 0x40, 0xF9, 0x4F, 0x00, 0x00, 0x14, 0x3F, 0x0C, 0x00, 0xF1, 0xE0, 0x01, 0x00, 0x54
    db 0x3F, 0x10, 0x00, 0xF1, 0x60, 0x05, 0x00, 0x54, 0x3F, 0x14, 0x00, 0xF1, 0x60, 0x05, 0x00, 0x54
    db 0xFF, 0x03, 0x01, 0xD1, 0xE1, 0x83, 0x00, 0x91, 0xE5, 0xFF, 0xFF, 0x97, 0xE2, 0x03, 0x00, 0xAA
    db 0xE1, 0x83, 0x00, 0x91, 0x20, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x03, 0x01, 0x91, 0x23, 0x00, 0x00, 0x14, 0xFF, 0x43, 0x00, 0xD1, 0xE0, 0x03, 0x00, 0xF9
    db 0x20, 0x00, 0x80, 0xD2, 0x41, 0x04, 0x80, 0x52, 0xE1, 0x23, 0x00, 0x39, 0xE1, 0x23, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xE0, 0x03, 0x40, 0xF9
    db 0xFF, 0x43, 0x00, 0x91, 0xE1, 0x03, 0x00, 0xAA, 0x02, 0x00, 0x80, 0xD2, 0x23, 0x68, 0x62, 0x38
    db 0x63, 0x00, 0x00, 0x34, 0x42, 0x04, 0x00, 0x91, 0xFD, 0xFF, 0xFF, 0x17, 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1
    db 0x41, 0x04, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0x05, 0x00, 0x00, 0x14
    db 0x9C, 0xFF, 0xFF, 0x97, 0x03, 0x00, 0x00, 0x14, 0x9A, 0xFF, 0xFF, 0x97, 0x01, 0x00, 0x00, 0x14
    db 0xB5, 0x06, 0x00, 0x91, 0xBF, 0x02, 0x14, 0xEB, 0xAA, 0x01, 0x00, 0x54, 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1, 0x81, 0x05, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0x01, 0x04, 0x80, 0x52
    db 0xE1, 0x07, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x42, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0x9B, 0xFF, 0xFF, 0x17, 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1, 0xA1, 0x0F, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91
    db 0xF5, 0x5B, 0x42, 0xA9, 0xF3, 0x53, 0x41, 0xA9, 0xFD, 0x7B, 0xC3, 0xA8, 0xC0, 0x03, 0x5F, 0xD6
    db 0xC1, 0x0E, 0x40, 0xF9, 0x3F, 0x18, 0x00, 0xF1, 0xA1, 0x01, 0x00, 0x54, 0xA9, 0x01, 0x00, 0x10
    db 0x1F, 0x00, 0x00, 0xF1, 0xCA, 0x00, 0x80, 0xD2, 0x4A, 0x11, 0x9F, 0x9A, 0x21, 0x01, 0x0A, 0x8B
    db 0xA2, 0x00, 0x80, 0xD2, 0x8B, 0x00, 0x80, 0xD2, 0x62, 0x11, 0x82, 0x9A, 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xD6, 0xFF, 0xFF, 0x17, 0xA3, 0xFF, 0xFF, 0x17
    db 0x46, 0x61, 0x6C, 0x73, 0x65, 0x00, 0x54, 0x72, 0x75, 0x65, 0x00, 0x00
.bytes_arm_pd_end:

emit_arm_print_list:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_pl]
    mov rdx, .bytes_arm_pl_end - .bytes_arm_pl
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_pl:
    db 0xFD, 0x7B, 0xBD, 0xA9, 0xFD, 0x03, 0x00, 0x91, 0xF3, 0x53, 0x01, 0xA9, 0xF5, 0x5B, 0x02, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA, 0x13, 0x0B, 0x00, 0xB4, 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1
    db 0x61, 0x0B, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0x74, 0x02, 0x40, 0xF9
    db 0x15, 0x00, 0x80, 0xD2, 0xBF, 0x02, 0x14, 0xEB, 0x4A, 0x08, 0x00, 0x54, 0x76, 0x42, 0x00, 0x91
    db 0xD6, 0x12, 0x15, 0x8B, 0xC0, 0x02, 0x40, 0xF9, 0x4B, 0x00, 0x00, 0x14, 0x3F, 0x0C, 0x00, 0xF1
    db 0xA0, 0x01, 0x00, 0x54, 0x3F, 0x10, 0x00, 0xF1, 0x20, 0x05, 0x00, 0x54, 0xFF, 0x03, 0x01, 0xD1
    db 0xE1, 0x83, 0x00, 0x91, 0x01, 0x00, 0x00, 0x94, 0xE2, 0x03, 0x00, 0xAA, 0xE1, 0x83, 0x00, 0x91
    db 0x20, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x03, 0x01, 0x91
    db 0x21, 0x00, 0x00, 0x14, 0xFF, 0x43, 0x00, 0xD1, 0xE0, 0x03, 0x00, 0xF9, 0x20, 0x00, 0x80, 0xD2
    db 0x41, 0x04, 0x80, 0x52, 0xE1, 0x23, 0x00, 0x39, 0xE1, 0x23, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xE0, 0x03, 0x40, 0xF9, 0xFF, 0x43, 0x00, 0x91
    db 0xE1, 0x03, 0x00, 0xAA, 0x02, 0x00, 0x80, 0xD2, 0x23, 0x68, 0x62, 0x38, 0x63, 0x00, 0x00, 0x34
    db 0x42, 0x04, 0x00, 0x91, 0xFD, 0xFF, 0xFF, 0x17, 0x20, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4, 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1, 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0x03, 0x00, 0x00, 0x14, 0xBD, 0xFF, 0xFF, 0x97
    db 0x01, 0x00, 0x00, 0x14, 0xB5, 0x06, 0x00, 0x91, 0xBF, 0x02, 0x14, 0xEB, 0xAA, 0x01, 0x00, 0x54
    db 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1, 0x81, 0x05, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39
    db 0x01, 0x04, 0x80, 0x52, 0xE1, 0x07, 0x00, 0x39, 0xE1, 0x03, 0x00, 0x91, 0x42, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xFF, 0x43, 0x00, 0x91, 0xBE, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2, 0xFF, 0x43, 0x00, 0xD1, 0xA1, 0x0B, 0x80, 0x52, 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91, 0x22, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91, 0xF5, 0x5B, 0x42, 0xA9, 0xF3, 0x53, 0x41, 0xA9, 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6, 0xC1, 0x06, 0x40, 0xF9, 0x3F, 0x18, 0x00, 0xF1, 0xA1, 0x01, 0x00, 0x54
    db 0xA9, 0x01, 0x00, 0x10, 0x1F, 0x00, 0x00, 0xF1, 0xCA, 0x00, 0x80, 0xD2, 0x4A, 0x11, 0x9F, 0x9A
    db 0x21, 0x01, 0x0A, 0x8B, 0xA2, 0x00, 0x80, 0xD2, 0x8B, 0x00, 0x80, 0xD2, 0x62, 0x11, 0x82, 0x9A
    db 0x20, 0x00, 0x80, 0xD2, 0x08, 0x08, 0x80, 0xD2, 0x01, 0x00, 0x00, 0xD4, 0xD6, 0xFF, 0xFF, 0x17
    db 0xA7, 0xFF, 0xFF, 0x17, 0x46, 0x61, 0x6C, 0x73, 0x65, 0x00, 0x54, 0x72, 0x75, 0x65, 0x00, 0x00
.bytes_arm_pl_end:


_stub_x86_alloc:
    push rbp
    mov rbp, rsp
    push rbx
    push r12

    mov rbx, rdi             ; rbx = n (requested size)
    lea rsi, [rbx + 8]       ; rsi = n + 8 (mmap len)

    xor rdi, rdi             ; addr = 0
    mov rdx, 3               ; prot = PROT_READ|PROT_WRITE
    mov r10, 0x22            ; flags = MAP_PRIVATE|MAP_ANONYMOUS
    mov r8, -1               ; fd = -1
    xor r9, r9               ; offset = 0
    mov rax, 9               ; sys_mmap = 9
    syscall

    mov [rax], rbx           ; store size n in header
    add rax, 8               ; return ptr + 8

    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_alloc_end:


_stub_x86_free:
    push rbp
    mov rbp, rsp

    test rdi, rdi
    jz .free_done

    mov rsi, [rdi - 8]       ; rsi = n
    add rsi, 8               ; rsi = n + 8 (munmap len)
    sub rdi, 8               ; rdi = ptr - 8 (munmap addr)
    mov rax, 11              ; sys_munmap = 11
    syscall

.free_done:
    pop rbp
    ret
_stub_x86_free_end:


_stub_x86_format_int:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13

    mov rax, rdi             ; int val
    mov rbx, rsi             ; buf_ptr
    sub rsp, 32
    lea rsi, [rsp + 31]
    mov byte [rsi], 0
    mov rcx, 0
    mov r12, 10

    test rax, rax
    jnz .fmt_check_neg
    mov byte [rbx], '0'
    mov byte [rbx + 1], 0
    mov rax, 1
    jmp .fmt_done

.fmt_check_neg:
    xor r13, r13             ; is_neg = 0
    test rax, rax
    jns .fmt_loop
    mov r13, 1
    neg rax

.fmt_loop:
    test rax, rax
    jz .fmt_sign
    xor rdx, rdx
    div r12
    add dl, '0'
    dec rsi
    mov [rsi], dl
    inc rcx
    jmp .fmt_loop

.fmt_sign:
    test r13, r13
    jz .fmt_copy
    dec rsi
    mov byte [rsi], '-'
    inc rcx

.fmt_copy:
    mov rax, rcx             ; formatted len
    mov rdi, rbx             ; dst = buf_ptr
.copy_loop:
    test rcx, rcx
    jz .fmt_done
    mov dl, [rsi]
    mov [rdi], dl
    inc rsi
    inc rdi
    dec rcx
    jmp .copy_loop

.fmt_done:
    mov byte [rbx + rax], 0
    mov rsi, rbx
    add rsp, 32
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_format_int_end:


emit_x86_write:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_write]
    mov rdx, _stub_x86_write_end - _stub_x86_write
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_arm_write:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_write]
    mov rdx, .bytes_arm_write_end - .bytes_arm_write
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_write:
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0xF4, 0x03, 0x01, 0xAA
    db 0x15, 0x00, 0x80, 0xD2
    db 0x89, 0x6A, 0x75, 0x38
    db 0x69, 0x00, 0x00, 0x34
    db 0xB5, 0x06, 0x00, 0x91
    db 0xFD, 0xFF, 0xFF, 0x17
    db 0x08, 0x07, 0x80, 0xD2
    db 0x60, 0x0C, 0x80, 0x92
    db 0xE1, 0x03, 0x13, 0xAA
    db 0x22, 0x48, 0x80, 0xD2
    db 0x83, 0x34, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x00, 0x00, 0xF1
    db 0x0B, 0x02, 0x00, 0x54
    db 0xF6, 0x03, 0x00, 0xAA
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x16, 0xAA
    db 0xE1, 0x03, 0x14, 0xAA
    db 0xE2, 0x03, 0x15, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x28, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x16, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x00, 0x00, 0x80, 0xD2
    db 0x21, 0x00, 0x80, 0xD2
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0xE2, 0x03, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db "RuntimeError: cannot open file", 10, 0
.bytes_arm_write_end:


_stub_x86_write:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14

    mov rbx, rdi             ; path_ptr
    mov r12, rsi             ; body_ptr

    mov r13, r12
    xor rcx, rcx
.body_len_loop:
    cmp byte [r13 + rcx], 0
    je .body_len_done
    inc rcx
    jmp .body_len_loop
.body_len_done:
    mov r14, rcx             ; save body_len in r14 (syscall clobbers rcx)

    mov rdx, 420
    mov rsi, 577
    mov rdi, rbx
    mov rax, 2
    syscall

    test rax, rax
    js .cannot_open

    mov rbx, rax             ; fd

    mov rdx, r14             ; body_len
    mov rsi, r12
    mov rdi, rbx
    mov rax, 1
    syscall

    mov rdi, rbx
    mov rax, 3
    syscall

    xor rax, rax             ; return 0
    mov rdx, 1               ; INT tag = 1
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.cannot_open:
    mov rdi, 2               ; STDERR
    lea rsi, [rel .cannot_msg]
    mov rdx, 31              ; len
    mov rax, 1               ; sys_write
    syscall
    mov rdi, 101             ; exit 101
    mov rax, 60              ; sys_exit
    syscall
.cannot_msg: db "RuntimeError: cannot open file", 10
_stub_x86_write_end:


emit_x86_window:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_window]
    mov rdx, _stub_x86_window_end - _stub_x86_window
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_x86_iws:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_iws]
    mov rdx, _stub_x86_iws_end - _stub_x86_iws
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_arm_window:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_window]
    mov rdx, .bytes_arm_window_end - .bytes_arm_window
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_window:

    db 0xFD, 0x7B, 0xB8, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF7, 0x63, 0x03, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0xF4, 0x03, 0x01, 0xAA
    db 0xC8, 0x18, 0x80, 0xD2
    db 0x20, 0x00, 0x80, 0xD2
    db 0x21, 0x00, 0x80, 0xD2
    db 0x02, 0x00, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x00, 0x00, 0xF1
    db 0x2B, 0x13, 0x00, 0x54
    db 0xF5, 0x03, 0x00, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x00, 0x00, 0x79
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x08, 0x00, 0x39
    db 0x82, 0x0E, 0x80, 0x52
    db 0x22, 0x0C, 0x00, 0x39
    db 0xA2, 0x0D, 0x80, 0x52
    db 0x22, 0x10, 0x00, 0x39
    db 0x02, 0x0E, 0x80, 0x52
    db 0x22, 0x14, 0x00, 0x39
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x18, 0x00, 0x39
    db 0xC2, 0x05, 0x80, 0x52
    db 0x22, 0x1C, 0x00, 0x39
    db 0x02, 0x0B, 0x80, 0x52
    db 0x22, 0x20, 0x00, 0x39
    db 0x22, 0x06, 0x80, 0x52
    db 0x22, 0x24, 0x00, 0x39
    db 0x22, 0x28, 0x00, 0x39
    db 0xA2, 0x05, 0x80, 0x52
    db 0x22, 0x2C, 0x00, 0x39
    db 0xA2, 0x0E, 0x80, 0x52
    db 0x22, 0x30, 0x00, 0x39
    db 0xC2, 0x0D, 0x80, 0x52
    db 0x22, 0x34, 0x00, 0x39
    db 0x22, 0x0D, 0x80, 0x52
    db 0x22, 0x38, 0x00, 0x39
    db 0x02, 0x0F, 0x80, 0x52
    db 0x22, 0x3C, 0x00, 0x39
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x40, 0x00, 0x39
    db 0x02, 0x0B, 0x80, 0x52
    db 0x22, 0x44, 0x00, 0x39
    db 0x02, 0x06, 0x80, 0x52
    db 0x22, 0x48, 0x00, 0x39
    db 0x3F, 0x4C, 0x00, 0x39
    db 0x68, 0x19, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xC2, 0x0D, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x00, 0x00, 0xF1
    db 0x4B, 0x0D, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x82, 0x0D, 0x80, 0x52
    db 0x62, 0x01, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x3F, 0x04, 0x00, 0xB9
    db 0x3F, 0x08, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x82, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE8, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x20, 0x00, 0xF1
    db 0x2B, 0x0B, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x40, 0x39
    db 0x5F, 0x04, 0x00, 0x71
    db 0xA1, 0x0A, 0x00, 0x54
    db 0x36, 0x0C, 0x40, 0x79
    db 0xD6, 0xF6, 0x7E, 0xD3
    db 0xE8, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0xE2, 0x03, 0x16, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE1, 0x03, 0x01, 0x91
    db 0x37, 0x04, 0x40, 0xB9
    db 0xF7, 0x06, 0x00, 0x11
    db 0x38, 0x20, 0x40, 0x79
    db 0x18, 0x0F, 0x00, 0x11
    db 0x18, 0x37, 0x1E, 0x12
    db 0x36, 0x54, 0x40, 0x39
    db 0xD6, 0x72, 0x1D, 0x53
    db 0x18, 0x03, 0x16, 0x0B
    db 0x18, 0x63, 0x00, 0x11
    db 0x21, 0x00, 0x18, 0x8B
    db 0x38, 0x00, 0x40, 0xB9
    db 0x36, 0x20, 0x40, 0xB9
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x01, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x37, 0x04, 0x00, 0xB9
    db 0x38, 0x08, 0x00, 0xB9
    db 0x3F, 0x0C, 0x00, 0xB9
    db 0x82, 0x3E, 0x10, 0x53
    db 0x42, 0x00, 0x13, 0x2A
    db 0x22, 0x10, 0x00, 0xB9
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x14, 0x00, 0xB9
    db 0x36, 0x18, 0x00, 0xB9
    db 0x42, 0x00, 0x80, 0x52
    db 0x22, 0x1C, 0x00, 0xB9
    db 0xE2, 0xFF, 0x9F, 0x52
    db 0xE2, 0x1F, 0xA0, 0x72
    db 0x22, 0x20, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x82, 0x04, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0x52
    db 0x42, 0x00, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x37, 0x04, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE8, 0x19, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x04, 0x80, 0xD2
    db 0x03, 0x08, 0x80, 0xD2
    db 0x04, 0x00, 0x80, 0xD2
    db 0x05, 0x00, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x04, 0x00, 0xF1
    db 0xAB, 0x00, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x40, 0x39
    db 0x5F, 0x00, 0x00, 0x71
    db 0x40, 0x02, 0x00, 0x54
    db 0xE0, 0x03, 0x01, 0x91
    db 0x42, 0x00, 0x80, 0xD2
    db 0x02, 0x00, 0x00, 0xF9
    db 0x1F, 0x04, 0x00, 0xF9
    db 0x01, 0x00, 0x80, 0xD2
    db 0xA8, 0x0C, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x28, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x00, 0x00, 0x80, 0xD2
    db 0x21, 0x00, 0x80, 0xD2
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xF7, 0x63, 0x43, 0xA9
    db 0xFD, 0x7B, 0xC8, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
    db 0x28, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0x22, 0x04, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db "RuntimeError: cannot open display", 10, 0, 0

.bytes_arm_window_end:


emit_arm_iws:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_iws]
    mov rdx, .bytes_arm_iws_end - .bytes_arm_iws
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_iws:
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0x22, 0x04, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db "RuntimeError: invalid window size", 10, 0, 0
.bytes_arm_iws_end:


_stub_x86_window:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 65536

    mov r12, rdi             ; width
    mov r13, rsi             ; height

    ; Ignore SIGPIPE so failed socket writes return EPIPE.
    mov qword [rsp + 2080], 1
    mov qword [rsp + 2088], 0
    mov qword [rsp + 2096], 0
    mov qword [rsp + 2104], 0
    mov edi, 13
    lea rsi, [rsp + 2080]
    xor edx, edx
    mov r10d, 8
    mov eax, 13
    syscall

    ; --- TRY WAYLAND FIRST ---
    mov rax, 102             ; sys_getuid
    syscall
    mov r15, rax             ; r15 = uid

    mov rdx, 0
    mov rsi, 1
    mov rdi, 1
    mov rax, 41              ; sys_socket
    syscall

    test rax, rax
    js .try_x11

    mov r14, rax             ; r14 = wayland_sockfd

        mov word [rsp], 1        ; AF_UNIX = 1
    mov byte [rsp + 2], '/'
    mov byte [rsp + 3], 'r'
    mov byte [rsp + 4], 'u'
    mov byte [rsp + 5], 'n'
    mov byte [rsp + 6], '/'
    mov byte [rsp + 7], 'u'
    mov byte [rsp + 8], 's'
    mov byte [rsp + 9], 'e'
    mov byte [rsp + 10], 'r'
    mov byte [rsp + 11], '/'

    lea rbx, [rsp + 12]
    mov rax, r15             ; uid
    mov rdi, 10
    xor rcx, rcx
.win_uid_loop:
    xor rdx, rdx
    div rdi
    add dl, '0'
    mov [rbx + rcx], dl
    inc rcx
    test rax, rax
    jnz .win_uid_loop

    mov rsi, rcx
    dec rsi
    xor rdi, rdi
.win_rev_uid:
    cmp rdi, rsi
    jge .win_rev_done
    mov al, [rbx + rdi]
    mov dl, [rbx + rsi]
    mov [rbx + rdi], dl
    mov [rbx + rsi], al
    inc rdi
    dec rsi
    jmp .win_rev_uid
.win_rev_done:

    lea rbx, [rbx + rcx]
    mov byte [rbx], '/'
    mov byte [rbx + 1], 'w'
    mov byte [rbx + 2], 'a'
    mov byte [rbx + 3], 'y'
    mov byte [rbx + 4], 'l'
    mov byte [rbx + 5], 'a'
    mov byte [rbx + 6], 'n'
    mov byte [rbx + 7], 'd'
    mov byte [rbx + 8], '-'
    mov byte [rbx + 9], '0'
    mov byte [rbx + 10], 0

    mov rdx, 110
    mov rsi, rsp
    mov rdi, r14
    mov rax, 42              ; sys_connect
    syscall

    test rax, rax
    jns .wl_handshake

    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall

.try_x11:
    ; --- TRY X11 SECOND ---
    mov rdx, 0
    mov rsi, 1
    mov rdi, 1
    mov rax, 41
    syscall

    test rax, rax
    js .no_display

    mov r14, rax             ; r14 = x11_sockfd

        mov word [rsp], 1        ; AF_UNIX = 1
    mov byte [rsp + 2], '/'
    mov byte [rsp + 3], 't'
    mov byte [rsp + 4], 'm'
    mov byte [rsp + 5], 'p'
    mov byte [rsp + 6], '/'
    mov byte [rsp + 7], '.'
    mov byte [rsp + 8], 'X'
    mov byte [rsp + 9], '1'
    mov byte [rsp + 10], '1'
    mov byte [rsp + 11], '-'
    mov byte [rsp + 12], 'u'
    mov byte [rsp + 13], 'n'
    mov byte [rsp + 14], 'i'
    mov byte [rsp + 15], 'x'
    mov byte [rsp + 16], '/'
    mov byte [rsp + 17], 'X'
    mov byte [rsp + 18], '0'
    mov byte [rsp + 19], 0

    mov rdx, 110
    mov rsi, rsp
    mov rdi, r14
    mov rax, 42
    syscall

    test rax, rax
    js .close_no_display

    ; ---- X11 authentication: locate MIT-MAGIC-COOKIE-1 for display :0 ----
    ; Scratch map (frame is 64 KiB): cookie @3072 (flag @3068), path @3100,
    ; Xauthority file buffer @4096..36863 (also reused for the setup reply),
    ; environ buffer @40960..57343, built Xauthority path @57344.
    mov dword [rsp + 3068], 0
    mov byte [rsp + 3100], 47
    mov byte [rsp + 3101], 112
    mov byte [rsp + 3102], 114
    mov byte [rsp + 3103], 111
    mov byte [rsp + 3104], 99
    mov byte [rsp + 3105], 47
    mov byte [rsp + 3106], 115
    mov byte [rsp + 3107], 101
    mov byte [rsp + 3108], 108
    mov byte [rsp + 3109], 102
    mov byte [rsp + 3110], 47
    mov byte [rsp + 3111], 101
    mov byte [rsp + 3112], 110
    mov byte [rsp + 3113], 118
    mov byte [rsp + 3114], 105
    mov byte [rsp + 3115], 114
    mov byte [rsp + 3116], 111
    mov byte [rsp + 3117], 110
    mov byte [rsp + 3118], 0
    lea rdi, [rsp + 3100]
    xor esi, esi
    xor edx, edx
    mov eax, 2               ; sys_open("/proc/self/environ")
    syscall
    test rax, rax
    js .xa_done
    mov r15, rax
    xor r9d, r9d
.xa_env_rd:
    mov rdx, 16383
    sub rdx, r9
    jle .xa_env_eof
    lea rsi, [rsp + r9 + 40960]
    mov rdi, r15
    xor eax, eax             ; sys_read
    syscall
    test rax, rax
    jle .xa_env_eof
    add r9, rax
    jmp .xa_env_rd
.xa_env_eof:
    mov rdi, r15
    mov eax, 3               ; sys_close
    syscall
    lea rax, [rsp + r9 + 40960]
    mov byte [rax], 0
    mov byte [rax + 1], 0
    xor r10d, r10d           ; r10 = XAUTHORITY value
    xor r11d, r11d           ; r11 = HOME value
    lea rsi, [rsp + 40960]
    lea r8, [rsp + r9 + 40960]
.xa_scan:
    cmp rsi, r8
    jae .xa_scan_done
    cmp dword [rsi], 0x54554158        ; "XAUT"
    jne .xa_chk_home
    cmp dword [rsi + 4], 0x49524F48    ; "HORI"
    jne .xa_chk_home
    cmp word [rsi + 8], 0x5954         ; "TY"
    jne .xa_chk_home
    cmp byte [rsi + 10], '='
    jne .xa_chk_home
    lea r10, [rsi + 11]
    jmp .xa_next
.xa_chk_home:
    cmp dword [rsi], 0x454D4F48        ; "HOME"
    jne .xa_next
    cmp byte [rsi + 4], '='
    jne .xa_next
    lea r11, [rsi + 5]
.xa_next:
    cmp byte [rsi], 0
    je .xa_adv
    inc rsi
    jmp .xa_next
.xa_adv:
    inc rsi
    jmp .xa_scan
.xa_scan_done:
    lea rdi, [rsp + 57344]
    lea r9, [rsp + 57344 + 4000]     ; path length bound
    test r10, r10
    jnz .xa_cp_env_start
    test r11, r11
    jz .xa_done
    mov rsi, r11
.xa_cp_home:
    mov al, [rsi]
    test al, al
    jz .xa_home_sfx
    cmp rdi, r9
    jae .xa_done
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .xa_cp_home
.xa_home_sfx:
    mov byte [rdi + 0], 47
    mov byte [rdi + 1], 46
    mov byte [rdi + 2], 88
    mov byte [rdi + 3], 97
    mov byte [rdi + 4], 117
    mov byte [rdi + 5], 116
    mov byte [rdi + 6], 104
    mov byte [rdi + 7], 111
    mov byte [rdi + 8], 114
    mov byte [rdi + 9], 105
    mov byte [rdi + 10], 116
    mov byte [rdi + 11], 121
    mov byte [rdi + 12], 0
    jmp .xa_open
.xa_cp_env_start:
    mov rsi, r10
.xa_cp_env:
    mov al, [rsi]
    cmp rdi, r9
    jae .xa_done
    mov [rdi], al
    test al, al
    jz .xa_open
    inc rsi
    inc rdi
    jmp .xa_cp_env
.xa_open:
    lea rdi, [rsp + 57344]
    xor esi, esi
    xor edx, edx
    mov eax, 2               ; sys_open(Xauthority)
    syscall
    test rax, rax
    js .xa_done
    mov r15, rax
    xor r9d, r9d
.xa_file_rd:
    mov rdx, 32767
    sub rdx, r9
    jle .xa_file_eof
    lea rsi, [rsp + r9 + 4096]
    mov rdi, r15
    xor eax, eax
    syscall
    test rax, rax
    jle .xa_file_eof
    add r9, rax
    jmp .xa_file_rd
.xa_file_eof:
    mov rdi, r15
    mov eax, 3
    syscall
    lea rsi, [rsp + 4096]
    lea r8, [rsi + r9]
.xa_ent:
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx r10d, word [rsi]   ; family (big-endian)
    rol r10w, 8
    add rsi, 2
    ; address
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx eax, word [rsi]
    rol ax, 8
    add rsi, 2
    lea rdx, [rsi + rax]
    cmp rdx, r8
    ja .xa_done
    mov rsi, rdx
    ; display number
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx ecx, word [rsi]
    rol cx, 8
    add rsi, 2
    lea rdx, [rsi + rcx]
    cmp rdx, r8
    ja .xa_done
    mov rbx, rsi             ; number ptr
    mov rsi, rdx
    ; auth name
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx r11d, word [rsi]
    rol r11w, 8
    add rsi, 2
    lea rdx, [rsi + r11]
    cmp rdx, r8
    ja .xa_done
    mov r9, rsi              ; name ptr
    mov rsi, rdx
    ; auth data
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx edx, word [rsi]
    rol dx, 8
    add rsi, 2
    lea rax, [rsi + rdx]
    cmp rax, r8
    ja .xa_done
    ; rsi = data ptr, rdx = data len, rax = next entry
    cmp r10d, 256            ; FamilyLocal
    je .xa_fam_ok
    cmp r10d, 0xFFFF         ; FamilyWild
    jne .xa_skip
.xa_fam_ok:
    cmp rdx, 16
    jne .xa_skip
    cmp r11d, 18
    jne .xa_skip
    test rcx, rcx
    jz .xa_num_ok
    cmp rcx, 1
    jne .xa_skip
    cmp byte [rbx], '0'
    jne .xa_skip
.xa_num_ok:
    mov rdi, 0x4947414d2d54494d
    cmp [r9], rdi
    jne .xa_skip
    mov rdi, 0x45494b4f4f432d43
    cmp [r9 + 8], rdi
    jne .xa_skip
    cmp word [r9 + 16], 0x312D         ; "-1"
    jne .xa_skip
    mov rdi, [rsi]
    mov [rsp + 3072], rdi
    mov rdi, [rsi + 8]
    mov [rsp + 3080], rdi
    mov dword [rsp + 3068], 1
    jmp .xa_done
.xa_skip:
    mov rsi, rax
    jmp .xa_ent

.xa_done:
    ; ---- connection setup request (with cookie when one was found) ----
    mov dword [rsp], 0x000B006C
    mov dword [rsp + 4], 0
    mov dword [rsp + 8], 0
    mov edx, 12
    cmp dword [rsp + 3068], 0
    je .x_send_setup
    mov word [rsp + 6], 18
    mov word [rsp + 8], 16
    mov rax, 0x4947414d2d54494d
    mov [rsp + 12], rax
    mov rax, 0x45494b4f4f432d43
    mov [rsp + 20], rax
    mov dword [rsp + 28], 0x0000312D   ; "-1" + 2 pad bytes
    mov rax, [rsp + 3072]
    mov [rsp + 32], rax
    mov rax, [rsp + 3080]
    mov [rsp + 40], rax
    mov edx, 48
.x_send_setup:
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all
    test rax, rax
    js .close_no_display

    ; ---- setup reply: 8-byte header, then additional-length * 4 bytes ----
    lea rsi, [rsp + 3200]
    mov edx, 8
    mov rdi, r14
    call .x11_read_all
    test rax, rax
    js .close_no_display
    cmp byte [rsp + 3200], 1           ; status == Success
    jne .close_no_display
    movzx r15d, word [rsp + 3206]
    shl r15d, 2                        ; r15 = reply body length
    cmp r15d, 32768
    ja .close_no_display
    lea rsi, [rsp + 4096]
    mov edx, r15d
    mov rdi, r14
    call .x11_read_all
    test rax, rax
    js .close_no_display

    ; Body layout: +4 resource-id-base, +16 vendor length, +21 number of
    ; formats, fixed part is 32 bytes, then vendor (padded), formats (8 each),
    ; then the first SCREEN.
    mov ebx, dword [rsp + 4096 + 4]
    inc ebx                            ; window id = resource_id_base + 1
    movzx ecx, word [rsp + 4096 + 16]
    add ecx, 3
    and ecx, -4
    movzx eax, byte [rsp + 4096 + 21]
    shl eax, 3
    add ecx, eax
    add ecx, 32                        ; offset of SCREEN 0 in the body
    lea eax, [rcx + 36]
    cmp eax, r15d
    ja .close_no_display
    lea rsi, [rsp + rcx + 4096]
    mov r8d, dword [rsi]               ; root window
    mov r9d, dword [rsi + 32]          ; root visual

    mov dword [rsp], 0x00090001        ; CreateWindow, 9 words
    mov dword [rsp + 4], ebx
    mov dword [rsp + 8], r8d
    mov dword [rsp + 12], 0
    mov eax, r13d
    shl eax, 16
    or eax, r12d
    mov dword [rsp + 16], eax
    mov dword [rsp + 20], 1
    mov dword [rsp + 24], r9d
    mov dword [rsp + 28], 2
    mov dword [rsp + 32], 0x00FFFFFF
    mov edx, 36
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all

    mov dword [rsp], 0x00020008        ; MapWindow
    mov dword [rsp + 4], ebx
    mov edx, 8
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all

    ; give the server up to 150 ms to report a protocol error
    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov esi, 1
    mov edx, 150
    mov eax, 7               ; sys_poll
    syscall

    xor r9, r9
    xor r8, r8
    mov r10, 0x40            ; MSG_DONTWAIT
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 45              ; sys_recvfrom
    syscall
    cmp rax, 1
    jl .win_do_sleep
    cmp byte [rsp], 0        ; 0 == X protocol error
    je .close_no_display
    jmp .win_do_sleep

; rdi = fd, rsi = buffer, rdx = length; rax = 0 on success, -1 on failure
.x11_write_all:
    test rdx, rdx
    jz .xwa_ok
    mov eax, 1
    syscall
    test rax, rax
    jle .xwa_fail
    add rsi, rax
    sub rdx, rax
    jmp .x11_write_all
.xwa_ok:
    xor eax, eax
    ret
.xwa_fail:
    mov rax, -1
    ret

.x11_read_all:
    test rdx, rdx
    jz .xra_ok
    xor eax, eax
    syscall
    test rax, rax
    jle .xra_fail
    add rsi, rax
    sub rdx, rax
    jmp .x11_read_all
.xra_ok:
    xor eax, eax
    ret
.xra_fail:
    mov rax, -1
    ret

.wl_handshake:
    ; STEP 1: Send wl_display.get_registry (Obj 1, Opcode 1, new_id = 2)
    mov dword [rsp], 1       ; Obj ID 1
    mov dword [rsp + 4], 0x000C0001 ; Req len 12, Opcode 1
    mov dword [rsp + 8], 2   ; Registry ID 2
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1               ; sys_write
    syscall

    ; libwayland requires client object ids to be allocated without gaps.
    ; Ids 1 (display) and 2 (registry) are taken, and the binds below start
    ; at 4, so allocate id 3 with a harmless wl_display.sync (wl_callback).
    mov dword [rsp], 1       ; Obj ID 1 (wl_display)
    mov dword [rsp + 4], 0x000C0000 ; len 12, opcode 0 (sync)
    mov dword [rsp + 8], 3   ; new_id = 3 (wl_callback)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1               ; sys_write
    syscall

    xor r12d, r12d
    xor r13d, r13d
    xor r15d, r15d
    mov dword [rsp + 2012], 64 ; Max message count bound = 64
    mov dword [rsp + 2024], 0
    mov dword [rsp + 2028], 0
    mov dword [rsp + 2032], 0
    mov dword [rsp + 2036], 0
    mov dword [rsp + 2040], 0
    mov dword [rsp + 2044], 0 ; optional decoration global
    ; CSD state slots (4000+): seat global, deco mgr id, pointer id, pointer x/y,
    ; seat caps, next free object id, buffer/window geometry.
    mov dword [rsp + 4000], 0
    mov dword [rsp + 4004], 0
    mov dword [rsp + 4008], 0
    mov dword [rsp + 4012], -1
    mov dword [rsp + 4016], -1
    mov dword [rsp + 4020], 0
    mov dword [rsp + 4024], 12
    mov qword [rsp + 2048], 0
    mov qword [rsp + 2056], 0

.wl_read_globals_loop:
    dec dword [rsp + 2012]
    jz .wl_globals_done

    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7               ; sys_poll
    syscall
    cmp rax, 0
    jle .wl_globals_done

    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, 8
    jl .wl_globals_done

    mov ebx, dword [rsp]     ; sender obj id
    mov ecx, dword [rsp + 4] ; (len << 16) | opcode
    mov r10d, ecx
    shr r10d, 16             ; total msg length
    and ecx, 0xFFFF          ; opcode
    inc dword [rsp + 2024]
    mov dword [rsp + 2028], ebx
    mov dword [rsp + 2032], ecx

    sub r10d, 8
    js .wl_globals_done
    mov rdx, r10
    lea rsi, [rsp + 512]
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, r10
    jl .wl_globals_done
    mov ecx, dword [rsp + 2032] ; Restore opcode after syscall

    mov eax, r10d
    add eax, 8
    mov dword [rsp + 2040], eax
    mov rax, qword [rsp + 512]
    mov qword [rsp + 2048], rax
    mov rax, qword [rsp + 520]
    mov qword [rsp + 2056], rax

    cmp ebx, 3
    jne .wl_check_registry_sender
    cmp ecx, 0
    jne .check_globals_done
    cmp dword [rsp + 2040], 12
    jne .check_globals_done
    mov dword [rsp + 2036], 1
    jmp .check_globals_done

.wl_check_registry_sender:
    cmp ebx, 1
    jne .chk_reg_evt
    cmp ecx, 0
    je .err_display_error

.chk_reg_evt:
    cmp ebx, 2
    jne .check_globals_done
    cmp ecx, 0
    jne .check_globals_done

    mov eax, dword [rsp + 512] ; global name
    mov r8d, dword [rsp + 516] ; interface string length
    lea r9, [rsp + 520]        ; interface string pointer

    ; wl_compositor len is 14
    cmp r8d, 14
    jne .chk_shm
    cmp dword [r9], 0x635F6C77 ; "wl_c"
    jne .chk_shm
    cmp dword [r9 + 4], 0x6F706D6F ; "ompo"
    jne .chk_shm
    cmp dword [r9 + 8], 0x6F746973 ; "sito"
    jne .chk_shm
    cmp word [r9 + 12], 0x0072     ; r_nul
    jne .chk_shm
    mov r12d, eax               ; compositor_id = name
    jmp .check_globals_done

.chk_shm:
    ; wl_shm len is 7
    cmp r8d, 7
    jne .chk_xdg
    cmp dword [r9], 0x735F6C77 ; "wl_s"
    jne .chk_xdg
    cmp dword [r9 + 3], 0x006D6873 ; shm_nul
    jne .chk_xdg
    mov r13d, eax               ; shm_id = name
    jmp .check_globals_done

.chk_xdg:
    ; xdg_wm_base len is 12
    cmp r8d, 12
    jne .chk_decoration
    cmp dword [r9], 0x5F676478 ; "xdg_"
    jne .chk_decoration
    cmp dword [r9 + 4], 0x625F6D77 ; "wm_b"
    jne .chk_decoration
    cmp dword [r9 + 8], 0x00657361 ; ase_nul
    jne .chk_decoration
    mov r15d, eax               ; xdg_wm_base_id = name
    jmp .check_globals_done

.chk_decoration:
    ; Optional zxdg_decoration_manager_v1 (string length 27 incl. NUL).
    cmp r8d, 27
    jne .chk_seat
    cmp dword [r9], 0x6764787A ; "zxdg"
    jne .check_globals_done
    cmp dword [r9 + 4], 0x6365645F ; "_dec"
    jne .check_globals_done
    cmp dword [r9 + 8], 0x7461726F ; "orat"
    jne .check_globals_done
    cmp dword [r9 + 12], 0x5F6E6F69 ; "ion_"
    jne .check_globals_done
    cmp dword [r9 + 16], 0x616E616D ; "mana"
    jne .check_globals_done
    cmp dword [r9 + 20], 0x5F726567 ; "ger_"
    jne .check_globals_done
    cmp word [r9 + 24], 0x3176 ; "v1"
    jne .check_globals_done
    mov dword [rsp + 2044], eax ; save optional global name
    jmp .check_globals_done

.chk_seat:
    ; Optional wl_seat (string length 8 incl. NUL); first seat wins.
    cmp r8d, 8
    jne .check_globals_done
    cmp dword [r9], 0x735F6C77     ; "wl_s"
    jne .check_globals_done
    cmp dword [r9 + 4], 0x00746165 ; "eat\0"
    jne .check_globals_done
    cmp dword [rsp + 4000], 0
    jne .check_globals_done
    mov dword [rsp + 4000], eax    ; seat global name

.check_globals_done:
    test r12d, r12d
    jz .wl_read_globals_loop
    test r13d, r13d
    jz .wl_read_globals_loop
    test r15d, r15d
    jz .wl_read_globals_loop
    cmp dword [rsp + 2036], 1
    jne .wl_read_globals_loop

.wl_globals_done:
    cmp dword [rsp + 2036], 1
    jne .err_missing_global
    test r12d, r12d
    jz .err_missing_global
    test r13d, r13d
    jz .err_missing_global
    test r15d, r15d
    jz .err_missing_global
    jmp .wl_bind_globals

.err_missing_global:
    jmp .close_no_display

.err_display_error:
    jmp .close_no_display

.err_no_configure:
    jmp .close_no_display

.wl_bind_globals:
    ; STEP 2: Send BIND requests
    ; 1) bind wl_compositor (obj 4) - str len 14, padded to 16
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00280000 ; len 40, opcode 0
    mov dword [rsp + 8], r12d; global name
    mov dword [rsp + 12], 14 ; str len 14
    mov dword [rsp + 16], 0x635F6C77 ; "wl_c"
    mov dword [rsp + 20], 0x6F706D6F ; "ompo"
    mov dword [rsp + 24], 0x6F746973 ; "sito"
    mov dword [rsp + 28], 0x00000072 ; "r"
    mov dword [rsp + 32], 1  ; version 1
    mov dword [rsp + 36], 4  ; new_id = 4 (wl_compositor)
    mov rdx, 40
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; 2) bind wl_shm (obj 5) - str len 7, padded to 8
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00200000 ; len 32, opcode 0
    mov dword [rsp + 8], r13d; global name
    mov dword [rsp + 12], 7  ; str len 7
    mov dword [rsp + 16], 0x735F6C77 ; "wl_s"
    mov dword [rsp + 20], 0x00006D68 ; "hm"
    mov dword [rsp + 24], 1  ; version 1
    mov dword [rsp + 28], 5  ; new_id = 5 (wl_shm)
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; 3) bind xdg_wm_base (obj 6) - str len 12, padded to 12
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00240000 ; len 36, opcode 0
    mov dword [rsp + 8], r15d ; global name
    mov dword [rsp + 12], 12 ; str len 12
    mov dword [rsp + 16], 0x5F676478 ; "xdg_"
    mov dword [rsp + 20], 0x625F6D77 ; "wm_b"
    mov dword [rsp + 24], 0x00657361 ; "ase"
    mov dword [rsp + 28], 1  ; version 1
    mov dword [rsp + 32], 6  ; new_id = 6 (xdg_wm_base)
    mov rdx, 36
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 3: Create Surface & XDG Objects
    mov dword [rsp], 4
    mov dword [rsp + 4], 0x000C0000 ; len 12, opcode 0
    mov dword [rsp + 8], 7          ; new_id = 7 (wl_surface)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    mov dword [rsp], 6
    mov dword [rsp + 4], 0x00100002 ; len 16, opcode 2
    mov dword [rsp + 8], 8          ; new_id = 8 (xdg_surface)
    mov dword [rsp + 12], 7         ; surface = 7
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    mov dword [rsp], 8
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 9          ; new_id = 9 (xdg_toplevel)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Set a descriptive Wayland title: "CAP Window".
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00180002 ; len 24, xdg_toplevel.set_title
    mov dword [rsp + 8], 11         ; "CAP Window" plus NUL
    mov dword [rsp + 12], 0x20504143 ; "CAP "
    mov dword [rsp + 16], 0x646E6957 ; "Wind"
    mov dword [rsp + 20], 0x0000776F ; "ow" plus padding
    mov rdx, 24
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; set_app_id on object 9 (opcode 3, "cap\0")
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00100003 ; len 16, opcode 3
    mov dword [rsp + 8], 4          ; str len 4 (including NUL)
    mov dword [rsp + 12], 0x00706163; "cap\0"
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Smallest usable window (xdg_toplevel.set_min_size = opcode 8).
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00100008 ; len 16, opcode 8
    mov dword [rsp + 8], 160
    mov dword [rsp + 12], 80
    mov rdx, 16
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 4: Create Shared Memory Framebuffer
    mov rsi, 0
    mov byte [rsp + 200], 'c'
    mov byte [rsp + 201], 'a'
    mov byte [rsp + 202], 'p'
    mov byte [rsp + 203], '_'
    mov byte [rsp + 204], 's'
    mov byte [rsp + 205], 'h'
    mov byte [rsp + 206], 'm'
    mov byte [rsp + 207], 0
    lea rdi, [rsp + 200]
    mov rax, 319             ; sys_memfd_create
    syscall
    test rax, rax
    jns .got_shm_fd

    mov rdx, 0600o
    mov rsi, 0x202           ; O_RDWR | O_CREAT | O_TRUNC
    mov byte [rsp + 200], '/'
    mov byte [rsp + 201], 't'
    mov byte [rsp + 202], 'm'
    mov byte [rsp + 203], 'p'
    mov byte [rsp + 204], '/'
    mov byte [rsp + 205], 'c'
    mov byte [rsp + 206], 'a'
    mov byte [rsp + 207], 'p'
    mov byte [rsp + 208], 0
    lea rdi, [rsp + 200]
    mov rax, 2               ; sys_open
    syscall
    test rax, rax
    js .try_x11

.got_shm_fd:
    mov r15, rax             ; r15 = shm_fd

    mov rsi, 33177600
    mov rdi, r15
    mov rax, 77              ; sys_ftruncate
    syscall

    mov r9, 0                ; offset = 0
    mov r8, r15              ; fd
    mov r10, 1               ; MAP_SHARED
    mov rdx, 3               ; PROT_READ | PROT_WRITE
    mov rsi, 33177600          ; len
    mov rdi, 0               ; addr = NULL
    mov rax, 9               ; sys_mmap
    syscall
    test rax, rax
    js .try_x11
    mov rbx, rax             ; rbx = framebuffer ptr

    ; Geometry/state for the resizable client-side window.
    mov qword [rsp + 4088], rbx     ; framebuffer base
    mov dword [rsp + 4036], 0       ; redraw return selector: 0 = initial
    mov dword [rsp + 4040], 400     ; current width
    mov dword [rsp + 4044], 200     ; current height
    mov dword [rsp + 4052], 400     ; remembered floating width
    mov dword [rsp + 4056], 200     ; remembered floating height
    mov dword [rsp + 4048], 0       ; maximised/fullscreen flag
    mov dword [rsp + 4060], 0       ; pending configure width
    mov dword [rsp + 4064], 0       ; pending configure height
    mov dword [rsp + 4068], 11      ; current wl_buffer id
    mov dword [rsp + 4072], 0       ; buffer to destroy after commit
    mov dword [rsp + 4076], 0       ; last title-bar click time (double click)
    jmp .redraw
.redraw_ret_init:

    ; STEP 5: Send wl_shm.create_pool with SCM_RIGHTS
    mov dword [rsp], 5       ; obj 5
    mov dword [rsp + 4], 0x00100000 ; len 16, opcode 0
    mov dword [rsp + 8], 10  ; new_id = 10 (wl_shm_pool)
    mov dword [rsp + 12], 33177600 ; size

    lea rax, [rsp]
    mov qword [rsp + 32], rax; iov_base
    mov qword [rsp + 40], 16 ; iov_len

    mov qword [rsp + 64], 20 ; CMSG_LEN(sizeof(int))
    mov dword [rsp + 72], 1  ; SOL_SOCKET = 1
    mov dword [rsp + 76], 1  ; SCM_RIGHTS = 1
    mov eax, r15d
    mov dword [rsp + 80], eax; fd

    ; Linux x86-64 struct msghdr, placed at an aligned address.
    mov qword [rsp + 160], 0 ; msg_name = NULL
    mov dword [rsp + 168], 0 ; msg_namelen = 0
    lea rax, [rsp + 32]
    mov qword [rsp + 176], rax ; msg_iov
    mov qword [rsp + 184], 1 ; msg_iovlen = 1
    lea rax, [rsp + 64]
    mov qword [rsp + 192], rax ; msg_control
    mov qword [rsp + 200], 24 ; msg_controllen = 24
    mov dword [rsp + 208], 0 ; msg_flags = 0

    mov rdx, 0
    lea rsi, [rsp + 160]
    mov rdi, r14
    mov rax, 46              ; sys_sendmsg
    syscall

    mov rdi, r15
    mov rax, 3               ; sys_close
    syscall

    ; STEP 6: Create Buffer, Attach, Commit
    mov dword [rsp], 10      ; obj 10
    mov dword [rsp + 4], 0x00200000 ; len 32, opcode 0
    mov dword [rsp + 8], 11  ; new_id = 11 (wl_buffer)
    mov dword [rsp + 12], 0  ; offset = 0
    mov eax, dword [rsp + 4040]
    mov dword [rsp + 16], eax ; width
    mov eax, dword [rsp + 4044]
    mov dword [rsp + 20], eax ; height
    mov eax, dword [rsp + 4040]
    shl eax, 2
    mov dword [rsp + 24], eax ; stride
    mov dword [rsp + 28], 0  ; format = 0
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; wl_seat (object 12) for the client-side title bar. Ids stay gap-free:
    ; seat = 12, decoration manager/decoration, then pointer and buffers from
    ; the running counter in [rsp + 4024].
    mov eax, dword [rsp + 4000]
    test eax, eax
    jz .cap_no_seat
    mov dword [rsp], 2
    mov dword [rsp + 4], 0x00200000 ; len 32, wl_registry.bind
    mov dword [rsp + 8], eax
    mov dword [rsp + 12], 8
    mov dword [rsp + 16], 0x735F6C77 ; "wl_s"
    mov dword [rsp + 20], 0x00746165 ; "eat\0"
    mov dword [rsp + 24], 1
    mov dword [rsp + 28], 12         ; new_id = 12 (wl_seat)
    mov rdx, 32
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall
.cap_no_seat:
    ; Optional decoration manager. We draw our own title bar, so ask for
    ; client-side mode (1) instead of server-side (2), which double-drew.
    mov eax, dword [rsp + 2044]
    test eax, eax
    jz .cap_no_server_decorations

    mov r8d, 12
    cmp dword [rsp + 4000], 0
    je .cap_deco_ids
    mov r8d, 13
.cap_deco_ids:
    lea r9d, [r8 + 1]

    mov dword [rsp], 2
    mov dword [rsp + 4], 0x00340000 ; len 52, wl_registry.bind
    mov dword [rsp + 8], eax
    mov dword [rsp + 12], 27
    mov dword [rsp + 16], 0x6764787A ; "zxdg"
    mov dword [rsp + 20], 0x6365645F ; "_dec"
    mov dword [rsp + 24], 0x7461726F ; "orat"
    mov dword [rsp + 28], 0x5F6E6F69 ; "ion_"
    mov dword [rsp + 32], 0x616E616D ; "mana"
    mov dword [rsp + 36], 0x5F726567 ; "ger_"
    mov dword [rsp + 40], 0x00003176 ; "v1"
    mov dword [rsp + 44], 1
    mov dword [rsp + 48], r8d
    mov rdx, 52
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_decoration_manager_v1.get_toplevel_decoration(new_id, toplevel=9)
    mov dword [rsp], r8d
    mov dword [rsp + 4], 0x00100001 ; len 16, opcode 1
    mov dword [rsp + 8], r9d
    mov dword [rsp + 12], 9
    mov rdx, 16
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_toplevel_decoration_v1.set_mode(client-side = 1)
    mov dword [rsp], r9d
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 1
    mov rdx, 12
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

.cap_no_server_decorations:
    ; Next free client object id = 12 + seat + 2 * decoration objects.
    mov eax, 12
    cmp dword [rsp + 4000], 0
    je .cap_id_noseat
    inc eax
.cap_id_noseat:
    cmp dword [rsp + 2044], 0
    je .cap_id_nodeco
    add eax, 2
.cap_id_nodeco:
    mov dword [rsp + 4024], eax
    ; Initial xdg_surface commit: no buffer attached yet.
    mov dword [rsp], 7
    mov dword [rsp + 4], 0x00080006 ; len 8, wl_surface.commit
    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 7: Read Events until xdg_surface.configure (max 64 events bound)
    mov dword [rsp + 2012], 64

.wl_event_loop:
    dec dword [rsp + 2012]
    jz .err_no_configure

    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7               ; sys_poll
    syscall
    cmp rax, 0
    jle .err_no_configure

    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, 8
    jl .err_no_configure

    mov ebx, dword [rsp]     ; sender obj id
    mov ecx, dword [rsp + 4] ; (len << 16) | opcode
    mov r10d, ecx
    shr r10d, 16             ; total msg length
    and ecx, 0xFFFF          ; opcode
    mov dword [rsp + 2032], ecx ; Preserve opcode across syscall

    sub r10d, 8
    js .err_no_configure
    mov rdx, r10
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, r10
    jl .err_no_configure
    mov ecx, dword [rsp + 2032] ; Restore opcode after syscall

    cmp ebx, 1
    jne .chk_wm_base_ping
    cmp ecx, 0
    je .err_display_error

.chk_wm_base_ping:
    cmp ebx, 6
    jne .chk_xdg_surf_evt
    cmp ecx, 0
    jne .chk_xdg_surf_evt

    mov eax, dword [rsp]     ; ping serial
    mov dword [rsp + 32], 6  ; obj 6
    mov dword [rsp + 36], 0x000C0003 ; len 12, opcode 3
    mov dword [rsp + 40], eax; serial
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_event_loop

.chk_xdg_surf_evt:
    cmp ebx, 8
    jne .chk_seat_evt
    cmp ecx, 0
    jne .wl_event_loop

    mov eax, dword [rsp]     ; configure serial

    mov dword [rsp + 32], 8  ; obj 8
    mov dword [rsp + 36], 0x000C0004 ; len 12, opcode 4
    mov dword [rsp + 40], eax; serial
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall

    jmp .wl_apply_cfg

.chk_seat_evt:
    cmp ebx, 9
    jne .chk_seat_evt2
    cmp ecx, 0
    jne .wl_event_loop
    ; xdg_toplevel.configure: width, height, states[]. Remember them for the
    ; next xdg_surface.configure and note whether we are maximised/fullscreen.
    mov eax, dword [rsp]
    mov dword [rsp + 4060], eax
    mov eax, dword [rsp + 4]
    mov dword [rsp + 4064], eax
    mov ecx, dword [rsp + 8]
    shr ecx, 2
    cmp ecx, 16
    jle .tl7_n
    mov ecx, 16
.tl7_n:
    xor edx, edx
    lea rsi, [rsp + 12]
.tl7_loop:
    test ecx, ecx
    jz .tl7_done
    mov eax, dword [rsi]
    cmp eax, 1                       ; maximized
    je .tl7_max
    cmp eax, 2                       ; fullscreen
    jne .tl7_next
.tl7_max:
    mov edx, 1
.tl7_next:
    add rsi, 4
    dec ecx
    jmp .tl7_loop
.tl7_done:
    mov dword [rsp + 4048], edx
    jmp .wl_event_loop

.chk_seat_evt2:
    ; wl_seat.capabilities can arrive before the first configure; keep it.
    cmp ebx, 12
    jne .wl_event_loop
    cmp dword [rsp + 4000], 0
    je .wl_event_loop
    cmp ecx, 0
    jne .wl_event_loop
    mov eax, dword [rsp]
    mov dword [rsp + 4020], eax
    jmp .wl_event_loop

.wl_keep_open:
    ; Keep the Wayland window alive and process compositor events.
    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7
    syscall
    cmp rax, 0
    je .wl_keep_open
    jl .wl_close_now

    ; Read the eight-byte Wayland message header.
    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    xor eax, eax
    syscall
    cmp rax, 8
    jne .wl_close_now

    mov eax, dword [rsp]
    mov dword [rsp + 2040], eax ; Preserve sender object ID
    mov eax, dword [rsp + 4]
    mov ecx, eax
    and ecx, 0xFFFF
    mov dword [rsp + 2032], ecx ; Preserve opcode
    shr eax, 16
    sub eax, 8
    js .wl_close_now
    mov dword [rsp + 2044], eax ; Payload length

    ; Read the payload, if any.
    mov edx, eax
    mov rsi, rsp
    mov rdi, r14
    xor eax, eax
    syscall
    cmp eax, dword [rsp + 2044]
    jne .wl_close_now

    ; xdg_wm_base.ping: reply with pong using the same serial.
    cmp dword [rsp + 2040], 6
    jne .wl_check_close
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 4
    jne .wl_keep_open

    mov eax, dword [rsp]
    mov dword [rsp + 32], 6
    mov dword [rsp + 36], 0x000C0003
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov eax, 1
    syscall
    jmp .wl_keep_open

.wl_check_close:
    cmp dword [rsp + 2040], 8
    jne .wl_chk9
    cmp dword [rsp + 2032], 0        ; xdg_surface.configure
    jne .wl_keep_open
    mov eax, dword [rsp]
    mov dword [rsp + 32], 8
    mov dword [rsp + 36], 0x000C0004 ; len 12, xdg_surface.ack_configure
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_apply_cfg

.wl_chk9:
    cmp dword [rsp + 2040], 9
    jne .wl_check_seat
    cmp dword [rsp + 2032], 0
    jne .wl_chk_close_evt
    ; xdg_toplevel.configure: width, height, states[]. Remember them for the
    ; next xdg_surface.configure and note whether we are maximised/fullscreen.
    mov eax, dword [rsp]
    mov dword [rsp + 4060], eax
    mov eax, dword [rsp + 4]
    mov dword [rsp + 4064], eax
    mov ecx, dword [rsp + 8]
    shr ecx, 2
    cmp ecx, 16
    jle .tlk_n
    mov ecx, 16
.tlk_n:
    xor edx, edx
    lea rsi, [rsp + 12]
.tlk_loop:
    test ecx, ecx
    jz .tlk_done
    mov eax, dword [rsi]
    cmp eax, 1                       ; maximized
    je .tlk_max
    cmp eax, 2                       ; fullscreen
    jne .tlk_next
.tlk_max:
    mov edx, 1
.tlk_next:
    add rsi, 4
    dec ecx
    jmp .tlk_loop
.tlk_done:
    mov dword [rsp + 4048], edx
    jmp .wl_keep_open

.wl_chk_close_evt:
    ; xdg_toplevel.close is opcode 1 (opcode 0 is configure).
    cmp dword [rsp + 2032], 1
    jne .wl_keep_open
    cmp dword [rsp + 2044], 0
    jne .wl_keep_open

.wl_close_now:
    jmp .win_close_cleanup

.wl_check_seat:
    ; wl_seat.capabilities (object 12, opcode 0): create the pointer once.
    mov eax, dword [rsp + 2040]
    cmp eax, 12
    jne .wl_check_ptr
    cmp dword [rsp + 4000], 0
    je .wl_keep_open
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 4
    jl .wl_keep_open
    mov eax, dword [rsp]
    mov dword [rsp + 4020], eax

.wl_ptr_try:
    cmp dword [rsp + 4008], 0
    jne .wl_keep_open
    test dword [rsp + 4020], 1       ; WL_SEAT_CAPABILITY_POINTER
    jz .wl_keep_open
    mov eax, dword [rsp + 4024]      ; take the next free object id
    inc dword [rsp + 4024]
    mov dword [rsp + 4008], eax
    mov dword [rsp + 32], 12
    mov dword [rsp + 36], 0x000C0000 ; len 12, wl_seat.get_pointer
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_check_ptr:
    ; eax = sender object id
    mov ecx, dword [rsp + 4008]
    test ecx, ecx
    jz .wl_keep_open
    cmp eax, ecx
    jne .wl_keep_open
    mov ecx, dword [rsp + 2032]
    cmp ecx, 0
    je .wl_ptr_enter
    cmp ecx, 2
    je .wl_ptr_motion
    cmp ecx, 3
    je .wl_ptr_button
    jmp .wl_keep_open

.wl_ptr_enter:                       ; serial, surface, x, y (24.8 fixed)
    mov eax, dword [rsp + 8]
    sar eax, 8
    mov dword [rsp + 4012], eax
    mov eax, dword [rsp + 12]
    sar eax, 8
    mov dword [rsp + 4016], eax
    jmp .wl_keep_open

.wl_ptr_motion:                      ; time, x, y (24.8 fixed)
    mov eax, dword [rsp + 4]
    sar eax, 8
    mov dword [rsp + 4012], eax
    mov eax, dword [rsp + 8]
    sar eax, 8
    mov dword [rsp + 4016], eax
    jmp .wl_keep_open

.wl_ptr_button:                      ; serial, time, button, state
    cmp dword [rsp + 12], 1          ; pressed only
    jne .wl_keep_open
    mov eax, dword [rsp + 8]
    cmp eax, 0x110                   ; BTN_LEFT
    je .wl_btn_left
    cmp eax, 0x111                   ; BTN_RIGHT
    je .wl_btn_right
    jmp .wl_keep_open

.wl_btn_left:
    cmp dword [rsp + 4048], 0        ; maximised: no edge resizing
    jne .wl_no_edges
    ; 6 px border: build xdg_toplevel.resize edge mask (1 T, 2 B, 4 L, 8 R).
    xor ecx, ecx
    mov eax, dword [rsp + 4012]
    cmp eax, 6
    jge .wl_e1
    or ecx, 4
.wl_e1:
    mov edx, dword [rsp + 4040]
    sub edx, 6
    cmp eax, edx
    jl .wl_e2
    or ecx, 8
.wl_e2:
    mov eax, dword [rsp + 4016]
    cmp eax, 6
    jge .wl_e3
    or ecx, 1
.wl_e3:
    mov edx, dword [rsp + 4044]
    sub edx, 6
    cmp eax, edx
    jl .wl_e4
    or ecx, 2
.wl_e4:
    test ecx, ecx
    jz .wl_no_edges
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00140006 ; len 20, xdg_toplevel.resize
    mov dword [rsp + 40], 12         ; seat
    mov dword [rsp + 44], eax
    mov dword [rsp + 48], ecx
    mov rdx, 20
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_no_edges:
    mov eax, dword [rsp + 4016]      ; y: only the 24 px title bar counts
    cmp eax, 24
    jae .wl_keep_open
    mov edx, dword [rsp + 4012]
    mov ecx, dword [rsp + 4040]
    sub ecx, edx                     ; distance from the right edge
    cmp ecx, 54
    jg .wl_do_move                   ; bare title bar
    cmp ecx, 38
    jg .win_close_cleanup            ; red: close
    cmp ecx, 22
    jg .wl_do_minimize               ; yellow: minimise
    cmp ecx, 6
    jg .wl_do_maxtoggle              ; green: maximise / restore

.wl_do_move:
    mov eax, dword [rsp + 4]         ; press time (ms): double click?
    mov edx, eax
    sub edx, dword [rsp + 4076]
    cmp dword [rsp + 4076], 0
    je .wl_dc_first
    cmp edx, 350
    ja .wl_dc_first
    mov dword [rsp + 4076], 0
    jmp .wl_do_maxtoggle
.wl_dc_first:
    mov dword [rsp + 4076], eax
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00100005 ; len 16, xdg_toplevel.move
    mov dword [rsp + 40], 12         ; seat
    mov dword [rsp + 44], eax
    mov rdx, 16
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_do_maxtoggle:
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00080009 ; len 8, xdg_toplevel.set_maximized
    cmp dword [rsp + 4048], 0
    je .wl_mt_send
    mov dword [rsp + 36], 0x0008000A ; unset_maximized
.wl_mt_send:
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_do_minimize:
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x0008000D ; len 8, xdg_toplevel.set_minimized
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_btn_right:
    mov eax, dword [rsp + 4016]
    cmp eax, 24
    jae .wl_keep_open
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00180004 ; len 24, xdg_toplevel.show_window_menu
    mov dword [rsp + 40], 12
    mov dword [rsp + 44], eax
    mov eax, dword [rsp + 4012]
    mov dword [rsp + 48], eax
    mov eax, dword [rsp + 4016]
    mov dword [rsp + 52], eax
    mov rdx, 24
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_apply_cfg:
    ; Choose the new size: compositor's if given, else the remembered floating
    ; size. Floating sizes are remembered only while not maximised.
    mov eax, dword [rsp + 4060]
    mov edx, dword [rsp + 4064]
    test eax, eax
    jz .ac_float
    test edx, edx
    jz .ac_float
    cmp dword [rsp + 4048], 0
    jne .ac_have
    mov dword [rsp + 4052], eax
    mov dword [rsp + 4056], edx
    jmp .ac_have
.ac_float:
    mov eax, dword [rsp + 4052]
    mov edx, dword [rsp + 4056]
.ac_have:
    cmp eax, 160
    jge .ac_w1
    mov eax, 160
.ac_w1:
    cmp eax, 3840                    ; shm pool holds at most 3840x2160
    jle .ac_w2
    mov eax, 3840
.ac_w2:
    cmp edx, 80
    jge .ac_h1
    mov edx, 80
.ac_h1:
    cmp edx, 2160
    jle .ac_h2
    mov edx, 2160
.ac_h2:
    cmp eax, dword [rsp + 4040]
    jne .ac_resize
    cmp edx, dword [rsp + 4044]
    je .ac_attach
.ac_resize:
    mov dword [rsp + 4040], eax
    mov dword [rsp + 4044], edx
    mov ecx, dword [rsp + 4024]      ; new wl_buffer id
    inc dword [rsp + 4024]
    mov dword [rsp + 4080], ecx
    mov dword [rsp + 32], 10         ; wl_shm_pool.create_buffer
    mov dword [rsp + 36], 0x00200000
    mov dword [rsp + 40], ecx
    mov dword [rsp + 44], 0          ; offset
    mov dword [rsp + 48], eax        ; width
    mov dword [rsp + 52], edx        ; height
    mov r8d, eax
    shl r8d, 2
    mov dword [rsp + 56], r8d        ; stride
    mov dword [rsp + 60], 0          ; ARGB8888
    mov rdx, 32
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 4036], 1        ; redraw, then continue at ret_resize
    jmp .redraw
.redraw_ret_resize:
    mov eax, dword [rsp + 4068]
    mov dword [rsp + 4072], eax      ; old buffer: destroy after commit
    mov eax, dword [rsp + 4080]
    mov dword [rsp + 4068], eax
.ac_attach:
    mov eax, dword [rsp + 4068]
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00140001 ; len 20, wl_surface.attach
    mov dword [rsp + 40], eax
    mov dword [rsp + 44], 0
    mov dword [rsp + 48], 0
    mov rdx, 20
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00180002 ; len 24, wl_surface.damage
    mov dword [rsp + 40], 0
    mov dword [rsp + 44], 0
    mov eax, dword [rsp + 4040]
    mov dword [rsp + 48], eax
    mov eax, dword [rsp + 4044]
    mov dword [rsp + 52], eax
    mov rdx, 24
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00080006 ; len 8, wl_surface.commit
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov eax, dword [rsp + 4072]
    test eax, eax
    jz .ac_done
    mov dword [rsp + 32], eax        ; wl_buffer.destroy for the old buffer
    mov dword [rsp + 36], 0x00080000
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 4072], 0
.ac_done:
    jmp .wl_ptr_try

.rd_bars:
    jmp .rd_bars_done
.redraw:
    ; Repaint the whole framebuffer at the current size: white background,
    ; chart (bars stub only), dark title bar, three controls on the right.
    mov rbx, qword [rsp + 4088]
    mov edx, dword [rsp + 4040]
    mov ecx, dword [rsp + 4044]
    imul ecx, edx
    mov rdi, rbx
    mov eax, 0xFFFFFFFF
    rep stosd
    jmp .rd_bars
.rd_bars_done:
    mov rdi, rbx
    mov eax, dword [rsp + 4040]
    imul eax, eax, 24
    mov ecx, eax
    mov eax, 0xFF252A33
    rep stosd
    xor r8d, r8d                     ; control index 0..2
.rd_btn:
    mov eax, dword [rsp + 4040]
    sub eax, 50
    mov edx, r8d
    shl edx, 4
    add eax, edx                     ; x0 = w - 50 + 16 * i
    lea rsi, [rel .rd_colors]
    mov r9d, dword [rsi + r8 * 4]
    mov r11d, 8
.rd_btn_y:
    mov edx, r11d
    imul edx, dword [rsp + 4040]
    add edx, eax
    movsxd rdx, edx
    lea rdi, [rbx + rdx * 4]
    mov ecx, 8
.rd_btn_x:
    mov dword [rdi], r9d
    add rdi, 4
    dec ecx
    jnz .rd_btn_x
    inc r11d
    cmp r11d, 16
    jne .rd_btn_y
    inc r8d
    cmp r8d, 3
    jne .rd_btn
    cmp dword [rsp + 4036], 0
    je .redraw_ret_init
    jmp .redraw_ret_resize
.rd_colors: dd 0xFFFF5F57, 0xFFFFBD2E, 0xFF28C840

.win_close_cleanup:
    ; Close immediately when the compositor requests window closure.
    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall
    add rsp, 65536
    xor rax, rax             ; return 0
    mov rdx, 1               ; INT tag = 1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.win_do_sleep:
    mov qword [rsp], 2       ; tv_sec = 2
    mov qword [rsp + 8], 0   ; tv_nsec = 0
    mov rsi, 0
    mov rdi, rsp
    mov rax, 35              ; sys_nanosleep
    syscall

    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall

    add rsp, 65536
    xor rax, rax             ; return 0
    mov rdx, 1               ; INT tag = 1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.close_no_display:
    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall
    add rsp, 65536

.no_display:
    mov rdi, 2               ; STDERR
    lea rsi, [rel .no_display_msg]
    mov rdx, 33              ; len
    mov rax, 1               ; sys_write
    syscall
    mov rdi, 101             ; exit 101
    mov rax, 60              ; sys_exit
    syscall
.no_display_msg: db "RuntimeError: cannot open display", 10
.msg_missing_global: db "wayland: missing global", 10
.msg_display_error: db "wayland: display error", 10
.msg_no_configure: db "wayland: no configure", 10
_stub_x86_window_end:


_stub_x86_iws:
    mov rdi, 2               ; STDERR
    lea rsi, [rel .iws_msg]
    mov rdx, 33              ; len
    mov rax, 1               ; sys_write
    syscall
    mov rdi, 101             ; exit 101
    mov rax, 60              ; sys_exit
    syscall
.iws_msg: db "RuntimeError: invalid window size", 10
_stub_x86_iws_end:


emit_x86_bars:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel _stub_x86_bars]
    mov rdx, _stub_x86_bars_end - _stub_x86_bars
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret


emit_arm_bars:
    push rbp
    mov rbp, rsp
    push r12
    mov r12, rdi

    lea rsi, [rel .bytes_arm_bars]
    mov rdx, .bytes_arm_bars_end - .bytes_arm_bars
    mov rdi, r12
    call emit_bytes

    pop r12
    pop rbp
    ret

.bytes_arm_bars:
    db 0xFD, 0x7B, 0xB8, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF7, 0x63, 0x03, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0xC8, 0x18, 0x80, 0xD2
    db 0x20, 0x00, 0x80, 0xD2
    db 0x21, 0x00, 0x80, 0xD2
    db 0x02, 0x00, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x00, 0x00, 0xF1
    db 0xCB, 0x1C, 0x00, 0x54
    db 0xF5, 0x03, 0x00, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x00, 0x00, 0x79
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x08, 0x00, 0x39
    db 0x82, 0x0E, 0x80, 0x52
    db 0x22, 0x0C, 0x00, 0x39
    db 0xA2, 0x0D, 0x80, 0x52
    db 0x22, 0x10, 0x00, 0x39
    db 0x02, 0x0E, 0x80, 0x52
    db 0x22, 0x14, 0x00, 0x39
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x18, 0x00, 0x39
    db 0xC2, 0x05, 0x80, 0x52
    db 0x22, 0x1C, 0x00, 0x39
    db 0x02, 0x0B, 0x80, 0x52
    db 0x22, 0x20, 0x00, 0x39
    db 0x22, 0x06, 0x80, 0x52
    db 0x22, 0x24, 0x00, 0x39
    db 0x22, 0x28, 0x00, 0x39
    db 0xA2, 0x05, 0x80, 0x52
    db 0x22, 0x2C, 0x00, 0x39
    db 0xA2, 0x0E, 0x80, 0x52
    db 0x22, 0x30, 0x00, 0x39
    db 0xC2, 0x0D, 0x80, 0x52
    db 0x22, 0x34, 0x00, 0x39
    db 0x22, 0x0D, 0x80, 0x52
    db 0x22, 0x38, 0x00, 0x39
    db 0x02, 0x0F, 0x80, 0x52
    db 0x22, 0x3C, 0x00, 0x39
    db 0xE2, 0x05, 0x80, 0x52
    db 0x22, 0x40, 0x00, 0x39
    db 0x02, 0x0B, 0x80, 0x52
    db 0x22, 0x44, 0x00, 0x39
    db 0x02, 0x06, 0x80, 0x52
    db 0x22, 0x48, 0x00, 0x39
    db 0x3F, 0x4C, 0x00, 0x39
    db 0x68, 0x19, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xC2, 0x0D, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x00, 0x00, 0xF1
    db 0xEB, 0x16, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x82, 0x0D, 0x80, 0x52
    db 0x62, 0x01, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x3F, 0x04, 0x00, 0xB9
    db 0x3F, 0x08, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x82, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE8, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x20, 0x00, 0xF1
    db 0xCB, 0x14, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x40, 0x39
    db 0x5F, 0x04, 0x00, 0x71
    db 0x41, 0x14, 0x00, 0x54
    db 0x36, 0x0C, 0x40, 0x79
    db 0xD6, 0xF6, 0x7E, 0xD3
    db 0xE8, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0xE2, 0x03, 0x16, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE1, 0x03, 0x01, 0x91
    db 0x37, 0x04, 0x40, 0xB9
    db 0xF6, 0x06, 0x00, 0x11
    db 0xF4, 0x0A, 0x00, 0x11
    db 0x38, 0x20, 0x40, 0x79
    db 0x18, 0x0F, 0x00, 0x11
    db 0x18, 0x37, 0x1E, 0x12
    db 0x29, 0x54, 0x40, 0x39
    db 0x29, 0x71, 0x1D, 0x53
    db 0x18, 0x03, 0x09, 0x0B
    db 0x18, 0x63, 0x00, 0x11
    db 0x21, 0x00, 0x18, 0x8B
    db 0x38, 0x00, 0x40, 0xB9
    db 0x29, 0x20, 0x40, 0xB9
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x01, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x36, 0x04, 0x00, 0xB9
    db 0x38, 0x08, 0x00, 0xB9
    db 0x3F, 0x0C, 0x00, 0xB9
    db 0x02, 0x32, 0x80, 0x52
    db 0x02, 0x19, 0xA0, 0x72
    db 0x22, 0x10, 0x00, 0xB9
    db 0x22, 0x00, 0x80, 0x52
    db 0x22, 0x14, 0x00, 0xB9
    db 0x29, 0x18, 0x00, 0xB9
    db 0x42, 0x00, 0x80, 0x52
    db 0x22, 0x1C, 0x00, 0xB9
    db 0xE2, 0xFF, 0x9F, 0x52
    db 0xE2, 0x1F, 0xA0, 0x72
    db 0x22, 0x20, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x82, 0x04, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE1, 0x03, 0x01, 0x91
    db 0xE2, 0x06, 0x80, 0x52
    db 0xA2, 0x00, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x34, 0x04, 0x00, 0xB9
    db 0x36, 0x08, 0x00, 0xB9
    db 0x82, 0x00, 0x80, 0x52
    db 0x22, 0x0C, 0x00, 0xB9
    db 0xE2, 0x1F, 0x8C, 0x52
    db 0x02, 0x04, 0xA0, 0x72
    db 0x22, 0x10, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x82, 0x02, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x78, 0x02, 0x40, 0xF9
    db 0x09, 0x00, 0x80, 0xD2
    db 0x0A, 0x00, 0x80, 0xD2
    db 0x5F, 0x01, 0x18, 0xEB
    db 0x2A, 0x01, 0x00, 0x54
    db 0x6B, 0x42, 0x00, 0x91
    db 0x6B, 0x11, 0x0A, 0x8B
    db 0x6C, 0x01, 0x40, 0xF9
    db 0x9F, 0x01, 0x09, 0xEB
    db 0x4D, 0x00, 0x00, 0x54
    db 0xE9, 0x03, 0x0C, 0xAA
    db 0x4A, 0x05, 0x00, 0x91
    db 0xF7, 0xFF, 0xFF, 0x17
    db 0x3F, 0x01, 0x00, 0xF1
    db 0x41, 0x00, 0x00, 0x54
    db 0x29, 0x00, 0x80, 0xD2
    db 0x0A, 0x32, 0x80, 0xD2
    db 0x4A, 0x09, 0xD8, 0x9A
    db 0xE1, 0x03, 0x01, 0x91
    db 0xC2, 0x08, 0x80, 0x52
    db 0x03, 0x3B, 0x0F, 0x53
    db 0x42, 0x00, 0x03, 0x2A
    db 0x63, 0x00, 0x80, 0x52
    db 0x63, 0x3C, 0x10, 0x53
    db 0x42, 0x00, 0x03, 0x2A
    db 0x22, 0x00, 0x00, 0xB9
    db 0x36, 0x04, 0x00, 0xB9
    db 0x34, 0x08, 0x00, 0xB9
    db 0x0B, 0x00, 0x80, 0xD2
    db 0x7F, 0x01, 0x18, 0xEB
    db 0xEA, 0x02, 0x00, 0x54
    db 0x6C, 0x42, 0x00, 0x91
    db 0x8C, 0x11, 0x0B, 0x8B
    db 0x8D, 0x01, 0x40, 0xF9
    db 0x8E, 0x16, 0x80, 0xD2
    db 0xAD, 0x7D, 0x0E, 0x9B
    db 0xAD, 0x09, 0xC9, 0x9A
    db 0x0E, 0x19, 0x80, 0xD2
    db 0xCE, 0x01, 0x0D, 0xCB
    db 0x6F, 0x7D, 0x0A, 0x9B
    db 0xCE, 0x3D, 0x10, 0x53
    db 0xE2, 0xFF, 0x9F, 0x52
    db 0xEF, 0x01, 0x02, 0x0A
    db 0xCE, 0x01, 0x0F, 0x2A
    db 0xAD, 0x3D, 0x10, 0x53
    db 0x4A, 0x01, 0x02, 0x0A
    db 0xAD, 0x01, 0x0A, 0x2A
    db 0xE2, 0x33, 0x01, 0x91
    db 0x42, 0x0C, 0x0B, 0x8B
    db 0x4E, 0x00, 0x00, 0xB9
    db 0x4D, 0x04, 0x00, 0xB9
    db 0x6B, 0x05, 0x00, 0x91
    db 0xE9, 0xFF, 0xFF, 0x17
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x03, 0x18, 0x0B
    db 0x42, 0x0C, 0x00, 0x11
    db 0x42, 0xF4, 0x7E, 0xD3
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0x52
    db 0x42, 0x00, 0xA0, 0x72
    db 0x22, 0x00, 0x00, 0xB9
    db 0x36, 0x04, 0x00, 0xB9
    db 0x08, 0x08, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x01, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE8, 0x19, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0xE1, 0x03, 0x01, 0x91
    db 0x02, 0x04, 0x80, 0xD2
    db 0x03, 0x08, 0x80, 0xD2
    db 0x04, 0x00, 0x80, 0xD2
    db 0x05, 0x00, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x1F, 0x04, 0x00, 0xF1
    db 0xAB, 0x00, 0x00, 0x54
    db 0xE1, 0x03, 0x01, 0x91
    db 0x22, 0x00, 0x40, 0x39
    db 0x5F, 0x00, 0x00, 0x71
    db 0x40, 0x02, 0x00, 0x54
    db 0xE0, 0x03, 0x01, 0x91
    db 0x42, 0x00, 0x80, 0xD2
    db 0x02, 0x00, 0x00, 0xF9
    db 0x1F, 0x04, 0x00, 0xF9
    db 0x01, 0x00, 0x80, 0xD2
    db 0xA8, 0x0C, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x28, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x00, 0x00, 0x80, 0xD2
    db 0x21, 0x00, 0x80, 0xD2
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xF7, 0x63, 0x43, 0xA9
    db 0xFD, 0x7B, 0xC8, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
    db 0x28, 0x07, 0x80, 0xD2
    db 0xE0, 0x03, 0x15, 0xAA
    db 0x01, 0x00, 0x00, 0xD4
    db 0x40, 0x00, 0x80, 0xD2
    db 0xE1, 0x00, 0x00, 0x10
    db 0x22, 0x04, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xA0, 0x0C, 0x80, 0xD2
    db 0xC8, 0x0B, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db "RuntimeError: cannot open display", 10, 0, 0
.bytes_arm_bars_end:


_stub_x86_bars:
    jmp .pf_dispatch
.pf_main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 65536

    mov qword [rsp + 2064], rdi ; save list_ptr
    mov qword [rsp + 2072], rsi ; save list_len
    lea r12, [rel .pf_empty_list]   ; X11 fallback sees an empty list
    xor r13d, r13d
    cmp qword [rsp + 2072], 31      ; savefig: render off-screen, no window
    je .sv_entry

    ; Ignore SIGPIPE so failed socket writes return EPIPE.
    mov qword [rsp + 2080], 1
    mov qword [rsp + 2088], 0
    mov qword [rsp + 2096], 0
    mov qword [rsp + 2104], 0
    mov edi, 13
    lea rsi, [rsp + 2080]
    xor edx, edx
    mov r10d, 8
    mov eax, 13
    syscall

    ; --- TRY WAYLAND FIRST ---
    mov rax, 102             ; sys_getuid
    syscall
    mov r15, rax             ; r15 = uid

    mov rdx, 0
    mov rsi, 1
    mov rdi, 1
    mov rax, 41              ; sys_socket
    syscall

    test rax, rax
    js .try_x11

    mov r14, rax             ; r14 = wayland_sockfd

        mov word [rsp], 1        ; AF_UNIX = 1
    mov byte [rsp + 2], '/'
    mov byte [rsp + 3], 'r'
    mov byte [rsp + 4], 'u'
    mov byte [rsp + 5], 'n'
    mov byte [rsp + 6], '/'
    mov byte [rsp + 7], 'u'
    mov byte [rsp + 8], 's'
    mov byte [rsp + 9], 'e'
    mov byte [rsp + 10], 'r'
    mov byte [rsp + 11], '/'

    lea rbx, [rsp + 12]
    mov rax, r15             ; uid
    mov rdi, 10
    xor rcx, rcx
.win_uid_loop:
    xor rdx, rdx
    div rdi
    add dl, '0'
    mov [rbx + rcx], dl
    inc rcx
    test rax, rax
    jnz .win_uid_loop

    mov rsi, rcx
    dec rsi
    xor rdi, rdi
.win_rev_uid:
    cmp rdi, rsi
    jge .win_rev_done
    mov al, [rbx + rdi]
    mov dl, [rbx + rsi]
    mov [rbx + rdi], dl
    mov [rbx + rsi], al
    inc rdi
    dec rsi
    jmp .win_rev_uid
.win_rev_done:

    lea rbx, [rbx + rcx]
    mov byte [rbx], '/'
    mov byte [rbx + 1], 'w'
    mov byte [rbx + 2], 'a'
    mov byte [rbx + 3], 'y'
    mov byte [rbx + 4], 'l'
    mov byte [rbx + 5], 'a'
    mov byte [rbx + 6], 'n'
    mov byte [rbx + 7], 'd'
    mov byte [rbx + 8], '-'
    mov byte [rbx + 9], '0'
    mov byte [rbx + 10], 0

    mov rdx, 110
    mov rsi, rsp
    mov rdi, r14
    mov rax, 42              ; sys_connect
    syscall

    test rax, rax
    jns .wl_handshake

    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall

.try_x11:
    mov r12, qword [rsp + 2064]
    mov r13, qword [rsp + 2072]
    ; --- TRY X11 SECOND ---
    mov rdx, 0
    mov rsi, 1
    mov rdi, 1
    mov rax, 41
    syscall

    test rax, rax
    js .no_display

    mov r14, rax             ; r14 = x11_sockfd

        mov word [rsp], 1        ; AF_UNIX = 1
    mov byte [rsp + 2], '/'
    mov byte [rsp + 3], 't'
    mov byte [rsp + 4], 'm'
    mov byte [rsp + 5], 'p'
    mov byte [rsp + 6], '/'
    mov byte [rsp + 7], '.'
    mov byte [rsp + 8], 'X'
    mov byte [rsp + 9], '1'
    mov byte [rsp + 10], '1'
    mov byte [rsp + 11], '-'
    mov byte [rsp + 12], 'u'
    mov byte [rsp + 13], 'n'
    mov byte [rsp + 14], 'i'
    mov byte [rsp + 15], 'x'
    mov byte [rsp + 16], '/'
    mov byte [rsp + 17], 'X'
    mov byte [rsp + 18], '0'
    mov byte [rsp + 19], 0

    mov rdx, 110
    mov rsi, rsp
    mov rdi, r14
    mov rax, 42
    syscall

    test rax, rax
    js .close_no_display

    ; ---- X11 authentication: locate MIT-MAGIC-COOKIE-1 for display :0 ----
    ; Scratch map (frame is 64 KiB): cookie @3072 (flag @3068), path @3100,
    ; Xauthority file buffer @4096..36863 (also reused for the setup reply),
    ; environ buffer @40960..57343, built Xauthority path @57344.
    mov dword [rsp + 3068], 0
    mov byte [rsp + 3100], 47
    mov byte [rsp + 3101], 112
    mov byte [rsp + 3102], 114
    mov byte [rsp + 3103], 111
    mov byte [rsp + 3104], 99
    mov byte [rsp + 3105], 47
    mov byte [rsp + 3106], 115
    mov byte [rsp + 3107], 101
    mov byte [rsp + 3108], 108
    mov byte [rsp + 3109], 102
    mov byte [rsp + 3110], 47
    mov byte [rsp + 3111], 101
    mov byte [rsp + 3112], 110
    mov byte [rsp + 3113], 118
    mov byte [rsp + 3114], 105
    mov byte [rsp + 3115], 114
    mov byte [rsp + 3116], 111
    mov byte [rsp + 3117], 110
    mov byte [rsp + 3118], 0
    lea rdi, [rsp + 3100]
    xor esi, esi
    xor edx, edx
    mov eax, 2               ; sys_open("/proc/self/environ")
    syscall
    test rax, rax
    js .xa_done
    mov r15, rax
    xor r9d, r9d
.xa_env_rd:
    mov rdx, 16383
    sub rdx, r9
    jle .xa_env_eof
    lea rsi, [rsp + r9 + 40960]
    mov rdi, r15
    xor eax, eax             ; sys_read
    syscall
    test rax, rax
    jle .xa_env_eof
    add r9, rax
    jmp .xa_env_rd
.xa_env_eof:
    mov rdi, r15
    mov eax, 3               ; sys_close
    syscall
    lea rax, [rsp + r9 + 40960]
    mov byte [rax], 0
    mov byte [rax + 1], 0
    xor r10d, r10d           ; r10 = XAUTHORITY value
    xor r11d, r11d           ; r11 = HOME value
    lea rsi, [rsp + 40960]
    lea r8, [rsp + r9 + 40960]
.xa_scan:
    cmp rsi, r8
    jae .xa_scan_done
    cmp dword [rsi], 0x54554158        ; "XAUT"
    jne .xa_chk_home
    cmp dword [rsi + 4], 0x49524F48    ; "HORI"
    jne .xa_chk_home
    cmp word [rsi + 8], 0x5954         ; "TY"
    jne .xa_chk_home
    cmp byte [rsi + 10], '='
    jne .xa_chk_home
    lea r10, [rsi + 11]
    jmp .xa_next
.xa_chk_home:
    cmp dword [rsi], 0x454D4F48        ; "HOME"
    jne .xa_next
    cmp byte [rsi + 4], '='
    jne .xa_next
    lea r11, [rsi + 5]
.xa_next:
    cmp byte [rsi], 0
    je .xa_adv
    inc rsi
    jmp .xa_next
.xa_adv:
    inc rsi
    jmp .xa_scan
.xa_scan_done:
    lea rdi, [rsp + 57344]
    lea r9, [rsp + 57344 + 4000]     ; path length bound
    test r10, r10
    jnz .xa_cp_env_start
    test r11, r11
    jz .xa_done
    mov rsi, r11
.xa_cp_home:
    mov al, [rsi]
    test al, al
    jz .xa_home_sfx
    cmp rdi, r9
    jae .xa_done
    mov [rdi], al
    inc rsi
    inc rdi
    jmp .xa_cp_home
.xa_home_sfx:
    mov byte [rdi + 0], 47
    mov byte [rdi + 1], 46
    mov byte [rdi + 2], 88
    mov byte [rdi + 3], 97
    mov byte [rdi + 4], 117
    mov byte [rdi + 5], 116
    mov byte [rdi + 6], 104
    mov byte [rdi + 7], 111
    mov byte [rdi + 8], 114
    mov byte [rdi + 9], 105
    mov byte [rdi + 10], 116
    mov byte [rdi + 11], 121
    mov byte [rdi + 12], 0
    jmp .xa_open
.xa_cp_env_start:
    mov rsi, r10
.xa_cp_env:
    mov al, [rsi]
    cmp rdi, r9
    jae .xa_done
    mov [rdi], al
    test al, al
    jz .xa_open
    inc rsi
    inc rdi
    jmp .xa_cp_env
.xa_open:
    lea rdi, [rsp + 57344]
    xor esi, esi
    xor edx, edx
    mov eax, 2               ; sys_open(Xauthority)
    syscall
    test rax, rax
    js .xa_done
    mov r15, rax
    xor r9d, r9d
.xa_file_rd:
    mov rdx, 32767
    sub rdx, r9
    jle .xa_file_eof
    lea rsi, [rsp + r9 + 4096]
    mov rdi, r15
    xor eax, eax
    syscall
    test rax, rax
    jle .xa_file_eof
    add r9, rax
    jmp .xa_file_rd
.xa_file_eof:
    mov rdi, r15
    mov eax, 3
    syscall
    lea rsi, [rsp + 4096]
    lea r8, [rsi + r9]
.xa_ent:
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx r10d, word [rsi]   ; family (big-endian)
    rol r10w, 8
    add rsi, 2
    ; address
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx eax, word [rsi]
    rol ax, 8
    add rsi, 2
    lea rdx, [rsi + rax]
    cmp rdx, r8
    ja .xa_done
    mov rsi, rdx
    ; display number
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx ecx, word [rsi]
    rol cx, 8
    add rsi, 2
    lea rdx, [rsi + rcx]
    cmp rdx, r8
    ja .xa_done
    mov rbx, rsi             ; number ptr
    mov rsi, rdx
    ; auth name
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx r11d, word [rsi]
    rol r11w, 8
    add rsi, 2
    lea rdx, [rsi + r11]
    cmp rdx, r8
    ja .xa_done
    mov r9, rsi              ; name ptr
    mov rsi, rdx
    ; auth data
    lea rax, [rsi + 2]
    cmp rax, r8
    ja .xa_done
    movzx edx, word [rsi]
    rol dx, 8
    add rsi, 2
    lea rax, [rsi + rdx]
    cmp rax, r8
    ja .xa_done
    ; rsi = data ptr, rdx = data len, rax = next entry
    cmp r10d, 256            ; FamilyLocal
    je .xa_fam_ok
    cmp r10d, 0xFFFF         ; FamilyWild
    jne .xa_skip
.xa_fam_ok:
    cmp rdx, 16
    jne .xa_skip
    cmp r11d, 18
    jne .xa_skip
    test rcx, rcx
    jz .xa_num_ok
    cmp rcx, 1
    jne .xa_skip
    cmp byte [rbx], '0'
    jne .xa_skip
.xa_num_ok:
    mov rdi, 0x4947414d2d54494d
    cmp [r9], rdi
    jne .xa_skip
    mov rdi, 0x45494b4f4f432d43
    cmp [r9 + 8], rdi
    jne .xa_skip
    cmp word [r9 + 16], 0x312D         ; "-1"
    jne .xa_skip
    mov rdi, [rsi]
    mov [rsp + 3072], rdi
    mov rdi, [rsi + 8]
    mov [rsp + 3080], rdi
    mov dword [rsp + 3068], 1
    jmp .xa_done
.xa_skip:
    mov rsi, rax
    jmp .xa_ent

.xa_done:
    ; ---- connection setup request (with cookie when one was found) ----
    mov dword [rsp], 0x000B006C
    mov dword [rsp + 4], 0
    mov dword [rsp + 8], 0
    mov edx, 12
    cmp dword [rsp + 3068], 0
    je .x_send_setup
    mov word [rsp + 6], 18
    mov word [rsp + 8], 16
    mov rax, 0x4947414d2d54494d
    mov [rsp + 12], rax
    mov rax, 0x45494b4f4f432d43
    mov [rsp + 20], rax
    mov dword [rsp + 28], 0x0000312D   ; "-1" + 2 pad bytes
    mov rax, [rsp + 3072]
    mov [rsp + 32], rax
    mov rax, [rsp + 3080]
    mov [rsp + 40], rax
    mov edx, 48
.x_send_setup:
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all
    test rax, rax
    js .close_no_display

    ; ---- setup reply: 8-byte header, then additional-length * 4 bytes ----
    lea rsi, [rsp + 3200]
    mov edx, 8
    mov rdi, r14
    call .x11_read_all
    test rax, rax
    js .close_no_display
    cmp byte [rsp + 3200], 1           ; status == Success
    jne .close_no_display
    movzx r15d, word [rsp + 3206]
    shl r15d, 2                        ; r15 = reply body length
    cmp r15d, 32768
    ja .close_no_display
    lea rsi, [rsp + 4096]
    mov edx, r15d
    mov rdi, r14
    call .x11_read_all
    test rax, rax
    js .close_no_display

    ; Body layout: +4 resource-id-base, +16 vendor length, +21 number of
    ; formats, fixed part is 32 bytes, then vendor (padded), formats (8 each),
    ; then the first SCREEN.
    mov ebx, dword [rsp + 4096 + 4]
    inc ebx                            ; window id = resource_id_base + 1
    movzx ecx, word [rsp + 4096 + 16]
    add ecx, 3
    and ecx, -4
    movzx eax, byte [rsp + 4096 + 21]
    shl eax, 3
    add ecx, eax
    add ecx, 32                        ; offset of SCREEN 0 in the body
    lea eax, [rcx + 36]
    cmp eax, r15d
    ja .close_no_display
    lea rsi, [rsp + rcx + 4096]
    mov r8d, dword [rsi]               ; root window
    mov r9d, dword [rsi + 32]          ; root visual

    mov dword [rsp], 0x00090001        ; CreateWindow, 9 words
    mov dword [rsp + 4], ebx
    mov dword [rsp + 8], r8d
    mov dword [rsp + 12], 0
    mov eax, 200
    shl eax, 16
    or eax, 400
    mov dword [rsp + 16], eax
    mov dword [rsp + 20], 1
    mov dword [rsp + 24], r9d
    mov dword [rsp + 28], 2
    mov dword [rsp + 32], 0x00FFFFFF
    mov edx, 36
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all

    mov dword [rsp], 0x00020008        ; MapWindow
    mov dword [rsp + 4], ebx
    mov edx, 8
    mov rsi, rsp
    mov rdi, r14
    call .x11_write_all

    ; give the server up to 150 ms to report a protocol error
    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov esi, 1
    mov edx, 150
    mov eax, 7               ; sys_poll
    syscall

    xor r9, r9
    xor r8, r8
    mov r10, 0x40            ; MSG_DONTWAIT
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 45              ; sys_recvfrom
    syscall
    cmp rax, 1
    jl .win_do_sleep
    cmp byte [rsp], 0        ; 0 == X protocol error
    je .close_no_display
    jmp .win_do_sleep

; rdi = fd, rsi = buffer, rdx = length; rax = 0 on success, -1 on failure
.x11_write_all:
    test rdx, rdx
    jz .xwa_ok
    mov eax, 1
    syscall
    test rax, rax
    jle .xwa_fail
    add rsi, rax
    sub rdx, rax
    jmp .x11_write_all
.xwa_ok:
    xor eax, eax
    ret
.xwa_fail:
    mov rax, -1
    ret

.x11_read_all:
    test rdx, rdx
    jz .xra_ok
    xor eax, eax
    syscall
    test rax, rax
    jle .xra_fail
    add rsi, rax
    sub rdx, rax
    jmp .x11_read_all
.xra_ok:
    xor eax, eax
    ret
.xra_fail:
    mov rax, -1
    ret

.wl_handshake:
    ; STEP 1: Send wl_display.get_registry (Obj 1, Opcode 1, new_id = 2)
    mov dword [rsp], 1       ; Obj ID 1
    mov dword [rsp + 4], 0x000C0001 ; Req len 12, Opcode 1
    mov dword [rsp + 8], 2   ; Registry ID 2
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1               ; sys_write
    syscall

    ; libwayland requires client object ids to be allocated without gaps.
    ; Ids 1 (display) and 2 (registry) are taken, and the binds below start
    ; at 4, so allocate id 3 with a harmless wl_display.sync (wl_callback).
    mov dword [rsp], 1       ; Obj ID 1 (wl_display)
    mov dword [rsp + 4], 0x000C0000 ; len 12, opcode 0 (sync)
    mov dword [rsp + 8], 3   ; new_id = 3 (wl_callback)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1               ; sys_write
    syscall

    xor r12d, r12d
    xor r13d, r13d
    xor r15d, r15d
        mov dword [rsp + 2012], 64 ; Max message count bound = 64
    mov dword [rsp + 2024], 0
    mov dword [rsp + 2028], 0
    mov dword [rsp + 2032], 0
    mov dword [rsp + 2036], 0
    mov dword [rsp + 2040], 0
    mov dword [rsp + 2044], 0 ; optional decoration global
    ; CSD state slots (4000+): seat global, deco mgr id, pointer id, pointer x/y,
    ; seat caps, next free object id, buffer/window geometry.
    mov dword [rsp + 4000], 0
    mov dword [rsp + 4004], 0
    mov dword [rsp + 4008], 0
    mov dword [rsp + 4012], -1
    mov dword [rsp + 4016], -1
    mov dword [rsp + 4020], 0
    mov dword [rsp + 4024], 12
    mov qword [rsp + 2048], 0
    mov qword [rsp + 2056], 0

.wl_read_globals_loop:
    dec dword [rsp + 2012]
    jz .wl_globals_done

    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7               ; sys_poll
    syscall
    cmp rax, 0
    jle .wl_globals_done

    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, 8
    jl .wl_globals_done

    mov ebx, dword [rsp]     ; sender obj id
    mov ecx, dword [rsp + 4] ; (len << 16) | opcode
    mov r10d, ecx
    shr r10d, 16             ; total msg length
    and ecx, 0xFFFF          ; opcode
    inc dword [rsp + 2024]
    mov dword [rsp + 2028], ebx
    mov dword [rsp + 2032], ecx

    sub r10d, 8
    js .wl_globals_done
    mov rdx, r10
    lea rsi, [rsp + 512]
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, r10
    jl .wl_globals_done
    mov ecx, dword [rsp + 2032] ; Restore opcode after syscall

    mov eax, r10d
    add eax, 8
    mov dword [rsp + 2040], eax
    mov rax, qword [rsp + 512]
    mov qword [rsp + 2048], rax
    mov rax, qword [rsp + 520]
    mov qword [rsp + 2056], rax

    cmp ebx, 3
    jne .wl_check_registry_sender_bars
    cmp ecx, 0
    jne .check_globals_done
    cmp dword [rsp + 2040], 12
    jne .check_globals_done
    mov dword [rsp + 2036], 1
    jmp .check_globals_done

.wl_check_registry_sender_bars:
    cmp ebx, 1
    jne .chk_reg_evt_bars
    cmp ecx, 0
    je .err_display_error_bars

.chk_reg_evt_bars:
    cmp ebx, 2
    jne .check_globals_done
    cmp ecx, 0
    jne .check_globals_done

    mov eax, dword [rsp + 512] ; global name
    mov r8d, dword [rsp + 516] ; interface string length
    lea r9, [rsp + 520]        ; interface string pointer

    ; wl_compositor len is 14
    cmp r8d, 14
    jne .chk_shm
    cmp dword [r9], 0x635F6C77 ; "wl_c"
    jne .chk_shm
    cmp dword [r9 + 4], 0x6F706D6F ; "ompo"
    jne .chk_shm
    cmp dword [r9 + 8], 0x6F746973 ; "sito"
    jne .chk_shm
    cmp word [r9 + 12], 0x0072     ; r_nul
    jne .chk_shm
    mov r12d, eax               ; compositor_id = name
    jmp .check_globals_done

.chk_shm:
    ; wl_shm len is 7
    cmp r8d, 7
    jne .chk_xdg
    cmp dword [r9], 0x735F6C77 ; "wl_s"
    jne .chk_xdg
    cmp dword [r9 + 3], 0x006D6873 ; shm_nul
    jne .chk_xdg
    mov r13d, eax               ; shm_id = name
    jmp .check_globals_done

.chk_xdg:
    ; xdg_wm_base len is 12
    cmp r8d, 12
    jne .chk_decoration
    cmp dword [r9], 0x5F676478 ; "xdg_"
    jne .chk_decoration
    cmp dword [r9 + 4], 0x625F6D77 ; "wm_b"
    jne .chk_decoration
    cmp dword [r9 + 8], 0x00657361 ; ase_nul
    jne .chk_decoration
    mov r15d, eax               ; xdg_wm_base_id = name
    jmp .check_globals_done

.chk_decoration:
    ; Optional zxdg_decoration_manager_v1 (string length 27 incl. NUL).
    cmp r8d, 27
    jne .chk_seat
    cmp dword [r9], 0x6764787A ; "zxdg"
    jne .check_globals_done
    cmp dword [r9 + 4], 0x6365645F ; "_dec"
    jne .check_globals_done
    cmp dword [r9 + 8], 0x7461726F ; "orat"
    jne .check_globals_done
    cmp dword [r9 + 12], 0x5F6E6F69 ; "ion_"
    jne .check_globals_done
    cmp dword [r9 + 16], 0x616E616D ; "mana"
    jne .check_globals_done
    cmp dword [r9 + 20], 0x5F726567 ; "ger_"
    jne .check_globals_done
    cmp word [r9 + 24], 0x3176 ; "v1"
    jne .check_globals_done
    mov dword [rsp + 2044], eax ; save optional global name
    jmp .check_globals_done

.chk_seat:
    ; Optional wl_seat (string length 8 incl. NUL); first seat wins.
    cmp r8d, 8
    jne .check_globals_done
    cmp dword [r9], 0x735F6C77     ; "wl_s"
    jne .check_globals_done
    cmp dword [r9 + 4], 0x00746165 ; "eat\0"
    jne .check_globals_done
    cmp dword [rsp + 4000], 0
    jne .check_globals_done
    mov dword [rsp + 4000], eax    ; seat global name

.check_globals_done:
    test r12d, r12d
    jz .wl_read_globals_loop
    test r13d, r13d
    jz .wl_read_globals_loop
    test r15d, r15d
    jz .wl_read_globals_loop
    cmp dword [rsp + 2036], 1
    jne .wl_read_globals_loop

.wl_globals_done:
    cmp dword [rsp + 2036], 1
    jne .err_missing_global_bars
    test r12d, r12d
    jz .err_missing_global_bars
    test r13d, r13d
    jz .err_missing_global_bars
    test r15d, r15d
    jz .err_missing_global_bars
    jmp .wl_bind_globals_bars

.err_missing_global_bars:
    jmp .close_no_display

.err_display_error_bars:
    jmp .close_no_display

.err_no_configure_bars:
    jmp .close_no_display

.wl_bind_globals_bars:
    ; STEP 2: Send BIND requests
    ; 1) bind wl_compositor (obj 4) - str len 14, padded to 16
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00280000 ; len 40, opcode 0
    mov dword [rsp + 8], r12d; global name
    mov dword [rsp + 12], 14 ; str len 14
    mov dword [rsp + 16], 0x635F6C77 ; "wl_c"
    mov dword [rsp + 20], 0x6F706D6F ; "ompo"
    mov dword [rsp + 24], 0x6F746973 ; "sito"
    mov dword [rsp + 28], 0x00000072 ; "r"
    mov dword [rsp + 32], 1  ; version 1
    mov dword [rsp + 36], 4  ; new_id = 4 (wl_compositor)
    mov rdx, 40
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; 2) bind wl_shm (obj 5) - str len 7, padded to 8
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00200000 ; len 32, opcode 0
    mov dword [rsp + 8], r13d; global name
    mov dword [rsp + 12], 7  ; str len 7
    mov dword [rsp + 16], 0x735F6C77 ; "wl_s"
    mov dword [rsp + 20], 0x00006D68 ; "hm"
    mov dword [rsp + 24], 1  ; version 1
    mov dword [rsp + 28], 5  ; new_id = 5 (wl_shm)
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; 3) bind xdg_wm_base (obj 6) - str len 12, padded to 12
    mov dword [rsp], 2       ; obj 2
    mov dword [rsp + 4], 0x00240000 ; len 36, opcode 0
    mov dword [rsp + 8], r15d ; global name
    mov dword [rsp + 12], 12 ; str len 12
    mov dword [rsp + 16], 0x5F676478 ; "xdg_"
    mov dword [rsp + 20], 0x625F6D77 ; "wm_b"
    mov dword [rsp + 24], 0x00657361 ; "ase"
    mov dword [rsp + 28], 1  ; version 1
    mov dword [rsp + 32], 6  ; new_id = 6 (xdg_wm_base)
    mov rdx, 36
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 3: Create Surface & XDG Objects
    mov dword [rsp], 4
    mov dword [rsp + 4], 0x000C0000 ; len 12, opcode 0
    mov dword [rsp + 8], 7          ; new_id = 7 (wl_surface)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    mov dword [rsp], 6
    mov dword [rsp + 4], 0x00100002 ; len 16, opcode 2
    mov dword [rsp + 8], 8          ; new_id = 8 (xdg_surface)
    mov dword [rsp + 12], 7         ; surface = 7
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    mov dword [rsp], 8
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 9          ; new_id = 9 (xdg_toplevel)
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Set a descriptive Wayland title: "CAP Bars".
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00180002 ; len 24, xdg_toplevel.set_title
    mov dword [rsp + 8], 9          ; "CAP Bars" plus NUL
    mov dword [rsp + 12], 0x20504143 ; "CAP "
    mov dword [rsp + 16], 0x73726142 ; "Bars"
    mov dword [rsp + 20], 0         ; NUL and padding
    mov rdx, 24
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; set_app_id on object 9 (opcode 3, "cap\0")
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00100003 ; len 16, opcode 3
    mov dword [rsp + 8], 4          ; str len 4 (including NUL)
    mov dword [rsp + 12], 0x00706163; "cap\0"
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Smallest usable window (xdg_toplevel.set_min_size = opcode 8).
    mov dword [rsp], 9
    mov dword [rsp + 4], 0x00100008 ; len 16, opcode 8
    mov dword [rsp + 8], 160
    mov dword [rsp + 12], 80
    mov rdx, 16
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 4: Create Shared Memory Framebuffer
    mov rsi, 0
    mov byte [rsp + 200], 'c'
    mov byte [rsp + 201], 'a'
    mov byte [rsp + 202], 'p'
    mov byte [rsp + 203], '_'
    mov byte [rsp + 204], 's'
    mov byte [rsp + 205], 'h'
    mov byte [rsp + 206], 'm'
    mov byte [rsp + 207], 0
    lea rdi, [rsp + 200]
    mov rax, 319             ; sys_memfd_create
    syscall
    test rax, rax
    jns .got_shm_fd

    mov rdx, 0600o
    mov rsi, 0x202           ; O_RDWR | O_CREAT | O_TRUNC
    mov byte [rsp + 200], '/'
    mov byte [rsp + 201], 't'
    mov byte [rsp + 202], 'm'
    mov byte [rsp + 203], 'p'
    mov byte [rsp + 204], '/'
    mov byte [rsp + 205], 'c'
    mov byte [rsp + 206], 'a'
    mov byte [rsp + 207], 'p'
    mov byte [rsp + 208], 0
    lea rdi, [rsp + 200]
    mov rax, 2               ; sys_open
    syscall
    test rax, rax
    js .try_x11

.got_shm_fd:
    mov r12, qword [rsp + 2064]
    mov r13, qword [rsp + 2072]
    mov r15, rax             ; r15 = shm_fd

    mov rsi, 33177600
    mov rdi, r15
    mov rax, 77              ; sys_ftruncate
    syscall

    mov r9, 0                ; offset = 0
    mov r8, r15              ; fd
    mov r10, 1               ; MAP_SHARED
    mov rdx, 3               ; PROT_READ | PROT_WRITE
    mov rsi, 33177600          ; len
    mov rdi, 0               ; addr = NULL
    mov rax, 9               ; sys_mmap
    syscall
    test rax, rax
    js .try_x11
    mov rbx, rax             ; rbx = framebuffer ptr

    ; Clear the 400x200 ARGB framebuffer to white.
    ; Geometry/state for the resizable client-side window.
    mov qword [rsp + 4088], rbx     ; framebuffer base
    mov dword [rsp + 4036], 0       ; redraw return selector: 0 = initial
    mov eax, 640                    ; default figure size, or figsize() from the state block
    mov ecx, 420
    mov rdx, qword [rel .pf_state]
    test rdx, rdx
    jz .id_set
    mov esi, dword [rdx + 72]
    test esi, esi
    jz .id_h
    mov eax, esi
.id_h:
    mov esi, dword [rdx + 80]
    test esi, esi
    jz .id_set
    mov ecx, esi
.id_set:
    mov dword [rsp + 4040], eax
    mov dword [rsp + 4044], ecx
    mov dword [rsp + 4052], eax
    mov dword [rsp + 4056], ecx
    mov dword [rsp + 4048], 0       ; maximised/fullscreen flag
    mov dword [rsp + 4060], 0       ; pending configure width
    mov dword [rsp + 4064], 0       ; pending configure height
    mov dword [rsp + 4068], 11      ; current wl_buffer id
    mov dword [rsp + 4072], 0       ; buffer to destroy after commit
    mov dword [rsp + 4076], 0       ; last title-bar click time (double click)
    jmp .redraw
.redraw_ret_init:

    ; STEP 5: Send wl_shm.create_pool with SCM_RIGHTS
    mov dword [rsp], 5       ; obj 5
    mov dword [rsp + 4], 0x00100000 ; len 16, opcode 0
    mov dword [rsp + 8], 10  ; new_id = 10 (wl_shm_pool)
    mov dword [rsp + 12], 33177600 ; size

    lea rax, [rsp]
    mov qword [rsp + 32], rax; iov_base
    mov qword [rsp + 40], 16 ; iov_len

    mov qword [rsp + 64], 20 ; CMSG_LEN(sizeof(int))
    mov dword [rsp + 72], 1  ; SOL_SOCKET = 1
    mov dword [rsp + 76], 1  ; SCM_RIGHTS = 1
    mov eax, r15d
    mov dword [rsp + 80], eax; fd

    ; Linux x86-64 struct msghdr, placed at an aligned address.
    mov qword [rsp + 160], 0 ; msg_name = NULL
    mov dword [rsp + 168], 0 ; msg_namelen = 0
    lea rax, [rsp + 32]
    mov qword [rsp + 176], rax ; msg_iov
    mov qword [rsp + 184], 1 ; msg_iovlen = 1
    lea rax, [rsp + 64]
    mov qword [rsp + 192], rax ; msg_control
    mov qword [rsp + 200], 24 ; msg_controllen = 24
    mov dword [rsp + 208], 0 ; msg_flags = 0

    mov rdx, 0
    lea rsi, [rsp + 160]
    mov rdi, r14
    mov rax, 46              ; sys_sendmsg
    syscall

    mov rdi, r15
    mov rax, 3               ; sys_close
    syscall

    ; STEP 6: Create Buffer, Attach, Commit
    mov dword [rsp], 10      ; obj 10
    mov dword [rsp + 4], 0x00200000 ; len 32, opcode 0
    mov dword [rsp + 8], 11  ; new_id = 11 (wl_buffer)
    mov dword [rsp + 12], 0  ; offset = 0
    mov eax, dword [rsp + 4040]
    mov dword [rsp + 16], eax ; width
    mov eax, dword [rsp + 4044]
    mov dword [rsp + 20], eax ; height
    mov eax, dword [rsp + 4040]
    shl eax, 2
    mov dword [rsp + 24], eax ; stride
    mov dword [rsp + 28], 0  ; format = 0
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; wl_seat (object 12) for the client-side title bar. Ids stay gap-free:
    ; seat = 12, decoration manager/decoration, then pointer and buffers from
    ; the running counter in [rsp + 4024].
    mov eax, dword [rsp + 4000]
    test eax, eax
    jz .cap_no_seat
    mov dword [rsp], 2
    mov dword [rsp + 4], 0x00200000 ; len 32, wl_registry.bind
    mov dword [rsp + 8], eax
    mov dword [rsp + 12], 8
    mov dword [rsp + 16], 0x735F6C77 ; "wl_s"
    mov dword [rsp + 20], 0x00746165 ; "eat\0"
    mov dword [rsp + 24], 1
    mov dword [rsp + 28], 12         ; new_id = 12 (wl_seat)
    mov rdx, 32
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall
.cap_no_seat:
    ; Optional decoration manager. We draw our own title bar, so ask for
    ; client-side mode (1) instead of server-side (2), which double-drew.
    mov eax, dword [rsp + 2044]
    test eax, eax
    jz .cap_no_server_decorations

    mov r8d, 12
    cmp dword [rsp + 4000], 0
    je .cap_deco_ids
    mov r8d, 13
.cap_deco_ids:
    lea r9d, [r8 + 1]

    mov dword [rsp], 2
    mov dword [rsp + 4], 0x00340000 ; len 52, wl_registry.bind
    mov dword [rsp + 8], eax
    mov dword [rsp + 12], 27
    mov dword [rsp + 16], 0x6764787A ; "zxdg"
    mov dword [rsp + 20], 0x6365645F ; "_dec"
    mov dword [rsp + 24], 0x7461726F ; "orat"
    mov dword [rsp + 28], 0x5F6E6F69 ; "ion_"
    mov dword [rsp + 32], 0x616E616D ; "mana"
    mov dword [rsp + 36], 0x5F726567 ; "ger_"
    mov dword [rsp + 40], 0x00003176 ; "v1"
    mov dword [rsp + 44], 1
    mov dword [rsp + 48], r8d
    mov rdx, 52
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_decoration_manager_v1.get_toplevel_decoration(new_id, toplevel=9)
    mov dword [rsp], r8d
    mov dword [rsp + 4], 0x00100001 ; len 16, opcode 1
    mov dword [rsp + 8], r9d
    mov dword [rsp + 12], 9
    mov rdx, 16
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_toplevel_decoration_v1.set_mode(client-side = 1)
    mov dword [rsp], r9d
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 1
    mov rdx, 12
    lea rsi, [rsp]
    mov rdi, r14
    mov rax, 1
    syscall

.cap_no_server_decorations:
    ; Next free client object id = 12 + seat + 2 * decoration objects.
    mov eax, 12
    cmp dword [rsp + 4000], 0
    je .cap_id_noseat
    inc eax
.cap_id_noseat:
    cmp dword [rsp + 2044], 0
    je .cap_id_nodeco
    add eax, 2
.cap_id_nodeco:
    mov dword [rsp + 4024], eax
    ; Initial xdg_surface commit: no buffer attached yet.
    mov dword [rsp], 7
    mov dword [rsp + 4], 0x00080006 ; len 8, wl_surface.commit
    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; STEP 7: Read Events until xdg_surface.configure (max 64 events bound)
    mov dword [rsp + 2012], 64

.wl_event_loop:
    dec dword [rsp + 2012]
    jz .err_no_configure_bars

    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7               ; sys_poll
    syscall
    cmp rax, 0
    jle .err_no_configure_bars

    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, 8
    jl .err_no_configure_bars

    mov ebx, dword [rsp]     ; sender obj id
    mov ecx, dword [rsp + 4] ; (len << 16) | opcode
    mov r15d, ecx
    shr r15d, 16             ; total msg length
    and ecx, 0xFFFF          ; opcode
    mov dword [rsp + 2032], ecx ; Preserve opcode across syscall

    sub r15d, 8
    js .err_no_configure_bars
    mov rdx, r15
    mov rsi, rsp
    mov rdi, r14
    mov rax, 0               ; sys_read
    syscall
    cmp rax, r15
    jl .err_no_configure_bars
    mov ecx, dword [rsp + 2032] ; Restore opcode after syscall

    cmp ebx, 1
    jne .chk_wm_base_ping_bars
    cmp ecx, 0
    je .err_display_error_bars

.chk_wm_base_ping_bars:
    cmp ebx, 6
    jne .chk_xdg_surf_evt
    cmp ecx, 0
    jne .chk_xdg_surf_evt

    mov eax, dword [rsp]     ; ping serial
    mov dword [rsp + 32], 6  ; obj 6
    mov dword [rsp + 36], 0x000C0003 ; len 12, opcode 3
    mov dword [rsp + 40], eax; serial
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_event_loop

.chk_xdg_surf_evt:
    cmp ebx, 8
    jne .chk_seat_evt
    cmp ecx, 0
    jne .wl_event_loop

    mov eax, dword [rsp]     ; configure serial

    mov dword [rsp + 32], 8  ; obj 8
    mov dword [rsp + 36], 0x000C0004 ; len 12, opcode 4
    mov dword [rsp + 40], eax; serial
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall

    jmp .wl_apply_cfg

.chk_seat_evt:
    cmp ebx, 9
    jne .chk_seat_evt2
    cmp ecx, 0
    jne .wl_event_loop
    ; xdg_toplevel.configure: width, height, states[]. Remember them for the
    ; next xdg_surface.configure and note whether we are maximised/fullscreen.
    mov eax, dword [rsp]
    mov dword [rsp + 4060], eax
    mov eax, dword [rsp + 4]
    mov dword [rsp + 4064], eax
    mov ecx, dword [rsp + 8]
    shr ecx, 2
    cmp ecx, 16
    jle .tl7_n
    mov ecx, 16
.tl7_n:
    xor edx, edx
    lea rsi, [rsp + 12]
.tl7_loop:
    test ecx, ecx
    jz .tl7_done
    mov eax, dword [rsi]
    cmp eax, 1                       ; maximized
    je .tl7_max
    cmp eax, 2                       ; fullscreen
    jne .tl7_next
.tl7_max:
    mov edx, 1
.tl7_next:
    add rsi, 4
    dec ecx
    jmp .tl7_loop
.tl7_done:
    mov dword [rsp + 4048], edx
    jmp .wl_event_loop

.chk_seat_evt2:
    ; wl_seat.capabilities can arrive before the first configure; keep it.
    cmp ebx, 12
    jne .wl_event_loop
    cmp dword [rsp + 4000], 0
    je .wl_event_loop
    cmp ecx, 0
    jne .wl_event_loop
    mov eax, dword [rsp]
    mov dword [rsp + 4020], eax
    jmp .wl_event_loop

.wl_keep_open:
    ; Keep the Wayland window alive and process compositor events.
    mov dword [rsp + 2016], r14d
    mov word [rsp + 2020], 1
    mov word [rsp + 2022], 0
    lea rdi, [rsp + 2016]
    mov rsi, 1
    mov rdx, 1000
    mov rax, 7
    syscall
    cmp rax, 0
    je .wl_keep_open
    jl .wl_close_now

    ; Read the eight-byte Wayland message header.
    mov rdx, 8
    mov rsi, rsp
    mov rdi, r14
    xor eax, eax
    syscall
    cmp rax, 8
    jne .wl_close_now

    mov eax, dword [rsp]
    mov dword [rsp + 2040], eax ; Preserve sender object ID
    mov eax, dword [rsp + 4]
    mov ecx, eax
    and ecx, 0xFFFF
    mov dword [rsp + 2032], ecx ; Preserve opcode
    shr eax, 16
    sub eax, 8
    js .wl_close_now
    mov dword [rsp + 2044], eax ; Payload length

    ; Read the payload, if any.
    mov edx, eax
    mov rsi, rsp
    mov rdi, r14
    xor eax, eax
    syscall
    cmp eax, dword [rsp + 2044]
    jne .wl_close_now

    ; xdg_wm_base.ping: reply with pong using the same serial.
    cmp dword [rsp + 2040], 6
    jne .wl_check_close
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 4
    jne .wl_keep_open

    mov eax, dword [rsp]
    mov dword [rsp + 32], 6
    mov dword [rsp + 36], 0x000C0003
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov eax, 1
    syscall
    jmp .wl_keep_open

.wl_check_close:
    cmp dword [rsp + 2040], 8
    jne .wl_chk9
    cmp dword [rsp + 2032], 0        ; xdg_surface.configure
    jne .wl_keep_open
    mov eax, dword [rsp]
    mov dword [rsp + 32], 8
    mov dword [rsp + 36], 0x000C0004 ; len 12, xdg_surface.ack_configure
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_apply_cfg

.wl_chk9:
    cmp dword [rsp + 2040], 9
    jne .wl_check_seat
    cmp dword [rsp + 2032], 0
    jne .wl_chk_close_evt
    ; xdg_toplevel.configure: width, height, states[]. Remember them for the
    ; next xdg_surface.configure and note whether we are maximised/fullscreen.
    mov eax, dword [rsp]
    mov dword [rsp + 4060], eax
    mov eax, dword [rsp + 4]
    mov dword [rsp + 4064], eax
    mov ecx, dword [rsp + 8]
    shr ecx, 2
    cmp ecx, 16
    jle .tlk_n
    mov ecx, 16
.tlk_n:
    xor edx, edx
    lea rsi, [rsp + 12]
.tlk_loop:
    test ecx, ecx
    jz .tlk_done
    mov eax, dword [rsi]
    cmp eax, 1                       ; maximized
    je .tlk_max
    cmp eax, 2                       ; fullscreen
    jne .tlk_next
.tlk_max:
    mov edx, 1
.tlk_next:
    add rsi, 4
    dec ecx
    jmp .tlk_loop
.tlk_done:
    mov dword [rsp + 4048], edx
    jmp .wl_keep_open

.wl_chk_close_evt:
    ; xdg_toplevel.close is opcode 1 (opcode 0 is configure).
    cmp dword [rsp + 2032], 1
    jne .wl_keep_open
    cmp dword [rsp + 2044], 0
    jne .wl_keep_open

.wl_close_now:
    jmp .win_close_cleanup

.wl_check_seat:
    ; wl_seat.capabilities (object 12, opcode 0): create the pointer once.
    mov eax, dword [rsp + 2040]
    cmp eax, 12
    jne .wl_check_ptr
    cmp dword [rsp + 4000], 0
    je .wl_keep_open
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 4
    jl .wl_keep_open
    mov eax, dword [rsp]
    mov dword [rsp + 4020], eax

.wl_ptr_try:
    cmp dword [rsp + 4008], 0
    jne .wl_keep_open
    test dword [rsp + 4020], 1       ; WL_SEAT_CAPABILITY_POINTER
    jz .wl_keep_open
    mov eax, dword [rsp + 4024]      ; take the next free object id
    inc dword [rsp + 4024]
    mov dword [rsp + 4008], eax
    mov dword [rsp + 32], 12
    mov dword [rsp + 36], 0x000C0000 ; len 12, wl_seat.get_pointer
    mov dword [rsp + 40], eax
    mov rdx, 12
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_check_ptr:
    ; eax = sender object id
    mov ecx, dword [rsp + 4008]
    test ecx, ecx
    jz .wl_keep_open
    cmp eax, ecx
    jne .wl_keep_open
    mov ecx, dword [rsp + 2032]
    cmp ecx, 0
    je .wl_ptr_enter
    cmp ecx, 2
    je .wl_ptr_motion
    cmp ecx, 3
    je .wl_ptr_button
    jmp .wl_keep_open

.wl_ptr_enter:                       ; serial, surface, x, y (24.8 fixed)
    mov eax, dword [rsp + 8]
    sar eax, 8
    mov dword [rsp + 4012], eax
    mov eax, dword [rsp + 12]
    sar eax, 8
    mov dword [rsp + 4016], eax
    jmp .wl_keep_open

.wl_ptr_motion:                      ; time, x, y (24.8 fixed)
    mov eax, dword [rsp + 4]
    sar eax, 8
    mov dword [rsp + 4012], eax
    mov eax, dword [rsp + 8]
    sar eax, 8
    mov dword [rsp + 4016], eax
    jmp .wl_keep_open

.wl_ptr_button:                      ; serial, time, button, state
    cmp dword [rsp + 12], 1          ; pressed only
    jne .wl_keep_open
    mov eax, dword [rsp + 8]
    cmp eax, 0x110                   ; BTN_LEFT
    je .wl_btn_left
    cmp eax, 0x111                   ; BTN_RIGHT
    je .wl_btn_right
    jmp .wl_keep_open

.wl_btn_left:
    cmp dword [rsp + 4048], 0        ; maximised: no edge resizing
    jne .wl_no_edges
    ; 6 px border: build xdg_toplevel.resize edge mask (1 T, 2 B, 4 L, 8 R).
    xor ecx, ecx
    mov eax, dword [rsp + 4012]
    cmp eax, 6
    jge .wl_e1
    or ecx, 4
.wl_e1:
    mov edx, dword [rsp + 4040]
    sub edx, 6
    cmp eax, edx
    jl .wl_e2
    or ecx, 8
.wl_e2:
    mov eax, dword [rsp + 4016]
    cmp eax, 6
    jge .wl_e3
    or ecx, 1
.wl_e3:
    mov edx, dword [rsp + 4044]
    sub edx, 6
    cmp eax, edx
    jl .wl_e4
    or ecx, 2
.wl_e4:
    test ecx, ecx
    jz .wl_no_edges
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00140006 ; len 20, xdg_toplevel.resize
    mov dword [rsp + 40], 12         ; seat
    mov dword [rsp + 44], eax
    mov dword [rsp + 48], ecx
    mov rdx, 20
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_no_edges:
    mov eax, dword [rsp + 4016]      ; y: only the 24 px title bar counts
    cmp eax, 24
    jae .wl_keep_open
    mov edx, dword [rsp + 4012]
    mov ecx, dword [rsp + 4040]
    sub ecx, edx                     ; distance from the right edge
    cmp ecx, 54
    jg .wl_do_move                   ; bare title bar
    cmp ecx, 38
    jg .win_close_cleanup            ; red: close
    cmp ecx, 22
    jg .wl_do_minimize               ; yellow: minimise
    cmp ecx, 6
    jg .wl_do_maxtoggle              ; green: maximise / restore

.wl_do_move:
    mov eax, dword [rsp + 4]         ; press time (ms): double click?
    mov edx, eax
    sub edx, dword [rsp + 4076]
    cmp dword [rsp + 4076], 0
    je .wl_dc_first
    cmp edx, 350
    ja .wl_dc_first
    mov dword [rsp + 4076], 0
    jmp .wl_do_maxtoggle
.wl_dc_first:
    mov dword [rsp + 4076], eax
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00100005 ; len 16, xdg_toplevel.move
    mov dword [rsp + 40], 12         ; seat
    mov dword [rsp + 44], eax
    mov rdx, 16
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_do_maxtoggle:
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00080009 ; len 8, xdg_toplevel.set_maximized
    cmp dword [rsp + 4048], 0
    je .wl_mt_send
    mov dword [rsp + 36], 0x0008000A ; unset_maximized
.wl_mt_send:
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_do_minimize:
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x0008000D ; len 8, xdg_toplevel.set_minimized
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_btn_right:
    mov eax, dword [rsp + 4016]
    cmp eax, 24
    jae .wl_keep_open
    mov eax, dword [rsp]             ; button serial
    mov dword [rsp + 32], 9
    mov dword [rsp + 36], 0x00180004 ; len 24, xdg_toplevel.show_window_menu
    mov dword [rsp + 40], 12
    mov dword [rsp + 44], eax
    mov eax, dword [rsp + 4012]
    mov dword [rsp + 48], eax
    mov eax, dword [rsp + 4016]
    mov dword [rsp + 52], eax
    mov rdx, 24
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    jmp .wl_keep_open

.wl_apply_cfg:
    ; Choose the new size: compositor's if given, else the remembered floating
    ; size. Floating sizes are remembered only while not maximised.
    mov eax, dword [rsp + 4060]
    mov edx, dword [rsp + 4064]
    test eax, eax
    jz .ac_float
    test edx, edx
    jz .ac_float
    cmp dword [rsp + 4048], 0
    jne .ac_have
    mov dword [rsp + 4052], eax
    mov dword [rsp + 4056], edx
    jmp .ac_have
.ac_float:
    mov eax, dword [rsp + 4052]
    mov edx, dword [rsp + 4056]
.ac_have:
    cmp eax, 160
    jge .ac_w1
    mov eax, 160
.ac_w1:
    cmp eax, 3840                    ; shm pool holds at most 3840x2160
    jle .ac_w2
    mov eax, 3840
.ac_w2:
    cmp edx, 80
    jge .ac_h1
    mov edx, 80
.ac_h1:
    cmp edx, 2160
    jle .ac_h2
    mov edx, 2160
.ac_h2:
    cmp eax, dword [rsp + 4040]
    jne .ac_resize
    cmp edx, dword [rsp + 4044]
    je .ac_attach
.ac_resize:
    mov dword [rsp + 4040], eax
    mov dword [rsp + 4044], edx
    mov ecx, dword [rsp + 4024]      ; new wl_buffer id
    inc dword [rsp + 4024]
    mov dword [rsp + 4080], ecx
    mov dword [rsp + 32], 10         ; wl_shm_pool.create_buffer
    mov dword [rsp + 36], 0x00200000
    mov dword [rsp + 40], ecx
    mov dword [rsp + 44], 0          ; offset
    mov dword [rsp + 48], eax        ; width
    mov dword [rsp + 52], edx        ; height
    mov r8d, eax
    shl r8d, 2
    mov dword [rsp + 56], r8d        ; stride
    mov dword [rsp + 60], 0          ; ARGB8888
    mov rdx, 32
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 4036], 1        ; redraw, then continue at ret_resize
    jmp .redraw
.redraw_ret_resize:
    mov eax, dword [rsp + 4068]
    mov dword [rsp + 4072], eax      ; old buffer: destroy after commit
    mov eax, dword [rsp + 4080]
    mov dword [rsp + 4068], eax
.ac_attach:
    mov eax, dword [rsp + 4068]
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00140001 ; len 20, wl_surface.attach
    mov dword [rsp + 40], eax
    mov dword [rsp + 44], 0
    mov dword [rsp + 48], 0
    mov rdx, 20
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00180002 ; len 24, wl_surface.damage
    mov dword [rsp + 40], 0
    mov dword [rsp + 44], 0
    mov eax, dword [rsp + 4040]
    mov dword [rsp + 48], eax
    mov eax, dword [rsp + 4044]
    mov dword [rsp + 52], eax
    mov rdx, 24
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00080006 ; len 8, wl_surface.commit
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov eax, dword [rsp + 4072]
    test eax, eax
    jz .ac_done
    mov dword [rsp + 32], eax        ; wl_buffer.destroy for the old buffer
    mov dword [rsp + 36], 0x00080000
    mov rdx, 8
    lea rsi, [rsp + 32]
    mov rdi, r14
    mov rax, 1
    syscall
    mov dword [rsp + 4072], 0
.ac_done:
    jmp .wl_ptr_try

%macro RECT 8
    mov r8, %1
    add r8, %2
    mov r9, %3
    add r9, %4
    mov r10, %5
    add r10, %6
    mov r11, %7
    add r11, %8
    call .rd_rect
%endmacro

.rd_bars:
    ; ================= figure renderer (doubles, text, legend) =================
    mov r13, rsp                     ; slot base; helpers use call/ret
    mov r12, qword [rel .pf_state]
    test r12, r12
    jz .rd_bars_done
    mov rax, qword [r12 + 8]
    mov qword [r13 + 4100], rax
    test rax, rax
    jle .rd_bars_done
    mov qword [r13 + 4108], 0
    mov qword [r13 + 4116], 0
    movsxd rax, dword [r13 + 4040]
    mov qword [r13 + 4124], rax
    movsxd rax, dword [r13 + 4044]
    mov qword [r13 + 4132], rax
    movsd xmm0, [rel .rd_k + 80]
    movsd [r13 + 4140], xmm0
    movsd [r13 + 4148], xmm0
    movsd [r13 + 4156], xmm0
    movsd xmm0, [rel .rd_k + 88]
    movsd [r13 + 4164], xmm0
    movsd [r13 + 4172], xmm0
    movsd [r13 + 4180], xmm0
    xor eax, eax
    mov qword [r13 + 4188], rax
    mov qword [r13 + 4196], rax
    mov qword [r13 + 4204], rax
    mov qword [r13 + 4212], rax
    mov qword [r13 + 4220], rax
    mov qword [r13 + 4228], rax
    mov qword [r13 + 4236], rax
    mov qword [r13 + 4244], rax
    mov qword [r13 + 4252], rax
    mov qword [r13 + 4260], 0
    call .rd_sload
    mov rax, qword [r13 + 4268]
    cmp rax, 7
    je .rd_pie
    cmp rax, 8
    je .rd_pie

    ; ---------- pass 1: data ranges ----------
    mov qword [r13 + 4260], 0
.rg_series:
    mov rax, qword [r13 + 4260]
    cmp rax, qword [r13 + 4100]
    jge .rg_done
    call .rd_sload
    mov rax, qword [r13 + 4268]
    cmp rax, 0
    je .rg_bars
    cmp rax, 10
    je .rg_barh
    cmp rax, 6
    je .rg_hist
    cmp rax, 9
    je .rg_box
    cmp rax, 7
    jge .rg_next
    mov qword [r13 + 4276], 0
.rg_pts:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .rg_pts_done
    call .rd_getx
    call .rd_upx
    mov rcx, qword [r13 + 4276]
    call .rd_gety
    call .rd_upy
    inc qword [r13 + 4276]
    jmp .rg_pts
.rg_pts_done:
    mov rax, qword [r13 + 4268]
    cmp rax, 2
    je .rg_zero_y
    cmp rax, 5
    jne .rg_next
.rg_zero_y:
    xorpd xmm0, xmm0
    call .rd_upy
    jmp .rg_next
.rg_bars:
    mov qword [r13 + 4188], 1
    mov qword [r13 + 4236], 1
    mov rax, qword [r13 + 4284]
    cmp rax, qword [r13 + 4220]
    jle .rg_b1
    mov qword [r13 + 4220], rax
.rg_b1:
    xorpd xmm0, xmm0
    call .rd_upy
    mov qword [r13 + 4276], 0
.rg_b2:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .rg_next
    call .rd_gety
    call .rd_upy
    inc qword [r13 + 4276]
    jmp .rg_b2
.rg_barh:
    mov qword [r13 + 4204], 1
    mov qword [r13 + 4244], 1
    mov rax, qword [r13 + 4284]
    cmp rax, qword [r13 + 4220]
    jle .rg_h1
    mov qword [r13 + 4220], rax
.rg_h1:
    xorpd xmm0, xmm0
    call .rd_upx
    mov qword [r13 + 4276], 0
.rg_h2:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .rg_next
    call .rd_gety
    call .rd_upx
    inc qword [r13 + 4276]
    jmp .rg_h2
.rg_hist:
    mov qword [r13 + 4196], 1
    mov qword [r13 + 4276], 0
.rg_i1:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .rg_next
    call .rd_gety
    movsd xmm1, [r13 + 4156]
    minsd xmm1, xmm0
    movsd [r13 + 4156], xmm1
    movsd xmm1, [r13 + 4180]
    maxsd xmm1, xmm0
    movsd [r13 + 4180], xmm1
    inc qword [r13 + 4276]
    jmp .rg_i1
.rg_box:
    mov qword [r13 + 4212], 1
    mov qword [r13 + 4236], 1
    inc qword [r13 + 4228]
    mov qword [r13 + 4276], 0
.rg_x1:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .rg_next
    call .rd_gety
    call .rd_upy
    inc qword [r13 + 4276]
    jmp .rg_x1
.rg_next:
    inc qword [r13 + 4260]
    jmp .rg_series
.rg_done:

    ; ---- histogram binning (10 shared bins; counts live in the series X area) ----
    cmp qword [r13 + 4196], 0
    je .rg_nohist
    movsd xmm0, [r13 + 4180]
    ucomisd xmm0, [r13 + 4156]
    ja .rg_hrange
    movsd xmm1, [r13 + 4156]
    subsd xmm1, [rel .rd_k + 8]
    movsd [r13 + 4156], xmm1
    addsd xmm0, [rel .rd_k + 8]
    movsd [r13 + 4180], xmm0
.rg_hrange:
    movsd xmm0, [r13 + 4180]
    subsd xmm0, [r13 + 4156]
    movsd [r13 + 4292], xmm0
    xorpd xmm0, xmm0
    movsd [r13 + 4300], xmm0
    mov qword [r13 + 4260], 0
.hb_series:
    mov rax, qword [r13 + 4260]
    cmp rax, qword [r13 + 4100]
    jge .hb_done
    call .rd_sload
    cmp qword [r13 + 4268], 6
    jne .hb_next
    mov rdi, qword [r13 + 4308]
    xorpd xmm0, xmm0
    xor ecx, ecx
.hb_z:
    movsd [rdi + rcx*8], xmm0
    inc ecx
    cmp ecx, 10
    jl .hb_z
    mov qword [r13 + 4276], 0
.hb_v:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .hb_maxc
    call .rd_gety
    subsd xmm0, [r13 + 4156]
    mulsd xmm0, [rel .rd_k + 48]
    divsd xmm0, [r13 + 4292]
    cvttsd2si rax, xmm0
    cmp rax, 0
    jge .hb_lo
    xor eax, eax
.hb_lo:
    cmp rax, 9
    jle .hb_hi
    mov eax, 9
.hb_hi:
    mov rdi, qword [r13 + 4308]
    movsd xmm1, [rdi + rax*8]
    addsd xmm1, [rel .rd_k + 16]
    movsd [rdi + rax*8], xmm1
    inc qword [r13 + 4276]
    jmp .hb_v
.hb_maxc:
    mov rdi, qword [r13 + 4308]
    xor ecx, ecx
.hb_m:
    movsd xmm0, [rdi + rcx*8]
    movsd xmm1, [r13 + 4300]
    maxsd xmm1, xmm0
    movsd [r13 + 4300], xmm1
    inc ecx
    cmp ecx, 10
    jl .hb_m
.hb_next:
    inc qword [r13 + 4260]
    jmp .hb_series
.hb_done:
    movsd xmm0, [r13 + 4156]
    call .rd_upx
    movsd xmm0, [r13 + 4180]
    call .rd_upx
    xorpd xmm0, xmm0
    call .rd_upy
    movsd xmm0, [r13 + 4300]
    call .rd_upy
.rg_nohist:
    cmp qword [r13 + 4188], 0
    je .rg_nocatb
    movsd xmm0, [rel .rd_k + 96]
    call .rd_upx
    cvtsi2sd xmm0, qword [r13 + 4220]
    subsd xmm0, [rel .rd_k + 8]
    call .rd_upx
.rg_nocatb:
    cmp qword [r13 + 4212], 0
    je .rg_nocatx
    movsd xmm0, [rel .rd_k + 8]
    call .rd_upx
    cvtsi2sd xmm0, qword [r13 + 4228]
    addsd xmm0, [rel .rd_k + 8]
    call .rd_upx
.rg_nocatx:
    cmp qword [r13 + 4204], 0
    je .rg_nocath
    movsd xmm0, [rel .rd_k + 96]
    call .rd_upy
    cvtsi2sd xmm0, qword [r13 + 4220]
    subsd xmm0, [rel .rd_k + 8]
    call .rd_upy
.rg_nocath:

    ; ---- degenerate ranges, 5 % padding, sticky zero, user limits ----
    movsd xmm0, [r13 + 4164]
    ucomisd xmm0, [r13 + 4140]
    ja .pd_x_ok
    movsd xmm1, [r13 + 4140]
    subsd xmm1, [rel .rd_k + 8]
    movsd [r13 + 4140], xmm1
    addsd xmm0, [rel .rd_k + 8]
    movsd [r13 + 4164], xmm0
.pd_x_ok:
    movsd xmm0, [r13 + 4172]
    ucomisd xmm0, [r13 + 4148]
    ja .pd_y_ok
    movsd xmm1, [r13 + 4148]
    subsd xmm1, [rel .rd_k + 8]
    movsd [r13 + 4148], xmm1
    addsd xmm0, [rel .rd_k + 8]
    movsd [r13 + 4172], xmm0
.pd_y_ok:
    ; sticky flags
    mov qword [r13 + 4316], 0
    mov qword [r13 + 4324], 0
    xorpd xmm2, xmm2
    cmp qword [r13 + 4204], 0
    je .pd_st1
    ucomisd xmm2, [r13 + 4140]
    jne .pd_st1
    mov qword [r13 + 4316], 1
.pd_st1:
    mov rax, qword [r13 + 4188]
    or rax, qword [r13 + 4196]
    jz .pd_st2
    ucomisd xmm2, [r13 + 4148]
    jne .pd_st2
    mov qword [r13 + 4324], 1
.pd_st2:
    cmp qword [r13 + 4236], 0
    jne .pd_px_done
    movsd xmm0, [r13 + 4164]
    subsd xmm0, [r13 + 4140]
    mulsd xmm0, [rel .rd_k + 56]
    movsd xmm1, [r13 + 4164]
    addsd xmm1, xmm0
    movsd [r13 + 4164], xmm1
    cmp qword [r13 + 4316], 0
    jne .pd_px_done
    movsd xmm1, [r13 + 4140]
    subsd xmm1, xmm0
    movsd [r13 + 4140], xmm1
.pd_px_done:
    cmp qword [r13 + 4244], 0
    jne .pd_py_done
    movsd xmm0, [r13 + 4172]
    subsd xmm0, [r13 + 4148]
    mulsd xmm0, [rel .rd_k + 56]
    movsd xmm1, [r13 + 4172]
    addsd xmm1, xmm0
    movsd [r13 + 4172], xmm1
    cmp qword [r13 + 4324], 0
    jne .pd_py_done
    movsd xmm1, [r13 + 4148]
    subsd xmm1, xmm0
    movsd [r13 + 4148], xmm1
.pd_py_done:
    cmp qword [r12 + 24], 0
    je .pd_nxl
    movsd xmm0, [r12 + 32]
    movsd [r13 + 4140], xmm0
    movsd xmm0, [r12 + 40]
    movsd [r13 + 4164], xmm0
.pd_nxl:
    cmp qword [r12 + 48], 0
    je .pd_nyl
    movsd xmm0, [r12 + 56]
    movsd [r13 + 4148], xmm0
    movsd xmm0, [r12 + 64]
    movsd [r13 + 4172], xmm0
.pd_nyl:
    movsd xmm0, [r13 + 4164]
    ucomisd xmm0, [r13 + 4140]
    ja .pd_x2
    addsd xmm0, [rel .rd_k + 16]
    movsd [r13 + 4164], xmm0
.pd_x2:
    movsd xmm0, [r13 + 4172]
    ucomisd xmm0, [r13 + 4148]
    ja .pd_y2
    addsd xmm0, [rel .rd_k + 16]
    movsd [r13 + 4172], xmm0
.pd_y2:

    ; ---------- layout, part 1: vertical ----------
    mov rax, 34
    cmp byte [r12 + 128], 0
    je .ly_t
    add rax, 22
.ly_t:
    mov qword [r13 + 4332], rax
    mov rcx, 32                      ; 4 tick + 14 label + 4 gap + 10 margin
    cmp byte [r12 + 256], 0
    je .ly_b
    add rcx, 18
.ly_b:
    movsxd rdx, dword [r13 + 4044]
    sub rdx, rcx
    mov qword [r13 + 4340], rdx
    sub rdx, rax
    cmp rdx, 20
    jge .ly_ph
    mov edx, 20
    add rdx, rax
    mov qword [r13 + 4340], rdx
    mov edx, 20
.ly_ph:
    mov qword [r13 + 4348], rdx

    ; ---------- y ticks (numeric, or categories for barh) ----------
    cmp qword [r13 + 4244], 0
    jne .yt_cat
    mov rax, qword [r13 + 4348]
    xor edx, edx
    mov ecx, 36
    div rcx
    cmp rax, 3
    jge .yt_n1
    mov eax, 3
.yt_n1:
    cmp rax, 8
    jle .yt_n2
    mov eax, 8
.yt_n2:
    mov esi, eax
    movsd xmm0, [r13 + 4148]
    movsd xmm1, [r13 + 4172]
    lea rdi, [r13 + 6200]
    call .rd_nice
    mov qword [r13 + 4356], rcx
    mov qword [r13 + 4364], rax
    ; widest label
    mov qword [r13 + 4372], 0
    mov qword [r13 + 4276], 0
.yt_w:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4356]
    jge .yt_wdone
    lea rax, [r13 + 6200]
    movsd xmm0, [rax + rcx*8]
    mov edi, dword [r13 + 4364]
    call .rd_fmt
    cmp rax, qword [r13 + 4372]
    jle .yt_w2
    mov qword [r13 + 4372], rax
.yt_w2:
    inc qword [r13 + 4276]
    jmp .yt_w
.yt_wdone:
    mov rax, qword [r13 + 4372]
    mov qword [r13 + 4380], rax
    jmp .ly_h
.yt_cat:
    ; widest category label
    mov qword [r13 + 4372], 0
    xor ecx, ecx
.yc_w:
    cmp rcx, qword [r13 + 4220]
    jge .yc_wdone
    mov qword [r13 + 4276], rcx
    xor edx, edx
    call .rd_catlabel
    call .rd_strlen
    cmp rax, qword [r13 + 4372]
    jle .yc_w2
    mov qword [r13 + 4372], rax
.yc_w2:
    mov rcx, qword [r13 + 4276]
    inc rcx
    jmp .yc_w
.yc_wdone:
    mov rax, qword [r13 + 4372]
    mov qword [r13 + 4380], rax
.ly_h:
    ; ---------- layout, part 2: horizontal ----------
    mov rax, qword [r13 + 4380]
    imul rax, rax, 7
    add rax, 14                      ; tick + gap + margin
    cmp byte [r12 + 320], 0
    je .ly_l
    add rax, 18
.ly_l:
    mov qword [r13 + 4388], rax
    movsxd rdx, dword [r13 + 4040]
    sub rdx, 16
    mov qword [r13 + 4396], rdx
    sub rdx, rax
    cmp rdx, 20
    jge .ly_pw
    mov edx, 20
    add rdx, rax
    mov qword [r13 + 4396], rdx
    mov edx, 20
.ly_pw:
    mov qword [r13 + 4404], rdx

    ; ---------- x ticks ----------
    cmp qword [r13 + 4236], 0
    jne .xt_done
    mov rax, qword [r13 + 4404]
    xor edx, edx
    mov ecx, 64
    div rcx
    cmp rax, 3
    jge .xt_n1
    mov eax, 3
.xt_n1:
    cmp rax, 8
    jle .xt_n2
    mov eax, 8
.xt_n2:
    mov esi, eax
    movsd xmm0, [r13 + 4140]
    movsd xmm1, [r13 + 4164]
    lea rdi, [r13 + 6000]
    call .rd_nice
    mov qword [r13 + 4412], rcx
    mov qword [r13 + 4420], rax
.xt_done:

    ; ---------- data -> pixel scale factors ----------
    mov rax, qword [r13 + 4404]
    dec rax
    cvtsi2sd xmm0, rax
    movsd xmm1, [r13 + 4164]
    subsd xmm1, [r13 + 4140]
    divsd xmm0, xmm1
    movsd [r13 + 4428], xmm0
    cvtsi2sd xmm0, qword [r13 + 4388]
    movsd [r13 + 4436], xmm0
    mov rax, qword [r13 + 4348]
    dec rax
    cvtsi2sd xmm0, rax
    movsd xmm1, [r13 + 4172]
    subsd xmm1, [r13 + 4148]
    divsd xmm0, xmm1
    movsd [r13 + 4444], xmm0
    mov rax, qword [r13 + 4340]
    dec rax
    cvtsi2sd xmm0, rax
    movsd [r13 + 4452], xmm0

    jmp .rd_draw
.rd_draw:
    ; ---------- clip to the plot area, draw grid ----------
    mov rax, qword [r13 + 4388]
    mov qword [r13 + 4108], rax
    mov rax, qword [r13 + 4396]
    mov qword [r13 + 4124], rax
    mov rax, qword [r13 + 4332]
    mov qword [r13 + 4116], rax
    mov rax, qword [r13 + 4340]
    mov qword [r13 + 4132], rax
    cmp qword [r12 + 16], 0          ; grid(0) turns it off
    jne .dr_nogrid
    mov dword [r13 + 4460], 0xFFE0E0E0
    cmp qword [r13 + 4244], 0
    jne .dg_x
    mov qword [r13 + 4276], 0
.dg_yl:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4356]
    jge .dg_x
    lea rax, [r13 + 6200]
    movsd xmm0, [rax + rcx*8]
    call .rd_my
    mov qword [r13 + 4468], rax
    RECT [r13 + 4388], 0, [r13 + 4468], 0, [r13 + 4396], 0, [r13 + 4468], 1
    inc qword [r13 + 4276]
    jmp .dg_yl
.dg_x:
    cmp qword [r13 + 4236], 0
    jne .dr_nogrid
    mov qword [r13 + 4276], 0
.dg_xl:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4412]
    jge .dr_nogrid
    lea rax, [r13 + 6000]
    movsd xmm0, [rax + rcx*8]
    call .rd_mx
    mov qword [r13 + 4468], rax
    RECT [r13 + 4468], 0, [r13 + 4332], 0, [r13 + 4468], 1, [r13 + 4340], 0
    inc qword [r13 + 4276]
    jmp .dg_xl
.dr_nogrid:

    ; ---------- how many bar-like series share a category slot ----------
    mov qword [r13 + 4476], 0
    mov qword [r13 + 4484], 0
    mov qword [r13 + 4492], 0
    xor ecx, ecx
.dk:
    cmp rcx, qword [r13 + 4100]
    jge .dk_done
    imul rax, rcx, 128
    mov rax, qword [r12 + rax + 1536]
    cmp rax, 0
    jne .dk1
    inc qword [r13 + 4476]
.dk1:
    cmp rax, 10
    jne .dk2
    inc qword [r13 + 4484]
.dk2:
    cmp rax, 6
    jne .dk3
    inc qword [r13 + 4492]
.dk3:
    inc rcx
    jmp .dk
.dk_done:
    mov qword [r13 + 4500], 0
    mov qword [r13 + 4508], 0
    mov qword [r13 + 4516], 0
    mov qword [r13 + 4524], 0
    mov qword [r13 + 4260], 0
.ds_loop:
    mov rax, qword [r13 + 4260]
    cmp rax, qword [r13 + 4100]
    jge .ds_done
    call .rd_sload
    mov rax, qword [r13 + 4260]
    xor edx, edx
    mov rcx, 10
    div rcx
    lea rax, [rel .rd_tab10]
    mov eax, dword [rax + rdx*4]
    mov dword [r13 + 4532], eax
    mov dword [r13 + 4540], 0
    mov rax, qword [r13 + 4268]
    cmp rax, 0
    je .ds_bars
    cmp rax, 10
    je .ds_barh
    cmp rax, 6
    je .ds_hist
    cmp rax, 9
    je .ds_box
    cmp rax, 7
    jge .ds_next
    call .rd_points
    mov rax, qword [r13 + 4268]
    cmp rax, 1
    je .ds_line
    cmp rax, 2
    je .ds_area
    cmp rax, 3
    je .ds_scatter
    cmp rax, 4
    je .ds_step
    cmp rax, 5
    je .ds_stem
    jmp .ds_next
.ds_next:
    inc qword [r13 + 4260]
    jmp .ds_loop

.ds_line:
    call .rd_polyline
    jmp .ds_next

.ds_scatter:
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    mov qword [r13 + 4548], 3
    mov qword [r13 + 4276], 0
.sc_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .ds_next
    mov rax, qword [r13 + 8000 + rcx*8]
    mov qword [r13 + 4556], rax
    mov rax, qword [r13 + 16400 + rcx*8]
    mov qword [r13 + 4564], rax
    call .rd_disc
    inc qword [r13 + 4276]
    jmp .sc_l

.ds_step:                            ; matplotlib where='pre'
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    mov qword [r13 + 4276], 1
.st_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .ds_next
    mov rax, qword [r13 + 8000 + rcx*8 - 8]
    mov qword [r13 + 4572], rax
    mov qword [r13 + 4580], rax
    mov rax, qword [r13 + 16400 + rcx*8 - 8]
    mov qword [r13 + 4588], rax
    mov rax, qword [r13 + 16400 + rcx*8]
    mov qword [r13 + 4596], rax
    call .rd_line
    mov rcx, qword [r13 + 4276]
    mov rax, qword [r13 + 8000 + rcx*8 - 8]
    mov qword [r13 + 4572], rax
    mov rax, qword [r13 + 8000 + rcx*8]
    mov qword [r13 + 4580], rax
    mov rax, qword [r13 + 16400 + rcx*8]
    mov qword [r13 + 4588], rax
    mov qword [r13 + 4596], rax
    call .rd_line
    inc qword [r13 + 4276]
    jmp .st_l

.ds_stem:
    xorpd xmm0, xmm0
    call .rd_my
    mov qword [r13 + 4604], rax
    mov dword [r13 + 4460], 0xFFD62728
    mov rcx, qword [r13 + 4284]
    dec rcx
    RECT [r13 + 8000], 0, [r13 + 4604], 0, [r13 + 8000 + rcx*8], 1, [r13 + 4604], 1
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    mov qword [r13 + 4548], 3
    mov qword [r13 + 4276], 0
.sm_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .ds_next
    mov rax, qword [r13 + 8000 + rcx*8]
    mov qword [r13 + 4572], rax
    mov qword [r13 + 4580], rax
    mov qword [r13 + 4556], rax
    mov rax, qword [r13 + 4604]
    mov qword [r13 + 4588], rax
    mov rax, qword [r13 + 16400 + rcx*8]
    mov qword [r13 + 4596], rax
    mov qword [r13 + 4564], rax
    call .rd_line
    call .rd_disc
    inc qword [r13 + 4276]
    jmp .sm_l

.ds_area:
    xorpd xmm0, xmm0
    call .rd_my
    mov qword [r13 + 4604], rax
    mov dword [r13 + 4540], 90
    mov qword [r13 + 4276], 0
.ar_seg:
    mov rdx, qword [r13 + 4276]
    inc rdx
    cmp rdx, qword [r13 + 4284]
    jge .ar_done
    dec rdx
    mov rax, qword [r13 + 8000 + rdx*8]
    mov qword [r13 + 4572], rax
    mov qword [r13 + 4612], rax
    mov rax, qword [r13 + 8000 + rdx*8 + 8]
    mov qword [r13 + 4620], rax
    mov rax, qword [r13 + 16400 + rdx*8]
    mov qword [r13 + 4628], rax
    mov rax, qword [r13 + 16400 + rdx*8 + 8]
    sub rax, qword [r13 + 4628]
    mov qword [r13 + 4636], rax
    mov rax, qword [r13 + 4620]
    sub rax, qword [r13 + 4572]
    jle .ar_next
    mov qword [r13 + 4580], rax
.ar_col:
    mov rax, qword [r13 + 4612]
    cmp rax, qword [r13 + 4620]
    jge .ar_next
    sub rax, qword [r13 + 4572]
    imul rax, qword [r13 + 4636]
    cqo
    idiv qword [r13 + 4580]
    add rax, qword [r13 + 4628]
    mov r9, rax
    mov r11, qword [r13 + 4604]
    cmp r9, r11
    jle .ar_ord
    xchg r9, r11
.ar_ord:
    inc r11
    mov r8, qword [r13 + 4612]
    mov r10, r8
    inc r10
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    call .rd_rect_a
    inc qword [r13 + 4612]
    jmp .ar_col
.ar_next:
    inc qword [r13 + 4276]
    jmp .ar_seg
.ar_done:
    mov dword [r13 + 4540], 0
    call .rd_polyline
    jmp .ds_next

; ---------------- vertical bars ----------------
.ds_bars:
    cvtsi2sd xmm1, qword [r13 + 4476]
    movsd xmm0, [rel .rd_k + 72]
    addsd xmm0, xmm0
    divsd xmm0, xmm1
    movsd [r13 + 4644], xmm0
    cvtsi2sd xmm1, qword [r13 + 4500]
    mulsd xmm1, xmm0
    subsd xmm1, [rel .rd_k + 72]
    movsd [r13 + 4652], xmm1
    xorpd xmm0, xmm0
    call .rd_my
    mov qword [r13 + 4604], rax
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    mov qword [r13 + 4276], 0
.db_c:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .db_done
    cvtsi2sd xmm0, rcx
    addsd xmm0, [r13 + 4652]
    movsd [r13 + 4628], xmm0
    call .rd_mx
    mov qword [r13 + 4612], rax
    movsd xmm0, [r13 + 4628]
    addsd xmm0, [r13 + 4644]
    call .rd_mx
    mov qword [r13 + 4620], rax
    mov rax, qword [r13 + 4612]
    cmp qword [r13 + 4620], rax
    jg .db_w
    lea rcx, [rax + 1]
    mov qword [r13 + 4620], rcx
.db_w:
    mov rcx, qword [r13 + 4276]
    call .rd_gety
    call .rd_my
    mov r9, rax
    mov r11, qword [r13 + 4604]
    cmp r9, r11
    jle .db_o
    xchg r9, r11
.db_o:
    inc r11
    mov r8, qword [r13 + 4612]
    mov r10, qword [r13 + 4620]
    call .rd_rect
    inc qword [r13 + 4276]
    jmp .db_c
.db_done:
    inc qword [r13 + 4500]
    jmp .ds_next

; ---------------- horizontal bars ----------------
.ds_barh:
    cvtsi2sd xmm1, qword [r13 + 4484]
    movsd xmm0, [rel .rd_k + 72]
    addsd xmm0, xmm0
    divsd xmm0, xmm1
    movsd [r13 + 4644], xmm0
    cvtsi2sd xmm1, qword [r13 + 4508]
    mulsd xmm1, xmm0
    subsd xmm1, [rel .rd_k + 72]
    movsd [r13 + 4652], xmm1
    xorpd xmm0, xmm0
    call .rd_mx
    mov qword [r13 + 4604], rax
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    mov qword [r13 + 4276], 0
.dh_c:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .dh_done
    cvtsi2sd xmm0, rcx
    addsd xmm0, [r13 + 4652]
    movsd [r13 + 4628], xmm0
    call .rd_my                       ; bottom edge (larger pixel y)
    mov qword [r13 + 4612], rax
    movsd xmm0, [r13 + 4628]
    addsd xmm0, [r13 + 4644]
    call .rd_my                       ; top edge
    mov qword [r13 + 4620], rax
    mov rax, qword [r13 + 4620]
    cmp qword [r13 + 4612], rax
    jg .dh_w
    lea rcx, [rax + 1]
    mov qword [r13 + 4612], rcx
.dh_w:
    mov rcx, qword [r13 + 4276]
    call .rd_gety
    call .rd_mx
    mov r8, rax
    mov r10, qword [r13 + 4604]
    cmp r8, r10
    jle .dh_o
    xchg r8, r10
.dh_o:
    inc r10
    mov r9, qword [r13 + 4620]
    mov r11, qword [r13 + 4612]
    call .rd_rect
    inc qword [r13 + 4276]
    jmp .dh_c
.dh_done:
    inc qword [r13 + 4508]
    jmp .ds_next

; ---------------- histogram ----------------
.ds_hist:
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    cmp qword [r13 + 4492], 1
    jle .hs_go
    mov dword [r13 + 4540], 150
.hs_go:
    mov qword [r13 + 4276], 0
.hs_b:
    mov rcx, qword [r13 + 4276]
    cmp rcx, 10
    jge .hs_done
    cvtsi2sd xmm0, rcx
    mulsd xmm0, [r13 + 4292]
    divsd xmm0, [rel .rd_k + 48]
    addsd xmm0, [r13 + 4156]
    call .rd_mx
    mov qword [r13 + 4612], rax
    mov rcx, qword [r13 + 4276]
    inc rcx
    cvtsi2sd xmm0, rcx
    mulsd xmm0, [r13 + 4292]
    divsd xmm0, [rel .rd_k + 48]
    addsd xmm0, [r13 + 4156]
    call .rd_mx
    mov qword [r13 + 4620], rax
    mov rax, qword [r13 + 4620]
    sub rax, qword [r13 + 4612]
    cmp rax, 2
    jle .hs_n
    dec qword [r13 + 4620]
.hs_n:
    mov rax, qword [r13 + 4308]
    mov rcx, qword [r13 + 4276]
    movsd xmm0, [rax + rcx*8]
    call .rd_my
    mov r9, rax
    xorpd xmm0, xmm0
    call .rd_my
    mov r11, rax
    cmp r9, r11
    jle .hs_o
    xchg r9, r11
.hs_o:
    inc r11
    mov r8, qword [r13 + 4612]
    mov r10, qword [r13 + 4620]
    cmp dword [r13 + 4540], 0
    je .hs_op
    call .rd_rect_a
    jmp .hs_next
.hs_op:
    call .rd_rect
.hs_next:
    inc qword [r13 + 4276]
    jmp .hs_b
.hs_done:
    inc qword [r13 + 4516]
    jmp .ds_next

; ---------------- box plot (one box per series) ----------------
.ds_box:
    xor ecx, ecx
    mov rax, qword [r13 + 4660]
.bx_cp:
    cmp rcx, qword [r13 + 4284]
    jge .bx_sort
    movsd xmm0, [rax + rcx*8]
    movsd [r13 + 24800 + rcx*8], xmm0
    inc rcx
    jmp .bx_cp
.bx_sort:
    mov rcx, 1
.bx_i:
    cmp rcx, qword [r13 + 4284]
    jge .bx_sorted
    movsd xmm0, [r13 + 24800 + rcx*8]
    mov rdx, rcx
.bx_j:
    test rdx, rdx
    jle .bx_place
    movsd xmm1, [r13 + 24800 + rdx*8 - 8]
    ucomisd xmm1, xmm0
    jbe .bx_place
    movsd [r13 + 24800 + rdx*8], xmm1
    dec rdx
    jmp .bx_j
.bx_place:
    movsd [r13 + 24800 + rdx*8], xmm0
    inc rcx
    jmp .bx_i
.bx_sorted:
    movsd xmm0, [rel .rd_k + 104]
    call .rd_pct
    movsd [r13 + 4668], xmm0
    movsd xmm0, [rel .rd_k + 8]
    call .rd_pct
    movsd [r13 + 4676], xmm0
    movsd xmm0, [rel .rd_k + 104]
    movsd xmm1, [rel .rd_k + 8]
    addsd xmm0, xmm1
    call .rd_pct
    movsd [r13 + 4684], xmm0
    movsd xmm0, [r13 + 4684]
    subsd xmm0, [r13 + 4668]
    mulsd xmm0, [rel .rd_k + 120]
    movsd xmm1, [r13 + 4668]
    subsd xmm1, xmm0
    movsd [r13 + 4692], xmm1
    movsd xmm1, [r13 + 4684]
    addsd xmm1, xmm0
    movsd [r13 + 4700], xmm1
    movsd xmm0, [r13 + 4668]
    movsd [r13 + 4708], xmm0
    movsd xmm0, [r13 + 4684]
    movsd [r13 + 4716], xmm0
    xor ecx, ecx
.bx_w:
    cmp rcx, qword [r13 + 4284]
    jge .bx_wd
    movsd xmm0, [r13 + 24800 + rcx*8]
    ucomisd xmm0, [r13 + 4692]
    jb .bx_w2
    movsd xmm1, [r13 + 4708]
    minsd xmm1, xmm0
    movsd [r13 + 4708], xmm1
    ucomisd xmm0, [r13 + 4700]
    ja .bx_w2
    movsd xmm1, [r13 + 4716]
    maxsd xmm1, xmm0
    movsd [r13 + 4716], xmm1
.bx_w2:
    inc rcx
    jmp .bx_w
.bx_wd:
    cvtsi2sd xmm0, qword [r13 + 4524]
    addsd xmm0, [rel .rd_k + 16]
    movsd [r13 + 4724], xmm0
    call .rd_mx
    mov qword [r13 + 4732], rax
    movsd xmm0, [r13 + 4724]
    subsd xmm0, [rel .rd_k + 104]
    call .rd_mx
    mov qword [r13 + 4740], rax
    movsd xmm0, [r13 + 4724]
    addsd xmm0, [rel .rd_k + 104]
    call .rd_mx
    mov qword [r13 + 4748], rax
    movsd xmm0, [r13 + 4724]
    subsd xmm0, [rel .rd_k + 112]
    call .rd_mx
    mov qword [r13 + 4756], rax
    movsd xmm0, [r13 + 4724]
    addsd xmm0, [rel .rd_k + 112]
    call .rd_mx
    mov qword [r13 + 4764], rax
    movsd xmm0, [r13 + 4684]
    call .rd_my
    mov qword [r13 + 4772], rax
    movsd xmm0, [r13 + 4668]
    call .rd_my
    mov qword [r13 + 4780], rax
    movsd xmm0, [r13 + 4676]
    call .rd_my
    mov qword [r13 + 4788], rax
    movsd xmm0, [r13 + 4708]
    call .rd_my
    mov qword [r13 + 4796], rax
    movsd xmm0, [r13 + 4716]
    call .rd_my
    mov qword [r13 + 4804], rax
    mov dword [r13 + 4460], 0xFF000000
    RECT [r13 + 4732], 0, [r13 + 4804], 0, [r13 + 4732], 1, [r13 + 4772], 0
    RECT [r13 + 4732], 0, [r13 + 4780], 1, [r13 + 4732], 1, [r13 + 4796], 1
    RECT [r13 + 4756], 0, [r13 + 4804], 0, [r13 + 4764], 1, [r13 + 4804], 1
    RECT [r13 + 4756], 0, [r13 + 4796], 0, [r13 + 4764], 1, [r13 + 4796], 1
    RECT [r13 + 4740], 0, [r13 + 4772], 0, [r13 + 4748], 1, [r13 + 4772], 1
    RECT [r13 + 4740], 0, [r13 + 4780], 0, [r13 + 4748], 1, [r13 + 4780], 1
    RECT [r13 + 4740], 0, [r13 + 4772], 0, [r13 + 4740], 1, [r13 + 4780], 1
    RECT [r13 + 4748], 0, [r13 + 4772], 0, [r13 + 4748], 1, [r13 + 4780], 1
    mov dword [r13 + 4460], 0xFFFF7F0E
    RECT [r13 + 4740], 0, [r13 + 4788], 0, [r13 + 4748], 1, [r13 + 4788], 2
    mov qword [r13 + 4276], 0
.bx_o:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .bx_odone
    call .rd_gety
    ucomisd xmm0, [r13 + 4692]
    jb .bx_isout
    ucomisd xmm0, [r13 + 4700]
    jbe .bx_onext
.bx_isout:
    call .rd_my
    mov qword [r13 + 4564], rax
    mov rax, qword [r13 + 4732]
    mov qword [r13 + 4556], rax
    mov dword [r13 + 4460], 0xFF000000
    mov qword [r13 + 4548], 3
    call .rd_disc
    mov dword [r13 + 4460], 0xFFFFFFFF
    mov qword [r13 + 4548], 2
    call .rd_disc
.bx_onext:
    inc qword [r13 + 4276]
    jmp .bx_o
.bx_odone:
    inc qword [r13 + 4524]
    jmp .ds_next

.ds_done:
    ; ---------- back to the whole window ----------
    mov qword [r13 + 4108], 0
    mov qword [r13 + 4116], 0
    movsxd rax, dword [r13 + 4040]
    mov qword [r13 + 4124], rax
    movsxd rax, dword [r13 + 4044]
    mov qword [r13 + 4132], rax

    ; ---------- frame ----------
    mov dword [r13 + 4460], 0xFF333333
    RECT [r13 + 4388], -1, [r13 + 4332], -1, [r13 + 4396], 1, [r13 + 4332], 0
    RECT [r13 + 4388], -1, [r13 + 4340], 0, [r13 + 4396], 1, [r13 + 4340], 1
    RECT [r13 + 4388], -1, [r13 + 4332], -1, [r13 + 4388], 0, [r13 + 4340], 1
    RECT [r13 + 4396], 0, [r13 + 4332], -1, [r13 + 4396], 1, [r13 + 4340], 1

    ; ---------- x axis ticks and labels ----------
    cmp qword [r13 + 4236], 0
    jne .dt_xcat
    mov qword [r13 + 4276], 0
.dt_xn:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4412]
    jge .dt_y
    lea rax, [r13 + 6000]
    movsd xmm0, [rax + rcx*8]
    movsd [r13 + 4628], xmm0
    call .rd_mx
    mov qword [r13 + 4468], rax
    mov dword [r13 + 4460], 0xFF333333
    RECT [r13 + 4468], 0, [r13 + 4340], 1, [r13 + 4468], 1, [r13 + 4340], 5
    movsd xmm0, [r13 + 4628]
    mov edi, dword [r13 + 4420]
    call .rd_fmt
    lea rsi, [r13 + 6400]
    call .rd_strlen
    imul eax, eax, 7
    shr eax, 1
    mov r8, qword [r13 + 4468]
    sub r8, rax
    mov r9, qword [r13 + 4340]
    add r9, 6
    mov r10d, 0xFF222222
    xor ecx, ecx
    lea rsi, [r13 + 6400]
    call .rd_text
    inc qword [r13 + 4276]
    jmp .dt_xn
.dt_xcat:
    mov rax, qword [r13 + 4228]
    mov rdx, 1
    cmp qword [r13 + 4188], 0
    je .xc_n
    mov rax, qword [r13 + 4220]
    xor edx, edx
.xc_n:
    mov qword [r13 + 4636], rax             ; count
    mov qword [r13 + 4620], rdx             ; first position / label offset
    mov qword [r13 + 4372], 0
    xor ecx, ecx
.xc_w:
    cmp rcx, qword [r13 + 4636]
    jge .xc_wd
    mov qword [r13 + 4276], rcx
    mov rdx, qword [r13 + 4620]
    call .rd_catlabel
    call .rd_strlen
    cmp rax, qword [r13 + 4372]
    jle .xc_w2
    mov qword [r13 + 4372], rax
.xc_w2:
    mov rcx, qword [r13 + 4276]
    inc rcx
    jmp .xc_w
.xc_wd:
    mov rax, qword [r13 + 4372]
    imul rax, rax, 7
    add rax, 8
    imul rax, qword [r13 + 4636]
    xor edx, edx
    div qword [r13 + 4404]
    inc rax                           ; stride = floor(need / width) + 1
    mov qword [r13 + 4612], rax
    mov qword [r13 + 4276], 0
.xc_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4636]
    jge .dt_y
    mov rdx, qword [r13 + 4620]
    call .rd_catlabel
    mov qword [r13 + 4812], rsi
    mov rcx, qword [r13 + 4276]
    add rcx, qword [r13 + 4620]
    cvtsi2sd xmm0, rcx
    call .rd_mx
    mov qword [r13 + 4468], rax
    mov dword [r13 + 4460], 0xFF333333
    RECT [r13 + 4468], 0, [r13 + 4340], 1, [r13 + 4468], 1, [r13 + 4340], 5
    mov rsi, qword [r13 + 4812]
    call .rd_strlen
    imul eax, eax, 7
    shr eax, 1
    mov r8, qword [r13 + 4468]
    sub r8, rax
    mov r9, qword [r13 + 4340]
    add r9, 6
    mov r10d, 0xFF222222
    xor ecx, ecx
    mov rsi, qword [r13 + 4812]
    call .rd_text
    mov rax, qword [r13 + 4276]
    add rax, qword [r13 + 4612]
    mov qword [r13 + 4276], rax
    jmp .xc_l

    ; ---------- y axis ticks and labels ----------
.dt_y:
    cmp qword [r13 + 4244], 0
    jne .dt_ycat
    mov qword [r13 + 4276], 0
.dt_yn:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4356]
    jge .dt_titles
    lea rax, [r13 + 6200]
    movsd xmm0, [rax + rcx*8]
    movsd [r13 + 4628], xmm0
    call .rd_my
    mov qword [r13 + 4468], rax
    mov dword [r13 + 4460], 0xFF333333
    RECT [r13 + 4388], -5, [r13 + 4468], 0, [r13 + 4388], -1, [r13 + 4468], 1
    movsd xmm0, [r13 + 4628]
    mov edi, dword [r13 + 4364]
    call .rd_fmt
    lea rsi, [r13 + 6400]
    call .rd_strlen
    imul eax, eax, 7
    mov r8, qword [r13 + 4388]
    sub r8, 7
    sub r8, rax
    mov r9, qword [r13 + 4468]
    sub r9, 7
    mov r10d, 0xFF222222
    xor ecx, ecx
    lea rsi, [r13 + 6400]
    call .rd_text
    inc qword [r13 + 4276]
    jmp .dt_yn
.dt_ycat:
    mov rax, qword [r13 + 4220]
    imul rax, rax, 16
    xor edx, edx
    div qword [r13 + 4348]
    inc rax
    mov qword [r13 + 4612], rax
    mov qword [r13 + 4276], 0
.yc_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4220]
    jge .dt_titles
    xor edx, edx
    call .rd_catlabel
    mov qword [r13 + 4812], rsi
    mov rcx, qword [r13 + 4276]
    cvtsi2sd xmm0, rcx
    call .rd_my
    mov qword [r13 + 4468], rax
    mov dword [r13 + 4460], 0xFF333333
    RECT [r13 + 4388], -5, [r13 + 4468], 0, [r13 + 4388], -1, [r13 + 4468], 1
    mov rsi, qword [r13 + 4812]
    call .rd_strlen
    imul eax, eax, 7
    mov r8, qword [r13 + 4388]
    sub r8, 7
    sub r8, rax
    mov r9, qword [r13 + 4468]
    sub r9, 7
    mov r10d, 0xFF222222
    xor ecx, ecx
    mov rsi, qword [r13 + 4812]
    call .rd_text
    mov rax, qword [r13 + 4276]
    add rax, qword [r13 + 4612]
    mov qword [r13 + 4276], rax
    jmp .yc_l

    ; ---------- title, axis labels, legend ----------
.dt_titles:
    cmp byte [r12 + 128], 0
    je .dt_xl
    lea rsi, [r12 + 128]
    call .rd_strlen
    imul eax, eax, 7
    shr eax, 1
    mov r8, qword [r13 + 4388]
    add r8, qword [r13 + 4396]
    shr r8, 1
    sub r8, rax
    mov r9, qword [r13 + 4332]
    sub r9, 21
    mov r10d, 0xFF000000
    xor ecx, ecx
    lea rsi, [r12 + 128]
    call .rd_text
.dt_xl:
    cmp byte [r12 + 256], 0
    je .dt_yl
    lea rsi, [r12 + 256]
    call .rd_strlen
    imul eax, eax, 7
    shr eax, 1
    mov r8, qword [r13 + 4388]
    add r8, qword [r13 + 4396]
    shr r8, 1
    sub r8, rax
    mov r9, qword [r13 + 4340]
    add r9, 24
    mov r10d, 0xFF222222
    xor ecx, ecx
    lea rsi, [r12 + 256]
    call .rd_text
.dt_yl:
    cmp byte [r12 + 320], 0
    je .dt_leg
    lea rsi, [r12 + 320]
    call .rd_strlen
    imul eax, eax, 7
    shr eax, 1
    mov r9, qword [r13 + 4332]
    add r9, qword [r13 + 4340]
    shr r9, 1
    add r9, rax
    mov r8, 4
    mov r10d, 0xFF222222
    mov ecx, 1
    lea rsi, [r12 + 320]
    call .rd_text
.dt_leg:
    mov rax, qword [r13 + 4396]
    sub rax, 8
    mov qword [r13 + 4820], rax
    mov rax, qword [r13 + 4332]
    add rax, 8
    mov qword [r13 + 4828], rax
    call .rd_legend
    jmp .rd_bars_done
; ===================== pie / donut =====================
.rd_pie:
    mov qword [r13 + 4252], 1
    mov qword [r13 + 4108], 0
    mov qword [r13 + 4116], 0
    movsxd rax, dword [r13 + 4040]
    mov qword [r13 + 4124], rax
    movsxd rax, dword [r13 + 4044]
    mov qword [r13 + 4132], rax
    mov rax, 34
    cmp byte [r12 + 128], 0
    je .pp_t
    add rax, 22
.pp_t:
    mov qword [r13 + 4332], rax
    mov qword [r13 + 4836], 0
    call .rd_leg_measure
    xor eax, eax
    cmp qword [r12 + 88], 0
    je .pp_lw
    cmp qword [r13 + 4844], 0
    je .pp_lw
    mov rax, qword [r13 + 4852]
    imul rax, rax, 7
    add rax, 54
.pp_lw:
    movsxd rdx, dword [r13 + 4040]
    sub rdx, 16
    sub rdx, rax                     ; right edge of the pie area
    mov rcx, rdx
    sub rcx, 16
    add rdx, 16
    shr rdx, 1
    mov qword [r13 + 4556], rdx
    movsxd rax, dword [r13 + 4044]
    sub rax, 12
    sub rax, qword [r13 + 4332]
    cmp rax, rcx
    cmovg rax, rcx
    mov rdx, rax
    shr rax, 1
    mov qword [r13 + 4548], rax
    movsxd rax, dword [r13 + 4044]
    sub rax, 12
    add rax, qword [r13 + 4332]
    shr rax, 1
    mov qword [r13 + 4564], rax
    ; cumulative sums of the positive values
    mov rax, qword [r13 + 4284]
    cmp rax, 64
    jle .pp_n
    mov eax, 64
.pp_n:
    mov qword [r13 + 4860], rax
    xorpd xmm0, xmm0
    xor ecx, ecx
    mov rax, qword [r13 + 4660]
.pp_sum:
    cmp rcx, qword [r13 + 4860]
    jge .pp_sd
    movsd xmm1, [rax + rcx*8]
    xorpd xmm2, xmm2
    ucomisd xmm1, xmm2
    jbe .pp_np
    addsd xmm0, xmm1
.pp_np:
    movsd [r13 + 6600 + rcx*8], xmm0
    inc rcx
    jmp .pp_sum
.pp_sd:
    xorpd xmm1, xmm1
    ucomisd xmm0, xmm1
    jbe .pp_done
    movsd [r13 + 4868], xmm0
    fldpi
    fadd st0, st0
    fstp qword [r13 + 4876]
    movsd xmm1, [r13 + 4876]
    divsd xmm0, xmm1
    movsd [r13 + 4884], xmm0               ; total / 2pi
    mov rax, qword [r13 + 4548]
    imul rax, rax
    mov qword [r13 + 4892], rax
    mov qword [r13 + 4900], 0
    cmp qword [r13 + 4268], 8
    jne .pp_geo
    mov rax, qword [r13 + 4548]
    imul rax, rax, 55
    xor edx, edx
    mov rcx, 100
    div rcx
    imul rax, rax
    mov qword [r13 + 4900], rax
.pp_geo:
    mov rax, qword [r13 + 4548]
    neg rax
    mov qword [r13 + 4628], rax
.pi_y:
    mov rax, qword [r13 + 4548]
    neg rax
    mov qword [r13 + 4636], rax
.pi_x:
    mov rax, qword [r13 + 4628]
    neg rax
    mov qword [r13 + 4364], rax
    mov rax, qword [r13 + 4636]
    mov qword [r13 + 4420], rax
    mov rax, qword [r13 + 4420]
    imul rax, rax
    mov rcx, qword [r13 + 4364]
    imul rcx, rcx
    add rax, rcx
    cmp rax, qword [r13 + 4892]
    jg .pi_skip
    cmp rax, qword [r13 + 4900]
    jl .pi_skip
    fild qword [r13 + 4364]
    fild qword [r13 + 4420]
    fpatan
    fstp qword [r13 + 4620]
    movsd xmm0, [r13 + 4620]
    xorpd xmm1, xmm1
    ucomisd xmm0, xmm1
    jae .pi_pos
    addsd xmm0, [r13 + 4876]
.pi_pos:
    mulsd xmm0, [r13 + 4884]
    xor ecx, ecx
.pi_find:
    mov rdx, qword [r13 + 4860]
    dec rdx
    cmp rcx, rdx
    jge .pi_found
    movsd xmm1, [r13 + 6600 + rcx*8]
    ucomisd xmm0, xmm1
    jb .pi_found
    inc rcx
    jmp .pi_find
.pi_found:
    mov rax, rcx
    xor edx, edx
    mov rcx, 10
    div rcx
    lea rax, [rel .rd_tab10]
    mov r10d, dword [rax + rdx*4]
    mov r8, qword [r13 + 4556]
    add r8, qword [r13 + 4636]
    mov r9, qword [r13 + 4564]
    add r9, qword [r13 + 4628]
    call .rd_pix
.pi_skip:
    inc qword [r13 + 4636]
    mov rax, qword [r13 + 4636]
    cmp rax, qword [r13 + 4548]
    jle .pi_x
    inc qword [r13 + 4628]
    mov rax, qword [r13 + 4628]
    cmp rax, qword [r13 + 4548]
    jle .pi_y
.pp_done:
    mov qword [r13 + 4388], 16
    movsxd rax, dword [r13 + 4040]
    sub rax, 4
    mov qword [r13 + 4396], rax
    movsxd rax, dword [r13 + 4044]
    add rax, 100
    mov qword [r13 + 4340], rax            ; keeps xlabel off-screen
    jmp .dt_titles

; ===================== helper routines (call/ret; slots via r13) =====================
.rd_sload:                           ; r13 + 4260 -> series slots
    mov rax, qword [r13 + 4260]
    imul rcx, rax, 128
    lea rcx, [r12 + rcx + 1536]
    mov rdx, qword [rcx]
    mov qword [r13 + 4268], rdx
    mov rdx, qword [rcx + 8]
    mov qword [r13 + 4284], rdx
    mov rdx, qword [rcx + 16]
    mov qword [r13 + 4908], rdx
    imul rcx, rax, 16384
    lea rcx, [r12 + rcx + 4096]
    mov qword [r13 + 4308], rcx
    add rcx, 8192
    mov qword [r13 + 4660], rcx
    ret

.rd_getx:                            ; rcx = i -> xmm0
    cmp qword [r13 + 4908], 0
    je .gx_idx
    mov rax, qword [r13 + 4308]
    movsd xmm0, [rax + rcx*8]
    ret
.gx_idx:
    cvtsi2sd xmm0, rcx
    ret

.rd_gety:                            ; rcx = i -> xmm0
    mov rax, qword [r13 + 4660]
    movsd xmm0, [rax + rcx*8]
    ret

.rd_upx:
    movsd xmm1, [r13 + 4140]
    minsd xmm1, xmm0
    movsd [r13 + 4140], xmm1
    movsd xmm1, [r13 + 4164]
    maxsd xmm1, xmm0
    movsd [r13 + 4164], xmm1
    ret
.rd_upy:
    movsd xmm1, [r13 + 4148]
    minsd xmm1, xmm0
    movsd [r13 + 4148], xmm1
    movsd xmm1, [r13 + 4172]
    maxsd xmm1, xmm0
    movsd [r13 + 4172], xmm1
    ret

.rd_mx:                              ; xmm0 = data x -> rax = pixel x (clamped)
    subsd xmm0, [r13 + 4140]
    mulsd xmm0, [r13 + 4428]
    addsd xmm0, [r13 + 4436]
    cvtsd2si rax, xmm0
    cmp rax, 30000
    jle .mx_a
    mov eax, 30000
.mx_a:
    cmp rax, -30000
    jge .mx_b
    mov rax, -30000
.mx_b:
    ret

.rd_my:                              ; xmm0 = data y -> rax = pixel y (clamped)
    subsd xmm0, [r13 + 4148]
    mulsd xmm0, [r13 + 4444]
    movsd xmm1, [r13 + 4452]
    subsd xmm1, xmm0
    cvtsd2si rax, xmm1
    cmp rax, 30000
    jle .my_a
    mov eax, 30000
.my_a:
    cmp rax, -30000
    jge .my_b
    mov rax, -30000
.my_b:
    ret

.rd_points:                          ; pixel arrays for the current series
    mov qword [r13 + 4276], 0
.pt_l:
    mov rcx, qword [r13 + 4276]
    cmp rcx, qword [r13 + 4284]
    jge .pt_d
    call .rd_getx
    call .rd_mx
    mov rcx, qword [r13 + 4276]
    mov qword [r13 + 8000 + rcx*8], rax
    call .rd_gety
    call .rd_my
    mov rcx, qword [r13 + 4276]
    mov qword [r13 + 16400 + rcx*8], rax
    inc qword [r13 + 4276]
    jmp .pt_l
.pt_d:
    ret

.rd_polyline:
    mov eax, dword [r13 + 4532]
    mov dword [r13 + 4460], eax
    cmp qword [r13 + 4284], 1
    jg .pl_multi
    mov rax, qword [r13 + 8000]
    mov qword [r13 + 4556], rax
    mov rax, qword [r13 + 16400]
    mov qword [r13 + 4564], rax
    mov qword [r13 + 4548], 3
    call .rd_disc
    ret
.pl_multi:
    mov qword [r13 + 4276], 0
.pl_l:
    mov rdx, qword [r13 + 4276]
    inc rdx
    cmp rdx, qword [r13 + 4284]
    jge .pl_r
    dec rdx
    mov rax, qword [r13 + 8000 + rdx*8]
    mov qword [r13 + 4572], rax
    mov rax, qword [r13 + 16400 + rdx*8]
    mov qword [r13 + 4588], rax
    mov rax, qword [r13 + 8000 + rdx*8 + 8]
    mov qword [r13 + 4580], rax
    mov rax, qword [r13 + 16400 + rdx*8 + 8]
    mov qword [r13 + 4596], rax
    call .rd_line
    inc qword [r13 + 4276]
    jmp .pl_l
.pl_r:
    ret

.rd_pix:                             ; r8 = x, r9 = y, r10d = colour; clobbers rax
    cmp r8, qword [r13 + 4108]
    jl .px_r
    cmp r8, qword [r13 + 4124]
    jge .px_r
    cmp r9, qword [r13 + 4116]
    jl .px_r
    cmp r9, qword [r13 + 4132]
    jge .px_r
    movsxd rax, dword [r13 + 4040]
    imul rax, r9
    add rax, r8
    mov dword [rbx + rax*4], r10d
.px_r:
    ret

.rd_clip:                            ; clamps r8..r11 to the clip rectangle; CF set if empty
    cmp r8, qword [r13 + 4108]
    jge .cp1
    mov r8, qword [r13 + 4108]
.cp1:
    cmp r9, qword [r13 + 4116]
    jge .cp2
    mov r9, qword [r13 + 4116]
.cp2:
    cmp r10, qword [r13 + 4124]
    jle .cp3
    mov r10, qword [r13 + 4124]
.cp3:
    cmp r11, qword [r13 + 4132]
    jle .cp4
    mov r11, qword [r13 + 4132]
.cp4:
    cmp r8, r10
    jge .cp_e
    cmp r9, r11
    jge .cp_e
    clc
    ret
.cp_e:
    stc
    ret

.rd_rect:                            ; r8,r9 = x0,y0 ; r10,r11 = x1,y1 (excl) ; colour [r13 + 4460]
    call .rd_clip
    jc .rr_ret
    mov edx, dword [r13 + 4460]
    mov rsi, r9
.rr_row:
    movsxd rax, dword [r13 + 4040]
    imul rax, rsi
    add rax, r8
    lea rdi, [rbx + rax*4]
    mov rcx, r10
    sub rcx, r8
    mov eax, edx
    rep stosd
    inc rsi
    cmp rsi, r11
    jl .rr_row
.rr_ret:
    ret

.rd_rect_a:                          ; as .rd_rect, blended with alpha [r13 + 4540] (0..255)
    call .rd_clip
    jc .ra_ret
    mov esi, dword [r13 + 4460]
    mov ecx, dword [r13 + 4540]
    mov eax, esi
    and eax, 0x00FF00FF
    imul eax, ecx
    mov dword [r13 + 4916], eax
    mov eax, esi
    shr eax, 8
    and eax, 0xFF
    imul eax, ecx
    mov dword [r13 + 4924], eax
    mov eax, 256
    sub eax, ecx
    mov dword [r13 + 4932], eax
    mov rsi, r9
.ra_row:
    movsxd rax, dword [r13 + 4040]
    imul rax, rsi
    add rax, r8
    lea rdi, [rbx + rax*4]
    mov rcx, r10
    sub rcx, r8
.ra_px:
    mov eax, dword [rdi]
    mov edx, eax
    and edx, 0x00FF00FF
    imul edx, dword [r13 + 4932]
    add edx, dword [r13 + 4916]
    shr edx, 8
    and edx, 0x00FF00FF
    shr eax, 8
    and eax, 0xFF
    imul eax, dword [r13 + 4932]
    add eax, dword [r13 + 4924]
    and eax, 0x0000FF00
    or edx, eax
    or edx, 0xFF000000
    mov dword [rdi], edx
    add rdi, 4
    dec rcx
    jnz .ra_px
    inc rsi
    cmp rsi, r11
    jl .ra_row
.ra_ret:
    ret

.rd_line:                            ; Bresenham (r13 + 4572,r13 + 4588)-(r13 + 4580,r13 + 4596), colour r13 + 4460, 2 px
    mov r8, qword [r13 + 4572]
    mov r9, qword [r13 + 4588]
    mov rsi, qword [r13 + 4580]
    sub rsi, r8
    mov r11, 1
    test rsi, rsi
    jns .ln_dx
    neg rsi
    mov r11, -1
.ln_dx:
    mov rdi, qword [r13 + 4596]
    sub rdi, r9
    mov qword [r13 + 4940], 1
    test rdi, rdi
    jns .ln_dy
    neg rdi
    mov qword [r13 + 4940], -1
.ln_dy:
    neg rdi
    lea rcx, [rsi + rdi]
    mov r10d, dword [r13 + 4460]
.ln_loop:
    call .rd_pix
    inc r8
    call .rd_pix
    inc r9
    call .rd_pix
    dec r8
    call .rd_pix
    dec r9
    cmp r8, qword [r13 + 4580]
    jne .ln_cont
    cmp r9, qword [r13 + 4596]
    je .ln_ret
.ln_cont:
    mov rax, rcx
    add rax, rax
    cmp rax, rdi
    jl .ln_nox
    add rcx, rdi
    add r8, r11
.ln_nox:
    cmp rax, rsi
    jg .ln_loop
    add rcx, rsi
    add r9, qword [r13 + 4940]
    jmp .ln_loop
.ln_ret:
    ret

.rd_disc:                            ; centre (r13 + 4556,r13 + 4564), radius r13 + 4548, colour r13 + 4460
    mov r10d, dword [r13 + 4460]
    mov rsi, qword [r13 + 4548]
    neg rsi
.dc_y:
    mov rdi, qword [r13 + 4548]
    neg rdi
.dc_x:
    mov rax, rsi
    imul rax, rsi
    mov rcx, rdi
    imul rcx, rdi
    add rax, rcx
    mov rcx, qword [r13 + 4548]
    imul rcx, rcx
    cmp rax, rcx
    jg .dc_skip
    mov r8, qword [r13 + 4556]
    add r8, rdi
    mov r9, qword [r13 + 4564]
    add r9, rsi
    call .rd_pix
.dc_skip:
    inc rdi
    cmp rdi, qword [r13 + 4548]
    jle .dc_x
    inc rsi
    cmp rsi, qword [r13 + 4548]
    jle .dc_y
    ret

.rd_strlen:                          ; rsi -> eax; keeps rsi
    xor eax, eax
.sl_l:
    cmp byte [rsi + rax], 0
    je .sl_r
    inc eax
    jmp .sl_l
.sl_r:
    ret

.rd_text:                            ; rsi = string, r8 = x, r9 = y(top), r10d = colour, ecx = 1 for 90 deg ccw
    mov qword [r13 + 4948], rsi
    mov qword [r13 + 4956], r8
    mov qword [r13 + 4964], r9
    mov dword [r13 + 4972], r10d
    mov qword [r13 + 4980], rcx
.tx_next:
    mov rsi, qword [r13 + 4948]
    movzx eax, byte [rsi]
    test eax, eax
    jz .tx_done
    inc qword [r13 + 4948]
    sub eax, 32
    cmp eax, 94
    ja .tx_adv
    imul eax, eax, 14
    lea rdx, [rel .rd_font]
    lea rsi, [rdx + rax]
    xor edi, edi
.tx_row:
    movzx r11d, byte [rsi + rdi]
    xor ecx, ecx
.tx_col:
    mov eax, 6
    sub eax, ecx
    bt r11d, eax
    jnc .tx_np
    cmp qword [r13 + 4980], 0
    jne .tx_rot
    mov r8, qword [r13 + 4956]
    add r8, rcx
    mov r9, qword [r13 + 4964]
    add r9, rdi
    jmp .tx_put
.tx_rot:
    mov r8, qword [r13 + 4956]
    add r8, rdi
    mov r9, qword [r13 + 4964]
    sub r9, rcx
.tx_put:
    mov r10d, dword [r13 + 4972]
    call .rd_pix
.tx_np:
    inc ecx
    cmp ecx, 7
    jl .tx_col
    inc edi
    cmp edi, 14
    jl .tx_row
.tx_adv:
    cmp qword [r13 + 4980], 0
    jne .tx_advr
    add qword [r13 + 4956], 7
    jmp .tx_next
.tx_advr:
    sub qword [r13 + 4964], 7
    jmp .tx_next
.tx_done:
    ret

.rd_fmt:                             ; xmm0 = value, edi = decimals -> r13 + 6400 (NUL ended), eax = length
    lea r8, [r13 + 6400]
    xor r9d, r9d
    xor r10d, r10d
    xorpd xmm1, xmm1
    ucomisd xmm0, xmm1
    jae .f_nn
    movsd xmm2, [rel .rd_k + 136]
    xorpd xmm0, xmm2
    mov r10d, 1
.f_nn:
    mov r11d, 1
    movsd xmm2, [rel .rd_k + 16]
    mov ecx, edi
.f_p:
    test ecx, ecx
    jz .f_pd
    imul r11, r11, 10
    mulsd xmm2, [rel .rd_k + 48]
    dec ecx
    jmp .f_p
.f_pd:
    mulsd xmm0, xmm2
    cvtsd2si rax, xmm0
    test rax, rax
    jnz .f_hv
    xor r10d, r10d
.f_hv:
    xor edx, edx
    div r11
    mov qword [r13 + 4988], rdx
    test r10d, r10d
    jz .f_ns
    mov byte [r8 + r9], 0x2D
    inc r9
.f_ns:
    lea rsi, [r13 + 6400 + 40]
    xor ecx, ecx
    mov r10d, 10
.f_d:
    xor edx, edx
    div r10
    add dl, 0x30
    mov byte [rsi + rcx], dl
    inc ecx
    test rax, rax
    jnz .f_d
.f_cp:
    dec ecx
    mov dl, byte [rsi + rcx]
    mov byte [r8 + r9], dl
    inc r9
    test ecx, ecx
    jnz .f_cp
    test edi, edi
    jz .f_end
    mov byte [r8 + r9], 0x2E
    inc r9
    mov ecx, edi
.f_fr:
    mov rax, r11
    xor edx, edx
    div r10
    mov r11, rax
    mov rax, qword [r13 + 4988]
    xor edx, edx
    div r11
    mov qword [r13 + 4988], rdx
    add al, 0x30
    mov byte [r8 + r9], al
    inc r9
    dec ecx
    jnz .f_fr
.f_end:
    mov byte [r8 + r9], 0
    mov eax, r9d
    ret

.rd_nice:                            ; xmm0 = lo, xmm1 = hi, rdi = out array, esi = target count
    movsd [r13 + 4996], xmm0
    movsd [r13 + 5004], xmm1
    mov qword [r13 + 5012], rdi
    subsd xmm1, xmm0
    cvtsi2sd xmm2, esi
    divsd xmm1, xmm2                 ; raw step
    xorpd xmm3, xmm3
    ucomisd xmm1, xmm3
    ja .nc_pos
    movsd xmm1, [rel .rd_k + 16]
.nc_pos:
    xor ecx, ecx
.nc_up:
    ucomisd xmm1, [rel .rd_k + 48]
    jb .nc_dn
    divsd xmm1, [rel .rd_k + 48]
    inc ecx
    jmp .nc_up
.nc_dn:
    ucomisd xmm1, [rel .rd_k + 16]
    jae .nc_pick
    mulsd xmm1, [rel .rd_k + 48]
    dec ecx
    jmp .nc_dn
.nc_pick:
    xor r8d, r8d                     ; 1 when the mantissa is 2.5
    movsd xmm2, [rel .rd_k + 16]
    ucomisd xmm1, xmm2
    jbe .nc_set
    movsd xmm2, [rel .rd_k + 24]
    ucomisd xmm1, xmm2
    jbe .nc_set
    movsd xmm2, [rel .rd_k + 32]
    ucomisd xmm1, xmm2
    ja .nc_5
    mov r8d, 1
    jmp .nc_set
.nc_5:
    movsd xmm2, [rel .rd_k + 40]
    ucomisd xmm1, xmm2
    jbe .nc_set
    movsd xmm2, [rel .rd_k + 16]
    inc ecx                          ; 10 * 10^e = 1 * 10^(e+1)
.nc_set:
    movsd xmm4, xmm2                 ; step = mantissa * 10^e
    mov edx, ecx
.nc_pw:
    test edx, edx
    jz .nc_pwd
    jg .nc_pwu
    divsd xmm4, [rel .rd_k + 48]
    inc edx
    jmp .nc_pw
.nc_pwu:
    mulsd xmm4, [rel .rd_k + 48]
    dec edx
    jmp .nc_pw
.nc_pwd:
    xor eax, eax                     ; decimals
    test ecx, ecx
    jns .nc_d1
    mov eax, ecx
    neg eax
.nc_d1:
    test r8d, r8d
    jz .nc_d2
    test ecx, ecx
    jg .nc_d2
    inc eax
.nc_d2:
    mov dword [r13 + 5020], eax
    movsd [r13 + 5028], xmm4
    movsd xmm0, [r13 + 4996]
    divsd xmm0, xmm4
    subsd xmm0, [rel .rd_k + 64]
    cvttsd2si rax, xmm0
    cvtsi2sd xmm5, rax
    ucomisd xmm5, xmm0
    jae .nc_k
    inc rax
.nc_k:
    movsd xmm6, [r13 + 5004]
    movsd xmm7, xmm4
    mulsd xmm7, [rel .rd_k + 152]
    addsd xmm6, xmm7                 ; hi + tolerance
    mov rdi, qword [r13 + 5012]
    xor ecx, ecx
.nc_t:
    cvtsi2sd xmm0, rax
    mulsd xmm0, xmm4
    ucomisd xmm0, xmm6
    ja .nc_end
    movsd [rdi + rcx*8], xmm0
    inc ecx
    inc rax
    cmp ecx, 16
    jl .nc_t
.nc_end:
    mov eax, dword [r13 + 5020]
    ret

.rd_catlabel:                        ; rcx = i, rdx = number offset -> rsi = label text
    cmp rcx, qword [r12 + 96]
    jge .cl_num
    imul rax, rcx, 24
    lea rsi, [r12 + rax + 1152]
    ret
.cl_num:
    lea rax, [rcx + rdx]
    cvtsi2sd xmm0, rax
    xor edi, edi
    call .rd_fmt
    lea rsi, [r13 + 6400]
    ret

.rd_pct:                             ; xmm0 = p in [0,1] over the sorted r13 + 24800 -> xmm0
    mov rax, qword [r13 + 4284]
    dec rax
    cvtsi2sd xmm1, rax
    mulsd xmm1, xmm0
    cvttsd2si rcx, xmm1
    cvtsi2sd xmm2, rcx
    subsd xmm1, xmm2                 ; fraction
    movsd xmm0, [r13 + 24800 + rcx*8]
    lea rdx, [rcx + 1]
    cmp rdx, qword [r13 + 4284]
    jge .pc_r
    movsd xmm3, [r13 + 24800 + rdx*8]
    subsd xmm3, xmm0
    mulsd xmm3, xmm1
    addsd xmm0, xmm3
.pc_r:
    ret

; ===================== legend =====================
.rd_leg_label:                       ; rcx = entry -> rsi = text, or 0 when hidden
    cmp qword [r12 + 88], 2
    jne .ll_s
    cmp rcx, qword [r12 + 104]
    jge .ll_s
    imul rax, rcx, 48
    lea rsi, [r12 + rax + 384]
    cmp byte [rsi], 0
    jne .ll_r
.ll_s:
    cmp qword [r13 + 4252], 0
    jne .ll_n
    imul rax, rcx, 128
    lea rsi, [r12 + rax + 1560]
    cmp byte [rsi], 0
    jne .ll_r
.ll_n:
    xor esi, esi
.ll_r:
    ret

.rd_leg_measure:                     ; -> r13 + 4836 candidates, r13 + 4844 visible, r13 + 4852 longest label
    mov rax, qword [r13 + 4100]
    cmp qword [r13 + 4252], 0
    je .lm_c
    mov rax, qword [r13 + 4284]
.lm_c:
    cmp rax, 16
    jle .lm_c2
    mov eax, 16
.lm_c2:
    mov qword [r13 + 4836], rax
    mov qword [r13 + 4844], 0
    mov qword [r13 + 4852], 0
    xor ecx, ecx
    mov qword [r13 + 5036], 0
.lm_l:
    mov rcx, qword [r13 + 5036]
    cmp rcx, qword [r13 + 4836]
    jge .lm_r
    call .rd_leg_label
    test rsi, rsi
    jz .lm_n
    inc qword [r13 + 4844]
    call .rd_strlen
    cmp rax, qword [r13 + 4852]
    jle .lm_n
    mov qword [r13 + 4852], rax
.lm_n:
    inc qword [r13 + 5036]
    jmp .lm_l
.lm_r:
    ret

.rd_countbox:                        ; r8,r9,r10,r11 = box -> rax = pixels that are neither white nor grid
    xor eax, eax
    mov rsi, r9
.cb_row:
    cmp rsi, r11
    jge .cb_r
    movsxd rdx, dword [r13 + 4040]
    imul rdx, rsi
    add rdx, r8
    lea rdi, [rbx + rdx*4]
    mov rcx, r10
    sub rcx, r8
    jle .cb_n
.cb_px:
    mov edx, dword [rdi]
    cmp edx, 0xFFFFFFFF
    je .cb_s
    cmp edx, 0xFFE0E0E0
    je .cb_s
    inc rax
.cb_s:
    add rdi, 4
    dec rcx
    jnz .cb_px
.cb_n:
    inc rsi
    jmp .cb_row
.cb_r:
    ret

.rd_legend:
    cmp qword [r12 + 88], 0
    je .lg_ret
    call .rd_leg_measure
    cmp qword [r13 + 4844], 0
    je .lg_ret
    mov rax, qword [r13 + 4852]
    imul rax, rax, 7
    add rax, 42
    mov qword [r13 + 5044], rax
    mov rax, qword [r13 + 4844]
    imul rax, rax, 18
    add rax, 8
    mov qword [r13 + 5052], rax
    cmp qword [r13 + 4252], 0
    jne .lg_placed
    mov rax, qword [r13 + 5044]            ; hide the legend rather than bury a small plot
    add rax, rax
    cmp rax, qword [r13 + 4404]
    jg .lg_ret
    mov rax, qword [r13 + 5052]
    add rax, rax
    cmp rax, qword [r13 + 4348]
    jg .lg_ret
    mov qword [r13 + 5060], 0x7FFFFFFF
    mov qword [r13 + 5068], 0
.lg_cand:
    cmp qword [r13 + 5068], 4
    jge .lg_placed
    mov rax, qword [r13 + 4396]
    sub rax, 8
    test qword [r13 + 5068], 1
    jz .lg_cx
    mov rax, qword [r13 + 4388]
    add rax, 8
    add rax, qword [r13 + 5044]
.lg_cx:
    mov qword [r13 + 5076], rax
    mov rax, qword [r13 + 4332]
    add rax, 8
    test qword [r13 + 5068], 2
    jz .lg_cy
    mov rax, qword [r13 + 4340]
    sub rax, 8
    sub rax, qword [r13 + 5052]
.lg_cy:
    mov qword [r13 + 5084], rax
    mov r10, qword [r13 + 5076]
    mov r8, r10
    sub r8, qword [r13 + 5044]
    mov r9, rax
    mov r11, rax
    add r11, qword [r13 + 5052]
    call .rd_countbox
    cmp rax, qword [r13 + 5060]
    jge .lg_cn
    mov qword [r13 + 5060], rax
    mov rcx, qword [r13 + 5076]
    mov qword [r13 + 4820], rcx
    mov rcx, qword [r13 + 5084]
    mov qword [r13 + 4828], rcx
.lg_cn:
    inc qword [r13 + 5068]
    jmp .lg_cand
.lg_placed:
    mov rax, qword [r13 + 5044]
    mov rcx, qword [r13 + 4820]
    sub rcx, rax
    mov qword [r13 + 5092], rcx
    mov rax, qword [r13 + 5052]
    add rax, qword [r13 + 4828]
    mov qword [r13 + 5100], rax
    mov dword [r13 + 4460], 0xFFFFFFFF
    RECT [r13 + 5092], 0, [r13 + 4828], 0, [r13 + 4820], 0, [r13 + 5100], 0
    mov dword [r13 + 4460], 0xFFB0B0B0
    RECT [r13 + 5092], 0, [r13 + 4828], 0, [r13 + 4820], 0, [r13 + 4828], 1
    RECT [r13 + 5092], 0, [r13 + 5100], -1, [r13 + 4820], 0, [r13 + 5100], 0
    RECT [r13 + 5092], 0, [r13 + 4828], 0, [r13 + 5092], 1, [r13 + 5100], 0
    RECT [r13 + 4820], -1, [r13 + 4828], 0, [r13 + 4820], 0, [r13 + 5100], 0
    mov qword [r13 + 5036], 0
    mov qword [r13 + 5108], 0
.lg_l:
    mov rcx, qword [r13 + 5036]
    cmp rcx, qword [r13 + 4836]
    jge .lg_ret
    call .rd_leg_label
    test rsi, rsi
    jz .lg_next
    mov qword [r13 + 4812], rsi
    mov rax, qword [r13 + 5108]
    imul rax, rax, 18
    add rax, qword [r13 + 4828]
    add rax, 5
    mov qword [r13 + 4468], rax
    mov rax, qword [r13 + 5036]
    xor edx, edx
    mov rcx, 10
    div rcx
    lea rax, [rel .rd_tab10]
    mov eax, dword [rax + rdx*4]
    mov dword [r13 + 4460], eax
    cmp qword [r13 + 4252], 0
    jne .lg_sq
    imul rax, qword [r13 + 5036], 128
    mov rax, qword [r12 + rax + 1536]
    cmp rax, 1
    je .lg_ln
    cmp rax, 4
    je .lg_ln
    cmp rax, 5
    je .lg_ln
    cmp rax, 3
    je .lg_dot
.lg_sq:
    mov r8, qword [r13 + 5092]
    add r8, 10
    mov r9, qword [r13 + 4468]
    add r9, 2
    mov r10, qword [r13 + 5092]
    add r10, 28
    mov r11, qword [r13 + 4468]
    add r11, 12
    call .rd_rect
    jmp .lg_txt
.lg_ln:
    mov r8, qword [r13 + 5092]
    add r8, 8
    mov r9, qword [r13 + 4468]
    add r9, 6
    mov r10, qword [r13 + 5092]
    add r10, 30
    mov r11, qword [r13 + 4468]
    add r11, 8
    call .rd_rect
    jmp .lg_txt
.lg_dot:
    mov rax, qword [r13 + 5092]
    add rax, 19
    mov qword [r13 + 4556], rax
    mov rax, qword [r13 + 4468]
    add rax, 7
    mov qword [r13 + 4564], rax
    mov qword [r13 + 4548], 3
    call .rd_disc
.lg_txt:
    mov r8, qword [r13 + 5092]
    add r8, 34
    mov r9, qword [r13 + 4468]
    mov r10d, 0xFF222222
    xor ecx, ecx
    mov rsi, qword [r13 + 4812]
    call .rd_text
    inc qword [r13 + 5108]
.lg_next:
    inc qword [r13 + 5036]
    jmp .lg_l
.lg_ret:
    ret

.rd_tab10: dd 0xFF1F77B4, 0xFFFF7F0E, 0xFF2CA02C, 0xFFD62728, 0xFF9467BD, 0xFF8C564B, 0xFFE377C2, 0xFF7F7F7F, 0xFFBCBD22, 0xFF17BECF

; ===================== figure state, configuration calls =====================
; State block (mmap'd on first use, 0x42000 bytes):
;   +8 nseries  +16 grid off  +24/32/40 xlim  +48/56/64 ylim  +72/80 figsize
;   +88 legend flag (1 auto, 2 explicit)  +96 xtick count  +104 legend label count
;   +128 title[128]  +256 xlabel[64]  +320 ylabel[64]  +384 legend labels 16 x 48
;   +1152 xtick labels 16 x 24  +1536 series 16 x 128 (kind, n, hasx, label[48])
;   +4096 per-series data: 16 x 16384 (x doubles at +0, y doubles at +8192)
.pf_state: dq 0
.pf_empty_list: dq 0, 0

.pf_dispatch:                        ; rdi = argument block, esi = mode, edx = argument count
    cmp esi, 29
    je .pf_show
    cmp esi, 101
    je .pf_show
    cmp esi, 31
    je .pf_save
    jmp .pf_ops
.pf_show:
    mov rax, qword [rel .pf_state]
    test rax, rax
    jz .pf_ret
    cmp qword [rax + 8], 0
    je .pf_ret
    mov esi, 29
    call .pf_main
    jmp .pf_clear
.pf_save:
    mov rax, qword [rel .pf_state]
    test rax, rax
    jz .pf_ret
    cmp qword [rax + 8], 0
    je .pf_ret
    test edx, edx
    jz .pf_ret
    lea ecx, [rdx - 1]
    shl ecx, 4
    add rdi, rcx                     ; first argument
    cmp qword [rdi], 3
    jne .pf_ret
    mov rsi, qword [rdi + 8]
    lea rdi, [rax + 3800]
    mov ecx, 200
    call .po_copy_str
    mov esi, 31
    call .pf_main
    jmp .pf_clear
.pf_clear:
    mov rdi, qword [rel .pf_state]
    test rdi, rdi
    jz .pf_ret
    mov ecx, 512
    xor eax, eax
    rep stosq
.pf_ret:
    xor eax, eax
    ret

.po_arg:                             ; ecx = index -> rax = pointer to (tag, value), or 0
    cmp ecx, r13d
    jge .pa_none
    mov eax, r13d
    dec eax
    sub eax, ecx
    shl eax, 4
    add rax, r12
    ret
.pa_none:
    xor eax, eax
    ret

.po_copy_str:                        ; rsi = src, rdi = dst, ecx = capacity incl. NUL
    test rsi, rsi
    jz .pcs_e
.pcs_l:
    cmp ecx, 1
    jle .pcs_e
    mov al, byte [rsi]
    test al, al
    jz .pcs_e
    mov byte [rdi], al
    inc rsi
    inc rdi
    dec ecx
    jmp .pcs_l
.pcs_e:
    mov byte [rdi], 0
    ret

.po_num:                             ; ecx = arg index -> xmm0 (int or float), CF set when missing/not numeric
    call .po_arg
    test rax, rax
    jz .pn_bad
    mov rdx, qword [rax]
    mov rax, qword [rax + 8]
    cmp rdx, 1
    je .pn_i
    cmp rdx, 2
    je .pn_f
.pn_bad:
    stc
    ret
.pn_i:
    cvtsi2sd xmm0, rax
    clc
    ret
.pn_f:
    movq xmm0, rax
    clc
    ret

.po_copy_list:                       ; rsi = list, rdi = dest doubles, rcx = n
    xor r8d, r8d
.pcl_l:
    cmp r8, rcx
    jge .pcl_r
    mov rax, r8
    shl rax, 4
    mov rdx, qword [rsi + rax + 24]
    mov rax, qword [rsi + rax + 16]
    cmp rdx, 1
    je .pcl_i
    cmp rdx, 2
    je .pcl_f
    xorpd xmm0, xmm0
    jmp .pcl_s
.pcl_i:
    cvtsi2sd xmm0, rax
    jmp .pcl_s
.pcl_f:
    movq xmm0, rax
.pcl_s:
    movsd [rdi + r8*8], xmm0
    inc r8
    jmp .pcl_l
.pcl_r:
    ret

.pf_ops:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    mov r12, rdi
    mov r13d, edx
    mov r14d, esi
    cmp r13d, 4
    jle .po_n
    mov r13d, 4
.po_n:
    mov rbx, qword [rel .pf_state]
    test rbx, rbx
    jnz .po_have
    mov eax, 9                       ; mmap(NULL, 0x42000, RW, PRIVATE|ANON, -1, 0)
    xor edi, edi
    mov esi, 0x42000
    mov edx, 3
    mov r10d, 0x22
    mov r8, -1
    xor r9d, r9d
    syscall
    cmp rax, -4096
    ja .po_out
    mov rbx, rax
    mov qword [rel .pf_state], rax
.po_have:
    cmp r14d, 11
    jle .po_series
    cmp r14d, 20
    je .po_text
    cmp r14d, 21
    je .po_text
    cmp r14d, 22
    je .po_text
    cmp r14d, 23
    je .po_legend
    cmp r14d, 24
    je .po_grid
    cmp r14d, 25
    je .po_lim
    cmp r14d, 26
    je .po_lim
    cmp r14d, 27
    je .po_xticks
    cmp r14d, 28
    je .po_figsize
    cmp r14d, 30
    je .po_clf
    jmp .po_out

.po_text:
    xor ecx, ecx
    call .po_arg
    test rax, rax
    jz .po_out
    cmp qword [rax], 3
    jne .po_out
    mov rsi, qword [rax + 8]
    lea rdi, [rbx + 128]
    mov ecx, 128
    cmp r14d, 20
    je .pt_go
    lea rdi, [rbx + 256]
    mov ecx, 64
    cmp r14d, 21
    je .pt_go
    lea rdi, [rbx + 320]
.pt_go:
    call .po_copy_str
    jmp .po_out

.po_legend:
    mov qword [rbx + 88], 1
    xor ecx, ecx
    call .po_arg
    test rax, rax
    jz .po_out
    cmp qword [rax], 4
    jne .po_out
    mov r15, qword [rax + 8]
    mov rcx, qword [r15]
    cmp rcx, 16
    jle .pg_c
    mov ecx, 16
.pg_c:
    mov qword [rbx + 88], 2
    mov qword [rbx + 104], rcx
    xor r14d, r14d
.pg_l:
    cmp r14, qword [rbx + 104]
    jge .po_out
    mov rax, r14
    shl rax, 4
    cmp qword [r15 + rax + 24], 3
    jne .pg_empty
    mov rsi, qword [r15 + rax + 16]
    imul rdi, r14, 48
    lea rdi, [rbx + rdi + 384]
    mov ecx, 48
    call .po_copy_str
    jmp .pg_n
.pg_empty:
    imul rdi, r14, 48
    mov byte [rbx + rdi + 384], 0
.pg_n:
    inc r14
    jmp .pg_l

.po_grid:
    xor ecx, ecx
    call .po_num
    jc .po_out
    xorpd xmm1, xmm1
    mov qword [rbx + 16], 0
    ucomisd xmm0, xmm1
    jne .po_out
    mov qword [rbx + 16], 1
    jmp .po_out

.po_lim:
    xor ecx, ecx
    call .po_num
    jc .po_out
    movsd [rbx + 3700], xmm0
    mov ecx, 1
    call .po_num
    jc .po_out
    movsd xmm1, [rbx + 3700]
    cmp r14d, 25
    jne .pg_y
    mov qword [rbx + 24], 1
    movsd [rbx + 32], xmm1
    movsd [rbx + 40], xmm0
    jmp .po_out
.pg_y:
    mov qword [rbx + 48], 1
    movsd [rbx + 56], xmm1
    movsd [rbx + 64], xmm0
    jmp .po_out

.po_xticks:
    xor ecx, ecx
    call .po_arg
    test rax, rax
    jz .po_out
    cmp qword [rax], 4
    jne .po_out
    mov r15, qword [rax + 8]
    mov rcx, qword [r15]
    cmp rcx, 16
    jle .px_c
    mov ecx, 16
.px_c:
    mov qword [rbx + 96], rcx
    xor r14d, r14d
.px_l:
    cmp r14, qword [rbx + 96]
    jge .po_out
    mov rax, r14
    shl rax, 4
    imul rdi, r14, 24
    lea rdi, [rbx + rdi + 1152]
    mov byte [rdi], 0
    cmp qword [r15 + rax + 24], 3
    jne .px_n
    mov rsi, qword [r15 + rax + 16]
    mov ecx, 24
    call .po_copy_str
.px_n:
    inc r14
    jmp .px_l

.po_figsize:
    xor ecx, ecx
    call .po_num
    jc .po_out
    cvttsd2si rax, xmm0
    cmp rax, 160
    jge .pf1
    mov eax, 160
.pf1:
    cmp rax, 3840
    jle .pf2
    mov eax, 3840
.pf2:
    mov qword [rbx + 72], rax
    mov ecx, 1
    call .po_num
    jc .po_out
    cvttsd2si rax, xmm0
    cmp rax, 80
    jge .pf3
    mov eax, 80
.pf3:
    cmp rax, 2160
    jle .pf4
    mov eax, 2160
.pf4:
    mov qword [rbx + 80], rax
    jmp .po_out

.po_clf:
    mov rdi, rbx
    mov ecx, 512
    xor eax, eax
    rep stosq
    jmp .po_out

.po_series:                          ; kinds 0..10: y | x,y | y,label | x,y,label
    mov r15, qword [rbx + 8]
    cmp r15, 16
    jge .po_out
    sub rsp, 32
    mov qword [rsp], 0               ; x list
    mov qword [rsp + 8], 0           ; y list
    mov qword [rsp + 16], 0          ; label
    xor ecx, ecx
    call .po_arg
    test rax, rax
    jz .ps_done
    cmp qword [rax], 4
    jne .ps_done
    mov rdx, qword [rax + 8]
    mov qword [rsp + 8], rdx
    mov ecx, 1
    call .po_arg
    test rax, rax
    jz .ps_have
    mov rdx, qword [rax]
    cmp rdx, 4
    jne .ps_a1s
    mov rcx, qword [rsp + 8]
    mov qword [rsp], rcx
    mov rdx, qword [rax + 8]
    mov qword [rsp + 8], rdx
    jmp .ps_a2
.ps_a1s:
    cmp rdx, 3
    jne .ps_a2
    mov rdx, qword [rax + 8]
    mov qword [rsp + 16], rdx
.ps_a2:
    mov ecx, 2
    call .po_arg
    test rax, rax
    jz .ps_have
    cmp qword [rax], 3
    jne .ps_have
    mov rdx, qword [rax + 8]
    mov qword [rsp + 16], rdx
.ps_have:
    mov rsi, qword [rsp + 8]
    mov rcx, qword [rsi]
    cmp rcx, 1024
    jle .ps_n1
    mov ecx, 1024
.ps_n1:
    mov rdx, qword [rsp]
    test rdx, rdx
    jz .ps_n2
    cmp rcx, qword [rdx]
    jle .ps_n2
    mov rcx, qword [rdx]
.ps_n2:
    test rcx, rcx
    jle .ps_done
    mov r9, rcx                      ; n
    imul rax, r15, 128
    lea rdi, [rbx + rax + 1536]      ; series entry
    movsxd rax, r14d
    mov qword [rdi], rax
    mov qword [rdi + 8], r9
    xor eax, eax
    cmp qword [rsp], 0
    je .ps_hx
    mov eax, 1
.ps_hx:
    mov qword [rdi + 16], rax
    mov byte [rdi + 24], 0
    mov rsi, qword [rsp + 16]
    test rsi, rsi
    jz .ps_data
    push rdi
    add rdi, 24
    mov ecx, 48
    call .po_copy_str
    pop rdi
.ps_data:
    imul rax, r15, 16384
    lea r8, [rbx + rax + 4096]       ; x block; y block = +8192
    mov rdx, qword [rsp]
    test rdx, rdx
    jz .ps_y
    mov rsi, rdx
    mov rdi, r8
    mov rcx, r9
    push r8
    push r9
    call .po_copy_list
    pop r9
    pop r8
.ps_y:
    mov rsi, qword [rsp + 8]
    lea rdi, [r8 + 8192]
    mov rcx, r9
    call .po_copy_list
    inc qword [rbx + 8]
.ps_done:
    add rsp, 32
.po_out:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    xor eax, eax
    ret

.rd_font:
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; ' '
    db 0x00, 0x00, 0x00, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x00, 0x08, 0x00, 0x00, 0x00   ; '!'
    db 0x00, 0x00, 0x00, 0x14, 0x14, 0x14, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; '"'
    db 0x00, 0x00, 0x00, 0x0A, 0x12, 0x3F, 0x14, 0x14, 0x7E, 0x24, 0x28, 0x00, 0x00, 0x00   ; '#'
    db 0x00, 0x00, 0x00, 0x08, 0x1E, 0x28, 0x28, 0x1C, 0x0A, 0x0A, 0x3C, 0x08, 0x08, 0x00   ; '$'
    db 0x00, 0x00, 0x00, 0x70, 0x50, 0x72, 0x0C, 0x10, 0x6E, 0x0A, 0x0E, 0x00, 0x00, 0x00   ; '%'
    db 0x00, 0x00, 0x00, 0x1C, 0x10, 0x10, 0x18, 0x2D, 0x25, 0x22, 0x1F, 0x00, 0x00, 0x00   ; '&'
    db 0x00, 0x00, 0x00, 0x08, 0x08, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; 'x27'
    db 0x00, 0x00, 0x08, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x08, 0x00, 0x00   ; '('
    db 0x00, 0x00, 0x10, 0x10, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x10, 0x10, 0x00, 0x00   ; ')'
    db 0x00, 0x00, 0x00, 0x08, 0x2A, 0x1C, 0x1C, 0x2A, 0x08, 0x00, 0x00, 0x00, 0x00, 0x00   ; '*'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x08, 0x08, 0x3E, 0x08, 0x08, 0x00, 0x00, 0x00, 0x00   ; '+'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x08, 0x08, 0x10, 0x00, 0x00   ; ','
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x1C, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; '-'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x08, 0x08, 0x00, 0x00, 0x00   ; '.'
    db 0x00, 0x00, 0x00, 0x02, 0x04, 0x04, 0x08, 0x08, 0x08, 0x10, 0x10, 0x20, 0x00, 0x00   ; '/'
    db 0x00, 0x00, 0x00, 0x1E, 0x33, 0x21, 0x25, 0x21, 0x21, 0x33, 0x1E, 0x00, 0x00, 0x00   ; '0'
    db 0x00, 0x00, 0x00, 0x38, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x3E, 0x00, 0x00, 0x00   ; '1'
    db 0x00, 0x00, 0x00, 0x1E, 0x21, 0x01, 0x03, 0x06, 0x0C, 0x10, 0x3F, 0x00, 0x00, 0x00   ; '2'
    db 0x00, 0x00, 0x00, 0x1E, 0x21, 0x01, 0x1E, 0x03, 0x01, 0x21, 0x1E, 0x00, 0x00, 0x00   ; '3'
    db 0x00, 0x00, 0x00, 0x06, 0x06, 0x0A, 0x12, 0x32, 0x3F, 0x02, 0x02, 0x00, 0x00, 0x00   ; '4'
    db 0x00, 0x00, 0x00, 0x3E, 0x20, 0x20, 0x3E, 0x03, 0x01, 0x01, 0x3E, 0x00, 0x00, 0x00   ; '5'
    db 0x00, 0x00, 0x00, 0x0F, 0x10, 0x20, 0x2E, 0x31, 0x21, 0x21, 0x1E, 0x00, 0x00, 0x00   ; '6'
    db 0x00, 0x00, 0x00, 0x3F, 0x02, 0x02, 0x04, 0x04, 0x08, 0x08, 0x10, 0x00, 0x00, 0x00   ; '7'
    db 0x00, 0x00, 0x00, 0x1E, 0x21, 0x21, 0x1E, 0x21, 0x21, 0x21, 0x1E, 0x00, 0x00, 0x00   ; '8'
    db 0x00, 0x00, 0x00, 0x1E, 0x21, 0x21, 0x21, 0x1F, 0x01, 0x02, 0x3C, 0x00, 0x00, 0x00   ; '9'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x08, 0x08, 0x00, 0x00, 0x08, 0x08, 0x00, 0x00, 0x00   ; ':'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x08, 0x08, 0x00, 0x00, 0x08, 0x08, 0x10, 0x00, 0x00   ; 'x3B'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x01, 0x0E, 0x30, 0x1C, 0x03, 0x00, 0x00, 0x00, 0x00   ; '<'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x7E, 0x00, 0x7E, 0x00, 0x00, 0x00, 0x00, 0x00   ; '='
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x20, 0x1C, 0x03, 0x0E, 0x30, 0x00, 0x00, 0x00, 0x00   ; '>'
    db 0x00, 0x00, 0x00, 0x1C, 0x02, 0x06, 0x0C, 0x08, 0x08, 0x00, 0x08, 0x00, 0x00, 0x00   ; '?'
    db 0x00, 0x00, 0x00, 0x0E, 0x13, 0x21, 0x27, 0x29, 0x29, 0x27, 0x30, 0x10, 0x0E, 0x00   ; '@'
    db 0x00, 0x00, 0x00, 0x0C, 0x0C, 0x0C, 0x12, 0x12, 0x1E, 0x21, 0x21, 0x00, 0x00, 0x00   ; 'A'
    db 0x00, 0x00, 0x00, 0x3E, 0x21, 0x21, 0x3E, 0x21, 0x21, 0x21, 0x3E, 0x00, 0x00, 0x00   ; 'B'
    db 0x00, 0x00, 0x00, 0x0E, 0x11, 0x20, 0x20, 0x20, 0x20, 0x11, 0x0E, 0x00, 0x00, 0x00   ; 'C'
    db 0x00, 0x00, 0x00, 0x3C, 0x22, 0x21, 0x21, 0x21, 0x21, 0x22, 0x3C, 0x00, 0x00, 0x00   ; 'D'
    db 0x00, 0x00, 0x00, 0x3F, 0x20, 0x20, 0x3F, 0x20, 0x20, 0x20, 0x3F, 0x00, 0x00, 0x00   ; 'E'
    db 0x00, 0x00, 0x00, 0x3F, 0x20, 0x20, 0x3F, 0x20, 0x20, 0x20, 0x20, 0x00, 0x00, 0x00   ; 'F'
    db 0x00, 0x00, 0x00, 0x0E, 0x11, 0x20, 0x20, 0x23, 0x21, 0x11, 0x0E, 0x00, 0x00, 0x00   ; 'G'
    db 0x00, 0x00, 0x00, 0x21, 0x21, 0x21, 0x3F, 0x21, 0x21, 0x21, 0x21, 0x00, 0x00, 0x00   ; 'H'
    db 0x00, 0x00, 0x00, 0x3E, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x3E, 0x00, 0x00, 0x00   ; 'I'
    db 0x00, 0x00, 0x00, 0x0E, 0x02, 0x02, 0x02, 0x02, 0x02, 0x22, 0x1C, 0x00, 0x00, 0x00   ; 'J'
    db 0x00, 0x00, 0x00, 0x22, 0x24, 0x28, 0x30, 0x28, 0x24, 0x22, 0x21, 0x00, 0x00, 0x00   ; 'K'
    db 0x00, 0x00, 0x00, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x20, 0x3F, 0x00, 0x00, 0x00   ; 'L'
    db 0x00, 0x00, 0x00, 0x21, 0x33, 0x33, 0x2D, 0x2D, 0x21, 0x21, 0x21, 0x00, 0x00, 0x00   ; 'M'
    db 0x00, 0x00, 0x00, 0x21, 0x31, 0x29, 0x29, 0x25, 0x25, 0x23, 0x21, 0x00, 0x00, 0x00   ; 'N'
    db 0x00, 0x00, 0x00, 0x1E, 0x33, 0x21, 0x21, 0x21, 0x21, 0x33, 0x1E, 0x00, 0x00, 0x00   ; 'O'
    db 0x00, 0x00, 0x00, 0x3E, 0x21, 0x21, 0x21, 0x3E, 0x20, 0x20, 0x20, 0x00, 0x00, 0x00   ; 'P'
    db 0x00, 0x00, 0x00, 0x1E, 0x33, 0x21, 0x21, 0x21, 0x21, 0x33, 0x1E, 0x03, 0x00, 0x00   ; 'Q'
    db 0x00, 0x00, 0x00, 0x3E, 0x21, 0x21, 0x21, 0x3E, 0x22, 0x21, 0x20, 0x00, 0x00, 0x00   ; 'R'
    db 0x00, 0x00, 0x00, 0x1E, 0x21, 0x20, 0x3C, 0x03, 0x01, 0x21, 0x1E, 0x00, 0x00, 0x00   ; 'S'
    db 0x00, 0x00, 0x00, 0x7F, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x00, 0x00, 0x00   ; 'T'
    db 0x00, 0x00, 0x00, 0x21, 0x21, 0x21, 0x21, 0x21, 0x21, 0x21, 0x1E, 0x00, 0x00, 0x00   ; 'U'
    db 0x00, 0x00, 0x00, 0x21, 0x21, 0x12, 0x12, 0x12, 0x0C, 0x0C, 0x0C, 0x00, 0x00, 0x00   ; 'V'
    db 0x00, 0x00, 0x00, 0x41, 0x49, 0x49, 0x55, 0x36, 0x36, 0x22, 0x22, 0x00, 0x00, 0x00   ; 'W'
    db 0x00, 0x00, 0x00, 0x21, 0x12, 0x12, 0x0C, 0x0C, 0x12, 0x12, 0x21, 0x00, 0x00, 0x00   ; 'X'
    db 0x00, 0x00, 0x00, 0x63, 0x22, 0x14, 0x1C, 0x08, 0x08, 0x08, 0x08, 0x00, 0x00, 0x00   ; 'Y'
    db 0x00, 0x00, 0x00, 0x3F, 0x02, 0x02, 0x04, 0x08, 0x18, 0x10, 0x3F, 0x00, 0x00, 0x00   ; 'Z'
    db 0x00, 0x00, 0x18, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x18, 0x00, 0x00   ; '['
    db 0x00, 0x00, 0x00, 0x20, 0x10, 0x10, 0x08, 0x08, 0x08, 0x04, 0x04, 0x02, 0x00, 0x00   ; 'x5C'
    db 0x00, 0x00, 0x18, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x18, 0x00, 0x00   ; ']'
    db 0x00, 0x00, 0x00, 0x18, 0x24, 0x42, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; '^'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x7F   ; '_'
    db 0x00, 0x00, 0x08, 0x04, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00   ; '`'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x3C, 0x02, 0x1E, 0x22, 0x22, 0x1E, 0x00, 0x00, 0x00   ; 'a'
    db 0x00, 0x00, 0x20, 0x20, 0x20, 0x3C, 0x22, 0x22, 0x22, 0x22, 0x3C, 0x00, 0x00, 0x00   ; 'b'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x30, 0x20, 0x20, 0x30, 0x1E, 0x00, 0x00, 0x00   ; 'c'
    db 0x00, 0x00, 0x02, 0x02, 0x02, 0x1E, 0x22, 0x22, 0x22, 0x22, 0x1E, 0x00, 0x00, 0x00   ; 'd'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1C, 0x22, 0x3E, 0x20, 0x20, 0x1E, 0x00, 0x00, 0x00   ; 'e'
    db 0x00, 0x00, 0x06, 0x08, 0x08, 0x3E, 0x08, 0x08, 0x08, 0x08, 0x08, 0x00, 0x00, 0x00   ; 'f'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x22, 0x22, 0x22, 0x22, 0x1E, 0x02, 0x1C, 0x00   ; 'g'
    db 0x00, 0x00, 0x20, 0x20, 0x20, 0x2C, 0x32, 0x22, 0x22, 0x22, 0x22, 0x00, 0x00, 0x00   ; 'h'
    db 0x00, 0x00, 0x08, 0x00, 0x00, 0x38, 0x08, 0x08, 0x08, 0x08, 0x3E, 0x00, 0x00, 0x00   ; 'i'
    db 0x00, 0x00, 0x08, 0x00, 0x00, 0x38, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x30, 0x00   ; 'j'
    db 0x00, 0x00, 0x20, 0x20, 0x20, 0x24, 0x28, 0x30, 0x28, 0x24, 0x22, 0x00, 0x00, 0x00   ; 'k'
    db 0x00, 0x00, 0x70, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x0C, 0x00, 0x00, 0x00   ; 'l'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x3E, 0x2A, 0x2A, 0x2A, 0x2A, 0x2A, 0x00, 0x00, 0x00   ; 'm'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x2C, 0x32, 0x22, 0x22, 0x22, 0x22, 0x00, 0x00, 0x00   ; 'n'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1C, 0x22, 0x22, 0x22, 0x22, 0x1C, 0x00, 0x00, 0x00   ; 'o'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x3C, 0x22, 0x22, 0x22, 0x22, 0x3C, 0x20, 0x20, 0x00   ; 'p'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x22, 0x22, 0x22, 0x22, 0x1E, 0x02, 0x02, 0x00   ; 'q'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x12, 0x10, 0x10, 0x10, 0x10, 0x00, 0x00, 0x00   ; 'r'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x1E, 0x20, 0x38, 0x06, 0x02, 0x3C, 0x00, 0x00, 0x00   ; 's'
    db 0x00, 0x00, 0x00, 0x10, 0x10, 0x7C, 0x10, 0x10, 0x10, 0x10, 0x1C, 0x00, 0x00, 0x00   ; 't'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x22, 0x22, 0x22, 0x22, 0x22, 0x1E, 0x00, 0x00, 0x00   ; 'u'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x22, 0x22, 0x14, 0x14, 0x14, 0x08, 0x00, 0x00, 0x00   ; 'v'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x02, 0x02, 0x54, 0x54, 0x28, 0x28, 0x00, 0x00, 0x00   ; 'w'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x36, 0x14, 0x08, 0x08, 0x14, 0x36, 0x00, 0x00, 0x00   ; 'x'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x22, 0x24, 0x14, 0x14, 0x18, 0x08, 0x10, 0x30, 0x00   ; 'y'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x3E, 0x04, 0x0C, 0x18, 0x10, 0x3E, 0x00, 0x00, 0x00   ; 'z'
    db 0x00, 0x00, 0x0E, 0x08, 0x08, 0x08, 0x30, 0x08, 0x08, 0x08, 0x08, 0x0E, 0x00, 0x00   ; '{'
    db 0x00, 0x00, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x08, 0x00   ; '|'
    db 0x00, 0x00, 0x38, 0x08, 0x08, 0x08, 0x06, 0x08, 0x08, 0x08, 0x08, 0x38, 0x00, 0x00   ; '}'
    db 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x38, 0x07, 0x00, 0x00, 0x00, 0x00, 0x00   ; '~'

.rd_k:
    dq 0x0000000000000000   ; ZERO = 0.0
    dq 0x3FE0000000000000   ; HALF = 0.5
    dq 0x3FF0000000000000   ; ONE = 1.0
    dq 0x4000000000000000   ; TWO = 2.0
    dq 0x4004000000000000   ; TWOHALF = 2.5
    dq 0x4014000000000000   ; FIVE = 5.0
    dq 0x4024000000000000   ; TEN = 10.0
    dq 0x3FA999999999999A   ; PAD = 0.05
    dq 0x3E112E0BE826D695   ; EPS = 1e-09
    dq 0x3FD999999999999A   ; FOUR10 = 0.4
    dq 0x7E37E43C8800759C   ; BIG = 1e+300
    dq 0xFE37E43C8800759C   ; NBIG = -1e+300
    dq 0xBFE0000000000000   ; NHALF = -0.5
    dq 0x3FD0000000000000   ; QUART = 0.25
    dq 0x3FC0000000000000   ; EIGHTH = 0.125
    dq 0x3FF8000000000000   ; ONEHALF = 1.5
    dq 0x4059000000000000   ; HUNDRED = 100.0
    dq 0x8000000000000000   ; SIGNMASK
    dq 0x7FFFFFFFFFFFFFFF   ; ABSMASK
    dq 0x3EB0C6F7A0B5ED8D   ; E6 = 1e-06
    dq 0x406FE00000000000   ; D255 = 255.0
.redraw:
    ; Repaint the whole framebuffer at the current size: white background,
    ; chart (bars stub only), dark title bar, three controls on the right.
    mov rbx, qword [rsp + 4088]
    mov edx, dword [rsp + 4040]
    mov ecx, dword [rsp + 4044]
    imul ecx, edx
    mov rdi, rbx
    mov eax, 0xFFFFFFFF
    rep stosd
    jmp .rd_bars
.rd_bars_done:
    cmp dword [rsp + 4036], 2
    je .redraw_ret_save
    mov rdi, rbx
    mov eax, dword [rsp + 4040]
    imul eax, eax, 24
    mov ecx, eax
    mov eax, 0xFF252A33
    rep stosd
    xor r8d, r8d                     ; control index 0..2
.rd_btn:
    mov eax, dword [rsp + 4040]
    sub eax, 50
    mov edx, r8d
    shl edx, 4
    add eax, edx                     ; x0 = w - 50 + 16 * i
    lea rsi, [rel .rd_colors]
    mov r9d, dword [rsi + r8 * 4]
    mov r11d, 8
.rd_btn_y:
    mov edx, r11d
    imul edx, dword [rsp + 4040]
    add edx, eax
    movsxd rdx, edx
    lea rdi, [rbx + rdx * 4]
    mov ecx, 8
.rd_btn_x:
    mov dword [rdi], r9d
    add rdi, 4
    dec ecx
    jnz .rd_btn_x
    inc r11d
    cmp r11d, 16
    jne .rd_btn_y
    inc r8d
    cmp r8d, 3
    jne .rd_btn
    cmp dword [rsp + 4036], 0
    je .redraw_ret_init
    jmp .redraw_ret_resize
.rd_colors: dd 0xFFFF5F57, 0xFFFFBD2E, 0xFF28C840

; ===================== savefig: render off-screen and write a PNG =====================
.sv_entry:
    mov eax, 640
    mov ecx, 420
    mov rdx, qword [rel .pf_state]
    mov esi, dword [rdx + 72]
    test esi, esi
    jz .sv_h
    mov eax, esi
.sv_h:
    mov esi, dword [rdx + 80]
    test esi, esi
    jz .sv_s
    mov ecx, esi
.sv_s:
    mov dword [rsp + 4040], eax
    mov dword [rsp + 4096], ecx      ; output height
    add ecx, 24                      ; the renderer reserves a 24 px title-bar band; it is cropped
    mov dword [rsp + 4044], ecx
    mov dword [rsp + 4048], 0
    imul ecx, eax
    shl rcx, 2
    mov qword [rsp + 4104], rcx      ; framebuffer bytes
    mov rsi, rcx
    mov eax, 9
    xor edi, edi
    mov edx, 3
    mov r10d, 0x22
    mov r8, -1
    xor r9d, r9d
    syscall
    cmp rax, -4096
    ja .sv_fail
    mov rbx, rax
    mov qword [rsp + 4088], rax
    mov dword [rsp + 4036], 2
    jmp .redraw

.redraw_ret_save:
    ; raw scanlines: filter byte 0 + RGB, cropped to the figure
    mov eax, dword [rsp + 4040]
    mov ecx, dword [rsp + 4096]
    lea edx, [rax + rax*2 + 1]
    imul rdx, rcx
    mov qword [rsp + 4112], rdx      ; raw size
    mov rax, rdx
    shr rax, 16
    inc rax
    lea rax, [rax + rax*4]
    lea rsi, [rdx + rax + 1024]
    add rsi, rdx                     ; raw + out
    mov qword [rsp + 4120], rsi      ; mapping size
    mov eax, 9
    xor edi, edi
    mov edx, 3
    mov r10d, 0x22
    mov r8, -1
    xor r9d, r9d
    syscall
    cmp rax, -4096
    ja .sv_unmap_fb
    mov qword [rsp + 4128], rax      ; raw base
    mov r8, rax
    mov eax, dword [rsp + 4040]
    imul eax, eax, 24                ; skip the 24-row band
    lea rsi, [rbx + rax*4]
    xor r9d, r9d
.sv_row:
    cmp r9d, dword [rsp + 4096]
    jge .sv_raw_done
    mov byte [r8], 0
    inc r8
    mov ecx, dword [rsp + 4040]
.sv_px:
    mov eax, dword [rsi]
    mov edx, eax
    shr edx, 16
    mov byte [r8], dl
    mov edx, eax
    shr edx, 8
    mov byte [r8 + 1], dl
    mov byte [r8 + 2], al
    add r8, 3
    add rsi, 4
    dec ecx
    jnz .sv_px
    inc r9d
    jmp .sv_row
.sv_raw_done:
    mov rax, qword [rsp + 4128]
    add rax, qword [rsp + 4112]
    add rax, 16
    mov qword [rsp + 4136], rax      ; out base
    mov r9, rax
    mov rax, 0x0A1A0A0D474E5089
    mov qword [r9], rax
    add r9, 8
    ; IHDR
    mov dword [r9], 0x0D000000
    mov dword [r9 + 4], 0x52444849
    mov eax, dword [rsp + 4040]
    bswap eax
    mov dword [r9 + 8], eax
    mov eax, dword [rsp + 4096]
    bswap eax
    mov dword [r9 + 12], eax
    mov byte [r9 + 16], 8
    mov byte [r9 + 17], 2
    mov byte [r9 + 18], 0
    mov byte [r9 + 19], 0
    mov byte [r9 + 20], 0
    lea rsi, [r9 + 4]
    mov ecx, 17
    call .sv_crc
    bswap eax
    mov dword [r9 + 21], eax
    add r9, 25
    ; IDAT: zlib stream of stored blocks
    mov qword [rsp + 4144], r9       ; chunk start
    mov dword [r9 + 4], 0x54414449
    mov byte [r9 + 8], 0x78
    mov byte [r9 + 9], 0x01
    add r9, 10
    mov dword [rsp + 4152], 1        ; adler a
    mov dword [rsp + 4156], 0        ; adler b
    mov rsi, qword [rsp + 4128]      ; src
    mov rdx, qword [rsp + 4112]      ; remaining
.sv_blk:
    mov rcx, rdx
    cmp rcx, 65535
    jle .sv_c
    mov ecx, 65535
.sv_c:
    xor eax, eax
    cmp rdx, 65535
    jg .sv_nf
    mov eax, 1
.sv_nf:
    mov byte [r9], al
    mov word [r9 + 1], cx
    mov eax, ecx
    not eax
    mov word [r9 + 3], ax
    add r9, 5
    mov qword [rsp + 4160], rdx
    mov qword [rsp + 4168], rcx
    ; adler32 over the chunk
    mov r10d, dword [rsp + 4152]
    mov r11d, dword [rsp + 4156]
    mov r8, rcx
.sv_ad:
    test r8, r8
    jz .sv_ad_done
    movzx eax, byte [rsi]
    add r10d, eax
    cmp r10d, 65521
    jb .sv_a1
    sub r10d, 65521
.sv_a1:
    add r11d, r10d
    cmp r11d, 65521
    jb .sv_a2
    sub r11d, 65521
.sv_a2:
    inc rsi
    dec r8
    jmp .sv_ad
.sv_ad_done:
    mov dword [rsp + 4152], r10d
    mov dword [rsp + 4156], r11d
    mov rcx, qword [rsp + 4168]
    sub rsi, rcx                     ; rewind to copy the chunk
    mov rdi, r9
    rep movsb                        ; rsi/rdi advance past the chunk
    mov r9, rdi
    mov rdx, qword [rsp + 4160]
    sub rdx, qword [rsp + 4168]
    jg .sv_blk
    mov eax, dword [rsp + 4156]
    shl eax, 16
    or eax, dword [rsp + 4152]
    bswap eax
    mov dword [r9], eax
    add r9, 4
    mov rdx, qword [rsp + 4144]
    mov rax, r9
    sub rax, rdx
    sub rax, 8
    bswap eax
    mov dword [rdx], eax             ; IDAT length
    lea rsi, [rdx + 4]
    mov rcx, r9
    sub rcx, rsi
    call .sv_crc
    bswap eax
    mov dword [r9], eax
    add r9, 4
    ; IEND
    mov dword [r9], 0
    mov dword [r9 + 4], 0x444E4549
    mov dword [r9 + 8], 0x826042AE
    add r9, 12
    sub r9, qword [rsp + 4136]
    mov qword [rsp + 4144], r9       ; total bytes to write
    mov rax, qword [rel .pf_state]
    lea rdi, [rax + 3800]
    mov esi, 0x241
    mov edx, 0x1A4
    mov eax, 2
    syscall
    test rax, rax
    js .sv_unmap_all
    mov qword [rsp + 4152], rax      ; fd
    mov rsi, qword [rsp + 4136]
    mov rdx, qword [rsp + 4144]
.sv_w:
    test rdx, rdx
    jle .sv_wd
    mov rdi, qword [rsp + 4152]
    mov qword [rsp + 4160], rsi
    mov qword [rsp + 4168], rdx
    mov eax, 1
    syscall
    test rax, rax
    jle .sv_wd
    mov rsi, qword [rsp + 4160]
    add rsi, rax
    mov rdx, qword [rsp + 4168]
    sub rdx, rax
    jmp .sv_w
.sv_wd:
    mov rdi, qword [rsp + 4152]
    mov eax, 3
    syscall
.sv_unmap_all:
    mov rdi, qword [rsp + 4128]
    mov rsi, qword [rsp + 4120]
    mov eax, 11
    syscall
.sv_unmap_fb:
    mov rdi, qword [rsp + 4088]
    mov rsi, qword [rsp + 4104]
    mov eax, 11
    syscall
.sv_fail:
    add rsp, 65536
    xor eax, eax
    mov edx, 1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.sv_crc:                             ; rsi = data, ecx = length -> eax = CRC-32; clobbers rsi, ecx, edx, r8d
    mov eax, 0xFFFFFFFF
.sc_b:
    test ecx, ecx
    jz .sc_d
    movzx edx, byte [rsi]
    xor eax, edx
    mov edx, 8
.sc_bit:
    mov r8d, eax
    shr eax, 1
    and r8d, 1
    neg r8d
    and r8d, 0xEDB88320
    xor eax, r8d
    dec edx
    jnz .sc_bit
    inc rsi
    dec ecx
    jmp .sc_b
.sc_d:
    not eax
    ret

.win_close_cleanup:
    ; Close immediately when the compositor requests window closure.
    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall
    add rsp, 65536
    xor rax, rax             ; return 0
    mov rdx, 1               ; INT tag = 1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.win_do_sleep:
    mov qword [rsp], 2       ; tv_sec = 2
    mov qword [rsp + 8], 0   ; tv_nsec = 0
    mov rsi, 0
    mov rdi, rsp
    mov rax, 35              ; sys_nanosleep
    syscall

    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall

    add rsp, 65536
    xor rax, rax             ; return 0
    mov rdx, 1               ; INT tag = 1
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

.close_no_display:
    mov rdi, r14
    mov rax, 3               ; sys_close
    syscall
    add rsp, 65536

.no_display:
    mov rdi, 2               ; STDERR
    lea rsi, [rel .no_display_msg]
    mov rdx, 33              ; len
    mov rax, 1               ; sys_write
    syscall
    mov rdi, 101             ; exit 101
    mov rax, 60              ; sys_exit
    syscall
.no_display_msg: db "RuntimeError: cannot open display", 10
.msg_missing_global_bars: db "wayland: missing global", 10
.msg_display_error_bars: db "wayland: display error", 10
.msg_no_configure_bars: db "wayland: no configure", 10
_stub_x86_bars_end:
