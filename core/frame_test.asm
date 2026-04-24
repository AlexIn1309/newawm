;=======================================================================
; Marco con posicionamiento ANSI - x86_64 NASM
; Ejemplo simple usando syscall write
;=======================================================================
SYS_WRITE equ 1
SYS_READ  equ 0
SYS_EXIT equ 60
SYS_TIME equ 201
ESC     equ 0x1B

section .data
;Posiciones ANSI [fila;columnaH
pos_tl  db ESC, "[1;1H"    ; Esquina sup-izq
pos_tr  db ESC, "[1;80H"   ; Esquina sup-der
pos_bl  db ESC, "[24;1H"   ; Esquina inf-izq
pos_br  db ESC, "[24;80H"   ; Esquina inf-der

;Caracteres del marco
c_tl db "+"           ;Esquina sup-izq
c_tr db "+"           ;Esquina sup-der
c_bl db "+"           ;Esquina inf-izq
c_br db "+"           ;Esquina inf-der
c_h  db "-"           ; Linea horizontal
c_v  db "|"           ; Linea vertical

section .text
global _start

_start:
    ; Limpiar pantalla
    call screen_clear
    
    ; Dibujar marco
    call draw_frame
    
    ; Mensaje dentro
    mov rsi, msg_test
    call puts
    
    ; Salir
    mov rdi, 0
    mov rax, SYS_EXIT
    syscall

;=======================================================================
; screen_clear - Limpiar pantalla con ANSI
;=======================================================================
screen_clear:
    mov rdi, 1
    mov rsi, cls_seq
    mov rdx, 7
    mov rax, SYS_WRITE
    syscall
    ret

cls_seq db ESC, "[2J", ESC, "[1;1H"

;=======================================================================
; draw_frame - Dibujar marco 80x24
;=======================================================================
draw_frame:
    push rsi rdi rdx rax
    
    ; --- ESQUINAS ---
    ; Esquina sup-izq
    mov rdi, 1
    mov rsi, pos_tl
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_tl
    mov rdx, 1
    
    ; Linea horizontal sup (78-)
    mov rdi, 1
    mov rsi, pos_top
    mov rdx, 5
    mov rax, SYS_WRITE
    
    ;Esquina sup-der
    mov rdi, 1
    mov rsi, pos_tr
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_tr
    mov rdx, 1
    
    ;竖 Laterales (fila 2 a 23)
    mov rcx, 22          ; 22 lineas
.side_loop:
    ; Lado izq
    mov rdi, 1
    mov rsi, pos_left
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_v
    mov rdx, 1
    
    ; Lado der (posicion columna 80)
    mov rdi, 1
    mov rsi, pos_right
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_v
    mov rdx, 1
    loop .side_loop
    
    ; --- ESQUINAS INF ---
    mov rdi, 1
    mov rsi, pos_bl
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_bl
    mov rdx, 1
    
    mov rdi, 1
    mov rsi, pos_bot
    mov rdx, 5
    mov rax, SYS_WRITE
    
    mov rdi, 1
    mov rsi, pos_br
    mov rdx, 5
    mov rax, SYS_WRITE
    mov rdi, 1
    mov rsi, c_br
    mov rdx, 1
    
    pop rax rdx rdi rsi
    ret

;Posiciones
pos_top   db ESC, "[1;2H"
pos_bot   db ESC, "[24;2H"
pos_left db ESC, "[2;1H"
pos_right db ESC, "[2;80H"

puts:
    push rcx
    xor rcx, rcx
.c:
    cmp byte [rsi+rcx], 0
    je .e
    inc rcx
    jmp .c
.e:
    mov rdx, rcx
    mov rax, SYS_WRITE
    syscall
    pop rcx
    ret

msg_test:
    db 10, 10, "  AWM - Marco de ejemplo  ", 10, 10, 0

section .data
msg db "Hello", 0