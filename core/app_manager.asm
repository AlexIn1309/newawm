;=======================================================================
; Gestion de Aplicaciones
;=======================================================================
%include "include/constants.inc"
%include "include/macros.inc"

extern welcome_init, welcome_render, welcome_input
extern gato_init, gato_render, gato_input
extern calc_init, calc_render, calc_input

section .data
app_names:
    db "Welcome", 0, 0
    db " Gato ", 0, 0
    db " Calc ", 0, 0

section .bss
app_memory_pool:
    resb APP_MEMORY_SIZE * MAX_APPS

section .text
;=======================================================================
; init_apps
;=======================================================================
global init_apps
init_apps:
    lea rsi, [app_memory_pool]
    call welcome_init
    lea rsi, [app_memory_pool + APP_MEMORY_SIZE]
    call gato_init
    lea rsi, [app_memory_pool + APP_MEMORY_SIZE * 2]
    call calc_init
    mov eax, APP_WELCOME
    mov [current_app], eax
    ret

;=======================================================================
; switch_app
;=======================================================================
global switch_app
switch_app:
    mov eax, [current_app]
    inc eax
    cmp eax, APP_COUNT
    jl .no_wrap
    xor eax, eax
.no_wrap:
    mov [current_app], eax
    ret

;=======================================================================
; get_current_app_input
;=======================================================================
global get_current_app_input
get_current_app_input:
    mov eax, [current_app]
    cmp eax, APP_WELCOME
    je .is_welcome
    cmp eax, APP_GATO
    je .is_gato
    cmp eax, APP_CALC
    je .is_calc
    xor rax, rax
    ret
.is_welcome:
    mov rax, welcome_input
    ret
.is_gato:
    mov rax, gato_input
    ret
.is_calc:
    mov rax, calc_input
    ret

;=======================================================================
; get_current_app_render
;=======================================================================
global get_current_app_render
get_current_app_render:
    mov eax, [current_app]
    cmp eax, APP_WELCOME
    je .r_welcome
    cmp eax, APP_GATO
    je .r_gato
    cmp eax, APP_CALC
    je .r_calc
    xor rax, rax
    ret
.r_welcome:
    mov rax, welcome_render
    ret
.r_gato:
    mov rax, gato_render
    ret
.r_calc:
    mov rax, calc_render
    ret

;=======================================================================
; get_current_app_data
;=======================================================================
global get_current_app_data
get_current_app_data:
    mov eax, [current_app]
    imul eax, APP_MEMORY_SIZE
    add rax, app_memory_pool
    ret

;=======================================================================
; get_current_app_name
;=======================================================================
global get_current_app_name
get_current_app_name:
    mov eax, [current_app]
    imul eax, 8
    add rax, app_names
    ret

section .data
current_app:
    dd APP_WELCOME