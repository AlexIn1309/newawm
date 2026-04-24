; AWM - Window Manager - Debug Build
SYS_WRITE equ 1
SYS_READ  equ 0
SYS_EXIT equ 60

section .text
global init_apps, run_app

init_apps:
    mov byte [cur], 0
    ret

run_app:
    call cls_screen
    call draw_frame
    call draw_nav
    call show_app
    
wait_loop:
    call read_input
    cmp byte [buf], 0
    je wait_loop
    
    cmp byte [buf], 9
    je do_next
    
    cmp byte [buf], 'Q'
    je do_exit
    cmp byte [buf], 'q'
    je do_exit
    
    jmp wait_loop
    
do_next:
    inc byte [cur]
    cmp byte [cur], 3
    jb redraw
    mov byte [cur], 0
    
redraw:
    call cls_screen
    call draw_frame
    call draw_nav
    call show_app
    jmp wait_loop

do_exit:
    mov rdi, 0
    mov rax, SYS_EXIT
    syscall

cls_screen:
    mov rsi, cls_seq
    mov rdx, 7
    mov rdi, 1
    mov rax, SYS_WRITE
    syscall
    ret

draw_frame:
    mov rsi, frame_top
    call print
    mov rcx, 22
.loop:
    mov rsi, frame_mid
    call print
    loop .loop
    mov rsi, frame_bot
    call print
    ret

draw_nav:
    mov rsi, nav_msg
    call print
    ret

show_app:
    cmp byte [cur], 0
    je .wel
    cmp byte [cur], 1
    je .gato
    mov rsi, msg_calc
    jmp .done
.wel:
    mov rsi, msg_wel
    jmp .done
.gato:
    mov rsi, msg_gato
.done:
    call print
    ret

read_input:
    xor rdi, rdi
    lea rsi, [buf]
    mov rdx, 1
    mov rax, SYS_READ
    syscall
    ret

print:
    push rcx
    xor rcx, rcx
.count:
    cmp byte [rsi + rcx], 0
    je .done
    inc rcx
    jmp .count
.done:
    mov rdx, rcx
    mov rdi, 1
    mov rax, SYS_WRITE
    syscall
    pop rcx
    ret

section .data
cur: db 0
buf: db 0
cls_seq: db 0x1B, "[2J", 0x1B, "[1;1H"
frame_top: db "+------------------------------------------------------------------------------+"
frame_mid: db "|                                                                              |"
frame_bot: db "+------------------------------------------------------------------------------+"
nav_msg: db 10, "[Welcome] [Gato] [Calc]", 10, 10

msg_wel:
    db 10,10
    db "                    ==============================",10
    db "                      AWM - Administrador de Ventanas  ",10
    db "                    ==============================",10,10
    db "                       Bienvenido a AWM x86_64!",10,10
    db "                  Presiona TAB para cambiar de app",10
    db "                  Presiona Q para salir",10,10,0

msg_gato:
    db 10,10
    db "                    === GATO - Tres en Raya ===",10,10
    db "                      | 0 | 1 | 2 ",10
    db "                    --+---+---",10
    db "                      | 3 | 4 | 5 ",10
    db "                    --+---+---",10
    db "                      | 6 | 7 | 8 ",10,10
    db "                  Usa 0-8 para celda",10
    db "                  Enter = confirmar",10,10,0

msg_calc:
    db 10,10
    db "                    == CALCULADORA ==",10,10
    db "                  OPERANDO 1: _",10
    db "                  OPERADOR:   _",10
    db "                  OPERANDO 2: _",10
    db "                  RESULTADO: _",10,10
    db "                  Digitos: 0-9",10
    db "                  Operadores: + - * /",10
    db "                  Enter = calcular",10,10,0