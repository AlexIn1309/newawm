;=======================================================================
; Aplicacion Welcome - Mensaje de bienvenida
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

section .text
;=======================================================================
; welcome_init - Inicializar app welcome
; RDI = puntero a zona de memoria de la app
;=======================================================================
global welcome_init
welcome_init:
    ; RSI = zona de memoria (256 bytes)
    ; Primer byte: bandera de primera vez
    mov byte [rsi], 1      ; Flag "mostrado" = false
    ret

;=======================================================================
; welcome_render - Renderizar mensaje de bienvenida
; RSI = puntero a datos de la app
;=======================================================================
global welcome_render
welcome_render:
    PUSH_ALL
    
    ; Verificar si ya mostro el mensaje
    cmp byte [rsi], 0
    je .skip
    
    ; Marcar como ya mostrado
    mov byte [rsi], 0
    
    ; Mover cursor a fila 5, columna 20
    lea rdi, [rel .pos_welcome]
    mov rsi, rdi
    mov rdi, 1
    mov rdx, 8
    SYSCALL SYS_WRITE
    
    ; Texto de bienvenida
    lea rsi, [rel .welcome_msg]
    mov rdi, 1
    call strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
    ; Instrucciones
    lea rsi, [rel .help_msg]
    mov rdi, 1
    call strlen
    mov rdx, rax
    SYSCALL SYS_WRITE
    
.skip:
    POP_ALL
    ret

.pos_welcome:
    db ESC, "[5;20H"
.welcome_msg:
    db ESC, "[1;36m"
    db "================================================", 10
    db "  AWM - Administrador de Ventanas x86_64  ", 10
    db "================================================", 10, 0
    db ESC, "[0m"
    
.help_msg:
    db 10, "Bienvenido! Presiona TAB para cambiar de app.", 10
    db "Apps: Welcome | Gato (3 en raya) | Calculadora", 10
    db "Presiona Q para salir.", 10, 0

;=======================================================================
; welcome_input - Manejar input de la app
; RDI = evento
; RSI = puntero a datos
;=======================================================================
global welcome_input
welcome_input:
    ; Esta app no procesa eventos especiales
    ret

;=======================================================================
; strlen - Calcular longitud de string
;=======================================================================
strlen:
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