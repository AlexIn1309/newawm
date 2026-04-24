;=======================================================================
; Constantes del sistema AWM - Arquitectura x86_64 Linux
;=======================================================================
; Syscalls de Linux (man syscall)
SYS_READ        equ 0           ; Leer descriptor
SYS_WRITE       equ 1           ; Escribir descriptor
SYS_OPEN        equ 2           ; Abrir archivo
SYS_CLOSE       equ 3           ; Cerrar descriptor
SYS_IOCTL       equ 16          ; Control de dispositivo
SYS_EXIT       equ 60          ; Terminar proceso
SYS_TIME        equ 201         ; Obtener tiempo del sistema
SYS_TERMATTR    equ 215         ; Get terminal attributes
SYS_TCSETATTR   equ 54          ; Set terminal attributes
STRUC_TERM_SIZE equ 60          ; Tamano termios
LFLAG           equ 12           ; Offset de c_lflag en termios

; Terminal I/O Flags
TCSA_NORMAL     equ 0           ; Modo normal
TCSA_FLUSH      equ 2           ; Flush con tcsetattr

; Codigos de escape ANSI
ESC             equ 0x1B        ; Code ESC
CSI             equ "["         ; Control Sequence Introducer

; Tamanos de pantalla
SCREEN_WIDTH    equ 80           ; Ancho de terminal
SCREEN_HEIGHT  equ 24           ; Alto de terminal
TASKBAR_HEIGHT equ 1            ; Barra de tareas superior

; Memoria por aplicacion
APP_MEMORY_SIZE equ 256         ; Bytes por app para su estado

; Numero de apps maxima
MAX_APPS        equ 4           ; Maximo de aplicaciones

; Eventos del sistema
EVENT_NONE      equ 0           ; Sin evento
EVENT_QUIT      equ 1           ; Salir (Q)
EVENT_TAB       equ 2           ; Cambiar app (TAB)
EVENT_ENTER     equ 3           ; Enter
EVENT_ESC       equ 4           ; Escape
EVENT_UP        equ 5           ; Flecha arriba
EVENT_DOWN      equ 6           ; Flecha abajo
EVENT_LEFT      equ 7           ; Flecha izquierda
EVENT_RIGHT      equ 8           ; Flecha derecha
EVENT_DIGIT     equ 9           ; Digito numerico
EVENT_CHAR      equ 10          ; Caracter alfabetico
EVENT_OPER    equ 11          ; Operador (+-*/=)

; Indice de apps
APP_WELCOME     equ 0
APP_GATO        equ 1
APP_CALC        equ 2
APP_COUNT       equ 3           ; Total de apps

;=======================================================================
; Estructuras de datos
;=======================================================================

; Estructura APP (32 bytes)
;-------------------------
STRUC_APP_INIT   equ 0           ; Puntero a funcion init
STRUC_APP_INPUT  equ 8           ; Puntero a funcion input handler  
STRUC_APP_RENDER equ 16          ; Puntero a funcion render
STRUC_APP_DATA   equ 24           ; Puntero a zona de memoria de la app

;=======================================================================
; Macros utiles
;=======================================================================