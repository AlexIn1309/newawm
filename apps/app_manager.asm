section .text
global switch_app, get_current_app_input

switch_app:
	mov rax, [current_app_idx]
	inc rax
	cmp rax, APP_COUNT
	jl .save
	xor rax, rax	; Wrap around a 0

.save:
	mov [current_app_idx], rax
	; Llamar al init de la nueva app
	; o dejar el estado persista en su .bss propio
	ret

get_current_app_input:
	; Logica para obtener el puntero de la funcion 'input' de la app actual
	mov rax, [current_app_idx]
	imul rax, 24	; 3 punteros de 8 bytes cada uno
	add rax, app_table
	mov rax, [rax + 8];+8 es el offset para la funcion input
	ret

section .data
	msg_taskbar db 27, "[1;1H", 27, "[48;5;235m" ; Mover a 1,1 y fondo gris oscuro
		db " [AWM] | App: "

	current_app_idx dq 0
	APP_COUNT equ 3

	; Tabla de funciones de apps (Init, Input, Render)
	app_table:
		dq gato_init, gato_input, gato_render
		dq vi_init, vi_input, vi_render
		dq msg_init, msg_input, msg_render
