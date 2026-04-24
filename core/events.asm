;=======================================================================
; Sistema de Eventos - Polling de teclado y traduccion a eventos
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

extern terminal_read, get_terminal_fd

section .text
;=======================================================================
; input_poll - Verificar si hay input disponible
; Salida: RAX = 0 si no hay, o el character leido
;=======================================================================
global input_poll
input_poll:
    PUSH_ALL
    call terminal_read
    POP_ALL
    ret

;=======================================================================
; event_translate - Traducir entrada cruda a evento
; Entrada: RDI = character leido
; Salida: RAX = ID de evento
;=======================================================================
global event_translate
event_translate:
    PUSH_ALL
    
    mov r12, rdi
    mov rax, EVENT_NONE
    
    test rdi, rdi
    jz .done
    
    cmp dil, ESC
    jne .not_escape
    
    call terminal_read
    test rax, rax
    jz .done
    
    cmp rax, '['
    jne .done
    
    call terminal_read
    test rax, rax
    jz .done
    
    cmp rax, 'A'
    je .arrow_up
    cmp rax, 'B'
    je .arrow_down
    cmp rax, 'C'
    je .arrow_right
    cmp rax, 'D'
    je .arrow_left
    jmp .done
    
.arrow_up:
    mov rax, EVENT_UP
    jmp .done
.arrow_down:
    mov rax, EVENT_DOWN
    jmp .done
.arrow_right:
    mov rax, EVENT_RIGHT
    jmp .done
.arrow_left:
    mov rax, EVENT_LEFT
    jmp .done
    
.not_escape:
    cmp r12b, 'Q'
    je .quit
    cmp r12b, 'q'
    je .quit
    cmp r12b, 0x09
    je .tab
    cmp r12b, 0x0D
    je .enter
    cmp r12b, 0x1B
    je .esc
    
    cmp r12b, 'C'
    je .char
    cmp r12b, 'R'
    je .char
    cmp r12b, 'c'
    je .char
    cmp r12b, 'r'
    je .char
    
    cmp r12b, '0'
    jb .done
    cmp r12b, '9'
    ja .done
    mov rax, EVENT_DIGIT
    jmp .done
    
.char:
    mov rax, EVENT_CHAR
    jmp .done
    
.tab:
    mov rax, EVENT_TAB
    jmp .done
    
.enter:
    mov rax, EVENT_ENTER
    jmp .done
    
.esc:
    mov rax, EVENT_ESC
    jmp .done
    
.quit:
    mov rax, EVENT_QUIT
    
.done:
    POP_ALL
    ret