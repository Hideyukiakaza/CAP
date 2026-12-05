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
global emit_x86_bars, emit_x86_window, emit_x86_iws, emit_x86_write, emit_x86_print_int, emit_x86_print_float, emit_x86_print_str, emit_x86_div_zero_trap, emit_x86_overflow_trap, emit_x86_alloc, emit_x86_free, emit_x86_input, emit_x86_type_mismatch_trap, emit_x86_format_int, emit_x86_format_value, emit_x86_oob_trap, emit_x86_print_list, emit_x86_dict_missing_trap, emit_x86_print_dict
global _stub_x86_format_value_call_int_off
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
    mov rdx, rcx             ; len
    mov rsi, r12
    mov rdi, 1               ; STDOUT
    mov rax, 1               ; sys_write
    syscall

    sub rsp, 16
    mov byte [rsp], 10
    mov rdi, 1
    mov rsi, rsp
    mov rdx, 1
    mov rax, 1
    syscall
    add rsp, 16

    pop r12
    pop rbx
    pop rbp
    ret
_stub_x86_print_str_end:



; rdi=value, rsi=tag, rdx=destination; returns rax=next destination.
; Tags: 1=int, 2=float (current runtime's integer fallback), 3=string,
; 4=list, 5=dict.  The helper never writes to stdout.

stub_arm_format_value_bytes:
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
    db 0xC8, 0xFF, 0xFF, 0x97, 0xF7, 0x03, 0x00, 0xAA, 0xB5, 0x06, 0x00, 0x91, 0xEE, 0xFF, 0xFF, 0x17
    db 0xAA, 0x0B, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x28, 0x00, 0x00, 0x14, 0x6A, 0x0F, 0x80, 0x52
    db 0xEA, 0x16, 0x00, 0x38, 0x73, 0x04, 0x00, 0xB4, 0x76, 0x02, 0x40, 0xF9, 0x15, 0x00, 0x80, 0xD2
    db 0xBF, 0x02, 0x16, 0xEB, 0xE2, 0x03, 0x00, 0x54, 0xB5, 0x00, 0x00, 0xB4, 0x8A, 0x05, 0x80, 0x52
    db 0xEA, 0x16, 0x00, 0x38, 0x0A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x78, 0x16, 0x15, 0x8B
    db 0x18, 0x43, 0x00, 0x91, 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x0B, 0x03, 0x40, 0xF9
    db 0x6A, 0x15, 0x40, 0x38, 0x6A, 0x00, 0x00, 0x34, 0xEA, 0x16, 0x00, 0x38, 0xFD, 0xFF, 0xFF, 0x17
    db 0x4A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x4A, 0x07, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38
    db 0x0A, 0x04, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0x00, 0x0B, 0x40, 0xF9, 0x01, 0x0F, 0x40, 0xF9
    db 0x3F, 0x0C, 0x00, 0xF1, 0x41, 0x00, 0x00, 0x54, 0xA1, 0x01, 0x80, 0xD2, 0xE2, 0x03, 0x17, 0xAA
    db 0xA0, 0xFF, 0xFF, 0x97, 0xF7, 0x03, 0x00, 0xAA, 0xB5, 0x06, 0x00, 0x91, 0xE1, 0xFF, 0xFF, 0x17
    db 0xAA, 0x0F, 0x80, 0x52, 0xEA, 0x16, 0x00, 0x38, 0xE0, 0x03, 0x17, 0xAA, 0xF7, 0x63, 0x43, 0xA9
    db 0xF5, 0x5B, 0x42, 0xA9, 0xF3, 0x53, 0x41, 0xA9, 0xFD, 0x7B, 0xC4, 0xA8, 0xC0, 0x03, 0x5F, 0xD6
stub_arm_format_value_bytes_end:
_stub_arm_format_value_call_int_off equ 0x48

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

    mov rdi, r15
    sub rsp, 64
    lea rsi, [rsp + 32]
    call _stub_x86_format_int
    mov rdx, rax
    mov rdi, 1
    mov rax, 1
    syscall
    add rsp, 64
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
_stub_x86_print_list_end:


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

    mov rdi, r15
    sub rsp, 64
    lea rsi, [rsp + 32]
    call _stub_x86_format_int
    mov rdx, rax
    mov rdi, 1
    mov rax, 1
    syscall
    add rsp, 64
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
    call _stub_x86_print_list
    jmp .pd_check_comma

.pd_val_dict:
    mov rdi, r15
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
_stub_x86_print_dict_end:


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
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0x73, 0x0F, 0x00, 0xB4
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x61, 0x0F, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0x74, 0x02, 0x40, 0xF9
    db 0x15, 0x00, 0x80, 0xD2
    db 0xBF, 0x02, 0x14, 0xEB
    db 0xAA, 0x0C, 0x00, 0x54
    db 0x76, 0x42, 0x00, 0x91
    db 0xD6, 0x16, 0x15, 0x8B
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0xC1, 0x02, 0x40, 0xF9
    db 0x02, 0x00, 0x80, 0xD2
    db 0x23, 0x68, 0x62, 0x38
    db 0x63, 0x00, 0x00, 0x34
    db 0x42, 0x04, 0x00, 0x91
    db 0xFD, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0x41, 0x07, 0x80, 0x52
    db 0xE1, 0x07, 0x00, 0x39
    db 0x01, 0x04, 0x80, 0x52
    db 0xE1, 0x0B, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x62, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0xC0, 0x0A, 0x40, 0xF9
    db 0xC1, 0x0E, 0x40, 0xF9
    db 0x3F, 0x0C, 0x00, 0xF1
    db 0xE0, 0x01, 0x00, 0x54
    db 0x3F, 0x10, 0x00, 0xF1
    db 0x60, 0x05, 0x00, 0x54
    db 0x3F, 0x14, 0x00, 0xF1
    db 0x60, 0x05, 0x00, 0x54
    db 0xFF, 0x03, 0x01, 0xD1
    db 0xE1, 0x83, 0x00, 0x91
    db 0xE5, 0xFF, 0xFF, 0x97
    db 0xE2, 0x03, 0x00, 0xAA
    db 0xE1, 0x83, 0x00, 0x91
    db 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x03, 0x01, 0x91
    db 0x23, 0x00, 0x00, 0x14
    db 0xFF, 0x43, 0x00, 0xD1
    db 0xE0, 0x03, 0x00, 0xF9
    db 0x20, 0x00, 0x80, 0xD2
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x23, 0x00, 0x39
    db 0xE1, 0x23, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE0, 0x03, 0x40, 0xF9
    db 0xFF, 0x43, 0x00, 0x91
    db 0xE1, 0x03, 0x00, 0xAA
    db 0x02, 0x00, 0x80, 0xD2
    db 0x23, 0x68, 0x62, 0x38
    db 0x63, 0x00, 0x00, 0x34
    db 0x42, 0x04, 0x00, 0x91
    db 0xFD, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0x05, 0x00, 0x00, 0x14
    db 0x9C, 0xFF, 0xFF, 0x97
    db 0x03, 0x00, 0x00, 0x14
    db 0x9A, 0xFF, 0xFF, 0x97
    db 0x01, 0x00, 0x00, 0x14
    db 0xB5, 0x06, 0x00, 0x91
    db 0xBF, 0x02, 0x14, 0xEB
    db 0xAA, 0x01, 0x00, 0x54
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x81, 0x05, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0x01, 0x04, 0x80, 0x52
    db 0xE1, 0x07, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x42, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0x9B, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0xA1, 0x0F, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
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
    db 0xFD, 0x7B, 0xBD, 0xA9
    db 0xFD, 0x03, 0x00, 0x91
    db 0xF3, 0x53, 0x01, 0xA9
    db 0xF5, 0x5B, 0x02, 0xA9
    db 0xF3, 0x03, 0x00, 0xAA
    db 0x13, 0x0B, 0x00, 0xB4
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x61, 0x0B, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0x74, 0x02, 0x40, 0xF9
    db 0x15, 0x00, 0x80, 0xD2
    db 0xBF, 0x02, 0x14, 0xEB
    db 0x4A, 0x08, 0x00, 0x54
    db 0x76, 0x42, 0x00, 0x91
    db 0xD6, 0x12, 0x15, 0x8B
    db 0xC0, 0x02, 0x40, 0xF9
    db 0xC1, 0x06, 0x40, 0xF9
    db 0x3F, 0x0C, 0x00, 0xF1
    db 0xA0, 0x01, 0x00, 0x54
    db 0x3F, 0x10, 0x00, 0xF1
    db 0x20, 0x05, 0x00, 0x54
    db 0xFF, 0x03, 0x01, 0xD1
    db 0xE1, 0x83, 0x00, 0x91
    db 0x01, 0x00, 0x00, 0x94
    db 0xE2, 0x03, 0x00, 0xAA
    db 0xE1, 0x83, 0x00, 0x91
    db 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x03, 0x01, 0x91
    db 0x21, 0x00, 0x00, 0x14
    db 0xFF, 0x43, 0x00, 0xD1
    db 0xE0, 0x03, 0x00, 0xF9
    db 0x20, 0x00, 0x80, 0xD2
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x23, 0x00, 0x39
    db 0xE1, 0x23, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xE0, 0x03, 0x40, 0xF9
    db 0xFF, 0x43, 0x00, 0x91
    db 0xE1, 0x03, 0x00, 0xAA
    db 0x02, 0x00, 0x80, 0xD2
    db 0x23, 0x68, 0x62, 0x38
    db 0x63, 0x00, 0x00, 0x34
    db 0x42, 0x04, 0x00, 0x91
    db 0xFD, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x41, 0x04, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0x03, 0x00, 0x00, 0x14
    db 0xBD, 0xFF, 0xFF, 0x97
    db 0x01, 0x00, 0x00, 0x14
    db 0xB5, 0x06, 0x00, 0x91
    db 0xBF, 0x02, 0x14, 0xEB
    db 0xAA, 0x01, 0x00, 0x54
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0x81, 0x05, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0x01, 0x04, 0x80, 0x52
    db 0xE1, 0x07, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x42, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0xBE, 0xFF, 0xFF, 0x17
    db 0x20, 0x00, 0x80, 0xD2
    db 0xFF, 0x43, 0x00, 0xD1
    db 0xA1, 0x0B, 0x80, 0x52
    db 0xE1, 0x03, 0x00, 0x39
    db 0xE1, 0x03, 0x00, 0x91
    db 0x22, 0x00, 0x80, 0xD2
    db 0x08, 0x08, 0x80, 0xD2
    db 0x01, 0x00, 0x00, 0xD4
    db 0xFF, 0x43, 0x00, 0x91
    db 0xF5, 0x5B, 0x42, 0xA9
    db 0xF3, 0x53, 0x41, 0xA9
    db 0xFD, 0x7B, 0xC3, 0xA8
    db 0xC0, 0x03, 0x5F, 0xD6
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
    jne .check_globals_done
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

    mov rsi, 320000
    mov rdi, r15
    mov rax, 77              ; sys_ftruncate
    syscall

    mov r9, 0                ; offset = 0
    mov r8, r15              ; fd
    mov r10, 1               ; MAP_SHARED
    mov rdx, 3               ; PROT_READ | PROT_WRITE
    mov rsi, 320000          ; len
    mov rdi, 0               ; addr = NULL
    mov rax, 9               ; sys_mmap
    syscall
    test rax, rax
    js .try_x11
    mov rbx, rax             ; rbx = framebuffer ptr

    mov rcx, 80000
    mov eax, 0xFFFFFFFF
    mov rdi, rbx
    rep stosd
    ; STEP 5: Send wl_shm.create_pool with SCM_RIGHTS
    mov dword [rsp], 5       ; obj 5
    mov dword [rsp + 4], 0x00100000 ; len 16, opcode 0
    mov dword [rsp + 8], 10  ; new_id = 10 (wl_shm_pool)
    mov dword [rsp + 12], 320000 ; size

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
    mov dword [rsp + 16], 400; width = 400
    mov dword [rsp + 20], 200; height = 200
    mov dword [rsp + 24], 1600; stride = 1600
    mov dword [rsp + 28], 0  ; format = 0
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Optional server-side decorations (manager object 12, decoration 13).
    mov eax, dword [rsp + 2044]
    test eax, eax
    jz .cap_no_server_decorations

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
    mov dword [rsp + 48], 12
    mov rdx, 52
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_decoration_manager_v1.get_toplevel_decoration(new_id=13, toplevel=9)
    mov dword [rsp], 12
    mov dword [rsp + 4], 0x00100001 ; len 16, opcode 1
    mov dword [rsp + 8], 13
    mov dword [rsp + 12], 9
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_toplevel_decoration_v1.set_mode(server-side = 2)
    mov dword [rsp], 13
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 2
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

.cap_no_server_decorations:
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
    jne .wl_event_loop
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

    ; Now that xdg_surface.configure has been acknowledged,
    ; attach the buffer and commit the configured surface.
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00140001 ; len 20, wl_surface.attach
    mov dword [rsp + 40], 11 ; buffer ID
    mov dword [rsp + 44], 0 ; x
    mov dword [rsp + 48], 0 ; y
    mov rdx, 20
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

    jmp .wl_keep_open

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
    ; xdg_toplevel.close is object 9, opcode 0, with no payload.
    cmp dword [rsp + 2040], 9
    jne .wl_keep_open
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 0
    jne .wl_keep_open

.wl_close_now:
    jmp .win_close_cleanup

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
    mov r12, rdi             ; list_ptr
    mov r13, rsi             ; list_len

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
    jne .check_globals_done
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

    mov rsi, 320000
    mov rdi, r15
    mov rax, 77              ; sys_ftruncate
    syscall

    mov r9, 0                ; offset = 0
    mov r8, r15              ; fd
    mov r10, 1               ; MAP_SHARED
    mov rdx, 3               ; PROT_READ | PROT_WRITE
    mov rsi, 320000          ; len
    mov rdi, 0               ; addr = NULL
    mov rax, 9               ; sys_mmap
    syscall
    test rax, rax
    js .try_x11
    mov rbx, rax             ; rbx = framebuffer ptr

    ; Clear the 400x200 ARGB framebuffer to white.
    mov rcx, 80000
    mov eax, 0xFFFFFFFF
    mov rdi, rbx
    rep stosd

    ; Render every bar that fits (up to 32), using the largest positive
    ; value as the scale so the tallest bar reaches 180 pixels.
    ; List layout: 8-byte header followed by 16-byte element slots.
    mov rax, r13
    cmp rax, 32
    jle .bars_count_ready
    mov eax, 32
.bars_count_ready:
    mov qword [rsp + 2100], rax ; count
    test rax, rax
    jle .render_done

    mov qword [rsp + 2108], 0  ; max positive value
    xor rax, rax                ; index
.bars_find_max:
    cmp rax, qword [rsp + 2100]
    jge .bars_max_done
    mov rdx, rax
    shl rdx, 4
    mov rcx, qword [r12 + rdx + 8]
    test rcx, rcx
    jle .bars_max_next
    cmp rcx, qword [rsp + 2108]
    jle .bars_max_next
    mov qword [rsp + 2108], rcx
.bars_max_next:
    inc rax
    jmp .bars_find_max

.bars_max_done:
    cmp qword [rsp + 2108], 0
    jle .render_done

    ; 20 px side margins, 8 px gaps; distribute bars across 360 px.
    mov rax, qword [rsp + 2100]
    dec rax
    imul rax, 8
    mov rcx, 360
    sub rcx, rax
    xor rdx, rdx
    div qword [rsp + 2100]
    mov dword [rsp + 2116], eax ; bar width

    mov qword [rsp + 2124], 0  ; current index
.bars_draw_next:
    mov rax, qword [rsp + 2124]
    cmp rax, qword [rsp + 2100]
    jge .render_done

    mov rdx, rax
    shl rdx, 4
    mov rcx, qword [r12 + rdx + 8]
    test rcx, rcx
    jle .bars_skip_draw

    ; height = value * 180 / max, using MUL's 128-bit product.
    mov rax, rcx
    mov r11, 180
    mul r11
    div qword [rsp + 2108]
    mov qword [rsp + 2136], rax ; height (0..180)
    mov rax, qword [rsp + 2124]
    mov ecx, dword [rsp + 2116]
    add ecx, 8
    imul rax, rcx
    add rax, 20
    mov qword [rsp + 2144], rax ; x start
    mov rax, 190
    sub rax, qword [rsp + 2136]
    mov qword [rsp + 2152], rax ; y start

    mov r8, qword [rsp + 2152]
.bars_y_loop:
    cmp r8, 190
    jge .bars_skip_draw
    mov r10, qword [rsp + 2144]
.bars_x_loop:
    mov eax, dword [rsp + 2116]
    add rax, qword [rsp + 2144]
    cmp r10, rax
    jge .bars_next_y
    mov rcx, r8
    imul rcx, 400
    add rcx, r10
    mov dword [rbx + rcx * 4], 0xFF2060FF
    inc r10
    jmp .bars_x_loop
.bars_next_y:
    inc r8
    jmp .bars_y_loop

.bars_skip_draw:
    inc qword [rsp + 2124]
    jmp .bars_draw_next

.render_done:
    ; STEP 5: Send wl_shm.create_pool with SCM_RIGHTS
    mov dword [rsp], 5       ; obj 5
    mov dword [rsp + 4], 0x00100000 ; len 16, opcode 0
    mov dword [rsp + 8], 10  ; new_id = 10 (wl_shm_pool)
    mov dword [rsp + 12], 320000 ; size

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
    mov dword [rsp + 16], 400; width = 400
    mov dword [rsp + 20], 200; height = 200
    mov dword [rsp + 24], 1600; stride = 1600
    mov dword [rsp + 28], 0  ; format = 0
    mov rdx, 32
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; Optional server-side decorations (manager object 12, decoration 13).
    mov eax, dword [rsp + 2044]
    test eax, eax
    jz .cap_no_server_decorations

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
    mov dword [rsp + 48], 12
    mov rdx, 52
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_decoration_manager_v1.get_toplevel_decoration(new_id=13, toplevel=9)
    mov dword [rsp], 12
    mov dword [rsp + 4], 0x00100001 ; len 16, opcode 1
    mov dword [rsp + 8], 13
    mov dword [rsp + 12], 9
    mov rdx, 16
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

    ; zxdg_toplevel_decoration_v1.set_mode(server-side = 2)
    mov dword [rsp], 13
    mov dword [rsp + 4], 0x000C0001 ; len 12, opcode 1
    mov dword [rsp + 8], 2
    mov rdx, 12
    mov rsi, rsp
    mov rdi, r14
    mov rax, 1
    syscall

.cap_no_server_decorations:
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
    jne .wl_event_loop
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

    ; Now that xdg_surface.configure has been acknowledged,
    ; attach the buffer and commit the configured surface.
    mov dword [rsp + 32], 7
    mov dword [rsp + 36], 0x00140001 ; len 20, wl_surface.attach
    mov dword [rsp + 40], 11 ; buffer ID
    mov dword [rsp + 44], 0 ; x
    mov dword [rsp + 48], 0 ; y
    mov rdx, 20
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

    jmp .wl_keep_open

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
    ; xdg_toplevel.close is object 9, opcode 0, with no payload.
    cmp dword [rsp + 2040], 9
    jne .wl_keep_open
    cmp dword [rsp + 2032], 0
    jne .wl_keep_open
    cmp dword [rsp + 2044], 0
    jne .wl_keep_open

.wl_close_now:
    jmp .win_close_cleanup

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
