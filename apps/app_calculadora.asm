;=======================================================================
; App Calculadora
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

section .text
;=======================================================================
; calc_init
;=======================================================================
global calc_init
calc_init:
    mov rcx, 96
    xor rax, rax
    mov [rsi], rax
    ret

;=======================================================================
; calc_render
; RSI = datos
;=======================================================================
global calc_render
calc_render:
    PUSH_ALL
    
    lea rsi, [.pos_calc]
    mov rdi, 1
    mov rdx, 8
    SYSCALL SYS_WRITE
    
    lea rsi, [.title]
    mov rdi, 1
    call .strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    lea rsi, [.disp]
    mov rdi, 1
    call .strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    POP_ALL
    ret

.pos_calc:
    db ESC, "[5;15H"
.title:
    db "      == CALCULADORA ==", 10, 10, 0
.disp:
    db "Num: _", 10, 10
    db "+ - * /", 10
    db "ENTER=calcular, C=limpiar", 10, 0

.strlen:
    push rcx
    push rsi
    xor rax, rax
    mov rcx, -1
    xor al, al
    repnz scasb
    not rcx
    dec rcx
    mov rax, rcx
    pop rsi
    pop rcx
    ret

;=======================================================================
; calc_input
;=======================================================================
global calc_input
calc_input:
    ret