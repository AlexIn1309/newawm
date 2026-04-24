;=======================================================================
; Terminal simple
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

section .data
term_dev db "/dev/tty", 0

section .text
global terminal_init, terminal_restore, terminal_write, terminal_read, get_terminal_fd

terminal_init:
    mov rdi, term_dev
    mov rsi, 0x0002
    mov rdx, 0
    mov rax, SYS_OPEN
    syscall
    
    test rax, rax
    js .err
    mov [term_fd], rax
    
    ; Guardar atributos
    mov rdi, rax
    lea rsi, [old_attr]
    mov rdx, 60
    mov rax, 215
    syscall
    
    ; Cambiar a modo raw
    mov rdi, [term_fd]
    lea rsi, [new_attr]
    mov rdx, 60
    mov rax, 215
    syscall
    
    ; Limpiar flags
    lea rdi, [new_attr + 12]
    mov eax, [rdi]
    and eax, 0xFFFFFFF7
    mov [rdi], eax
    
    mov byte [new_attr + 20], 1
    mov byte [new_attr + 21], 0
    
    ; Aplicar
    mov rdi, [term_fd]
    lea rsi, [new_attr]
    mov rdx, 60
    mov rax, 54
    syscall
    
    ret
    
.err:
    mov rax, -1
    ret

term_fd:
    dq 0

old_attr:
    resb 60
new_attr:
    resb 60

terminal_restore:
    mov rdi, [term_fd]
    lea rsi, [old_attr]
    mov rdx, 60
    mov rax, 54
    syscall
    mov rdi, [term_fd]
    mov rax, 3
    syscall
    ret

terminal_write:
    mov rdi, 1
    SYSCALL SYS_WRITE
    ret

terminal_read:
    mov rdi, [term_fd]
    lea rsi, [.buf]
    mov rdx, 1
    SYSCALL SYS_READ
    test rax, rax
    jle .n
    movzx rax, byte [.buf]
    ret
.n:
    xor rax, rax
    ret

.buf:
    db 0

get_terminal_fd:
    mov rax, [term_fd]
    ret