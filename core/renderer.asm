;=======================================================================
; Renderer - Dibujar barra de tareas y contenido de apps
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

extern get_current_app_name, get_current_app_data, get_current_app_render

section .data
ansi_home    db ESC, "[1;1H"
ansi_clear  db ESC, "[2J"
ansi_normal db ESC, "[0m"
ansi_green  db ESC, "[1;32m"
ansi_cyan   db ESC, "[1;36m"
ansi_yellow db ESC, "[1;33m"
ansi_blue   db ESC, "[1;34m"

section .text
;=======================================================================
; renderer_frame
;=======================================================================
global renderer_frame
renderer_frame:
    PUSH_ALL
    call render_taskbar
    call render_current_app
    POP_ALL
    ret

;=======================================================================
; render_taskbar
;=======================================================================
render_taskbar:
    PUSH_ALL
    
    ; Ir a inicio
    lea rsi, [ansi_home]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    ; Color azul
    lea rsi, [ansi_blue]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    ; Barra de tareas
    mov rsi, .taskbar_bg
    mov rdi, 1
    mov rdx, 80
    SYSCALL SYS_WRITE
    
    ; Nombre de app
    call get_current_app_name
    mov r12, rax
    
    ; Posicionar para nombre
    lea rsi, [ansi_home]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    mov rsi, .pipe
    mov rdi, 1
    mov rdx, 1
    SYSCALL SYS_WRITE
    
    ; Color amarillo
    lea rsi, [ansi_yellow]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    ; Escribir nombre
    mov rsi, r12
    call .strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    ; Obtener y dibujar reloj
    call render_clock
    
    ; Reset color
    lea rsi, [ansi_normal]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    POP_ALL
    ret

.taskbar_bg:
    db "================================================================================", 10, 0
.pipe:
    db "|", 0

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
; render_clock
;=======================================================================
render_clock:
    PUSH_ALL
    
    ; Posicionar en columna 70
    lea rsi, [ansi_home]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    lea rsi, [ansi_cyan]
    mov rdi, 1
    mov rdx, 4
    SYSCALL SYS_WRITE
    
    ; Offset a columna 70
    mov rsi, .move_70
    mov rdi, 1
    mov rdx, 6
    SYSCALL SYS_WRITE
    
    ; Obtener tiempo
    lea rdi, [rel .time_buf]
    mov rsi, 0
    mov rax, SYS_TIME
    syscall
    
    ; time_val en rax como seconds since epoch
    ; Simplificar: mostrar solo HH:MM basado en секуconds
    mov r15, rax
    
    ; Convertir a horas locales (UTC-5 para Colombia)
    sub r15, 5 * 3600
    test r15, r15
    jns .positive
    add r15, 24 * 3600
.positive:
    
    ; Hora = segundos / 3600
    mov rax, r15
    xor rdx, rdx
    mov rbx, 3600
    div rbx
    mov r13, rax          ; hora
    
    ; Minutos = resto / 60
    mov rax, rdx
    xor rdx, rdx
    mov rbx, 60
    div rbx
    mov r14, rax          ; minuto
    
    ; Convertir a ASCII
    mov al, '0'
    cmp r13, 10
    jl .h1_ok
    add al, 1
    cmp r13, 20
    jl .h2_ok
    add al, 1
.h2_ok:
    sub al, 1
.h1_ok:
    mov [.clock_buf], al
    mov al, '0'
    add al, r13b
    and al, 0x0F
    mov [.clock_buf + 1], al
    
    mov [.clock_buf + 2], ':'
    
    mov al, '0'
    add al, r14b
    shr r14b, 4
    mov [.clock_buf + 3], al
    
    mov al, '0'
    and r14b, 0x0F
    add al, r14b
    mov [.clock_buf + 4], al
    
    mov byte [.clock_buf + 5], 0
    
    lea rsi, [.clock_buf]
    mov rdi, 1
    mov rdx, 6
    SYSCALL SYS_WRITE
    
    POP_ALL
    ret

.move_70:
    db ESC, "[1;70H"
.time_buf:
    dq 0
.clock_buf:
    db "00:00", 0

;=======================================================================
; render_current_app
;=======================================================================
render_current_app:
    PUSH_ALL
    
    call get_current_app_render
    test rax, rax
    jz .skip
    
    call get_current_app_data
    mov r14, rax
    call rax
    
.skip:
    POP_ALL
    ret