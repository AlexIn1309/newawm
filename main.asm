;=======================================================================
; AWM - Administrador de Ventanas Modular
; main.asm - Entry point
;=======================================================================
SYS_EXIT equ 60

section .text
global _start
extern init_apps, run_app

_start:
    call init_apps
    call run_app
    mov rdi, 0
    mov rax, SYS_EXIT
    syscall