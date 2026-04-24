;=======================================================================
; Marco usando posicionamiento ANSI - VERSION LIMPIA
;=======================================================================
SYS_WRITE equ 1
ESC     equ 0x1B

section .data
; Secuencias para dibujar marco
frame_tl db ESC, "[1;1H+"       ; Esquina sup-izq (fila1, col1)
frame_tr db ESC, "[1;80H+"      ; Esquina sup-der (fila1, col80)
frame_bl db ESC, "[24;1H+"      ; Esquina inf-izq (fila24, col1)
frame_br db ESC, "[24;80H+"     ; Esquina inf-der (fila24, col80)

; Lineas horizontales (usar repeat)
h_top   db ESC, "[1;2H-"       ; Fila 1, desde col 2
h_bot   db ESC, "[24;2H-"      ; Fila 24, desde col 2

; Lineas verticales
v_left  db "|"
v_right db "|"

;=======================================================================
; Funcion para dibujar marco simple
;=======================================================================
draw_frame_simple:
    push rsi rdi rdx rax
    
    ; Esquina sup-izq
    mov rdi, 1
    mov rsi, frame_tl
    mov rdx, 5
    mov rax, SYS_WRITE
    
    ; Linea horizontal superior (40 dashes)
    mov rsi, h_top
    mov rdx, 5
    mov rax, SYS_WRITE
    
    ; Esquina sup-der
    mov rsi, frame_tr
    mov rdx, 5
    mov rax, SYS_WRITE
    
    ;竖 Lado izquierdo (repetir en filas 2-23)
    ; Simplificado: solo dibujar Esquinas y lineas simples
    
    pop rax rdx rdi rsi
    ret