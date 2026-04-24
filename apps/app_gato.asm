;=======================================================================
; App Gato - Tres en Raya
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

section .text
;=======================================================================
; gato_init
; RSI = zona de memoria (256 bytes)
;=======================================================================
global gato_init
gato_init:
    mov rcx, 12
    xor rax, rax
    mov [rsi], rax
    mov byte [rsi + 9], 1
    mov byte [rsi + 10], 1
    ret

;=======================================================================
; gato_render
; RSI = datos
;=======================================================================
global gato_render
gato_render:
    PUSH_ALL
    
    lea rsi, [.pos_game]
    mov rdi, 1
    mov rdx, 8
    SYSCALL SYS_WRITE
    
    lea rsi, [.title]
    mov rdi, 1
    call .strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    xor r12, r12
.row_loop:
    xor r13, r13
.col_loop:
    add rsi, 12
    movzx rax, byte [r14 + r12]
    
    mov r15b, ' '
    cmp al, 1
    je .is_x
    cmp al, 2
    je .is_o
    jmp .draw
.is_x:
    mov r15b, 'X'
    jmp .draw
.is_o:
    mov r15b, 'O'
.draw:
    mov [.cell], r15b
    
    mov rsi, .cell_open
    mov rdi, 1
    mov rdx, 1
    SYSCALL SYS_WRITE
    
    mov rsi, .cell
    mov rdi, 1
    mov rdx, 1
    SYSCALL SYS_WRITE
    
    mov rsi, .cell_close
    mov rdi, 1
    mov rdx, 1
    SYSCALL SYS_WRITE
    
    inc r13
    cmp r13, 2
    jle .col_loop
    
    mov rsi, .newline
    mov rdi, 1
    mov rdx, 1
    SYSCALL SYS_WRITE
    
    mov rsi, .separator
    mov rdi, 1
    mov rdx, 12
    SYSCALL SYS_WRITE
    
    inc r12
    cmp r12, 2
    jle .row_loop
    
    lea rsi, [.instr]
    mov rdi, 1
    call .strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    POP_ALL
    ret

.pos_game:
    db ESC, "[5;15H"
.title:
    db "    === GATO - Tres en Raya ===", 10, 10
    db "       |   |   ", 10
    db "     --+---+---", 10
    db "       |   |   ", 10
    db "     --+---+---", 10
    db "       |   |   ", 10, 0
.cell_open:
    db "["
.cell:
    db " "
.cell_close:
    db "]"
.newline:
    db 10
.separator:
    db "     --+---+---", 10
.instr:
    db 10, "Casillas: 0-8, ENTER=jugar, R=reiniciar", 10, 0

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
; gato_input
; RDI = evento, RSI = datos
;=======================================================================
global gato_input
gato_input:
    ret