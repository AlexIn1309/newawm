; AWM - Window Manager - Debug Build
SYS_WRITE equ 1
SYS_READ  equ 0
SYS_EXIT equ 60

section .text
; Quitamos init_apps de global
global run_app
; Declaramos que init_apps viene de otro archivo
extern init_apps 

; Ya NO definimos init_apps aquí, el linker la tomará de app_manager.asm

run_app:
    call cls_screen
    call draw_frame
    call draw_nav
    call show_app
    
wait_loop:
    call read_input
    cmp byte [buf], 0
    je wait_loop
    
    cmp byte [buf], 9 ; TAB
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

; --- Funciones de soporte ---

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
    ; Aquí podrías usar 'get_current_app_render' de tu app_manager más adelante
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
; IMPORTANTE: Agregados los ceros terminales para evitar basura en pantalla
cls_seq: db 0x1B, "[2J", 0x1B, "[1;1H", 0
frame_top: db "+------------------------------------------------------------------------------+", 10, 0
frame_mid: db "|                                                                              |", 10, 0
frame_bot: db "+------------------------------------------------------------------------------+", 10, 0
nav_msg: db 10, "[Welcome] [Gato] [Calc]", 10, 10, 0

; Asegúrate de que msg_wel, msg_gato y msg_calc también terminen en , 0 como ya los tienes
