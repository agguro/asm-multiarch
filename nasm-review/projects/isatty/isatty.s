# Source: nasm-archive/projects/isatty/isatty.asm
# description: check if a user session is started in X-server, console on X-server or
.intel_syntax noprefix
.code64
.set __field, 0
.equ TERMIOS_STRUC, __field
.equ TERMIOS_STRUC.c_iflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_oflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_cflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_lflag, __field
.set __field, __field + 4*(1)
.equ TERMIOS_STRUC.c_line, __field
.set __field, __field + 1*(1)
.equ TERMIOS_STRUC.c_cc, __field
.set __field, __field + 1*(19)
.equ TERMIOS_STRUC_size, (__field-TERMIOS_STRUC)

.section .text
__base.text:
.set __field, 0
.equ WINSIZE_STRUC, __field
.equ WINSIZE_STRUC.rows, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.cols, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.xpixels, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC.ypixels, __field
.set __field, __field + 8*(1)
.equ WINSIZE_STRUC_size, (__field-WINSIZE_STRUC)

.section .text
.extern gtk_init
.extern gtk_main
.extern gtk_main_quit
.extern gtk_widget_show
.extern gtk_window_new
.extern gtk_window_set_title
.extern g_signal_connect_data
.extern exit
.global _start

.section .bss
__base.bss:
envplist:
window:

.section .data
__base.data:
termios:
__macro20_strucstart:
.if ((TERMIOS_STRUC.c_iflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_iflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_oflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_oflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_cflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_cflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_lflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_lflag-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_line-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_line-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
    .byte 0
.if ((TERMIOS_STRUC.c_cc-TERMIOS_STRUC)-(.-__macro20_strucstart))
    .zero ((TERMIOS_STRUC.c_cc-TERMIOS_STRUC)-(.-__macro20_strucstart))
.endif
.if (19)
    .zero (19)
.endif
.if (TERMIOS_STRUC_size-(.-__macro20_strucstart))
    .zero (TERMIOS_STRUC_size-(.-__macro20_strucstart))
.endif

.section .rodata
__base.rodata:
szTitle:
    .ascii "isatty from GUI"
    .byte 0
szDestroy:
    .ascii "destroy"
    .byte 0
szXtermSess:
    .ascii "isatty from a terminal session on X-server"
    .byte 10
.equ szXtermSess.len, .-szXtermSess
szRealterm:
    .ascii "isatty from a 'real' terminal"
    .byte 10
.equ szRealterm.len, .-szRealterm

.section .text
_start:
    mov rax,rsp
    mov rdx,[rsp]
    inc rdx
    inc rdx
    shl rdx,3
    add rax,rdx
    mov qword ptr [envplist],rax
    mov rdx, OFFSET FLAT:termios
    mov esi, 0x5401
    xor rdi, rdi
    mov eax, 16
    syscall
    test rax,rax
    js _start.gui
    mov rax,qword ptr [envplist]
_start.repeat:
    mov r15,qword ptr [rax]
    test r15,r15
    jz _start.endoflist
    mov edx,dword ptr [r15]
    cmp edx,1297237332
    je _start.foundkeyword
    jmp _start.next
_start.foundkeyword:
    mov dl,byte ptr [r15+4]
    cmp dl,61
    jne _start.next
    mov rdx,qword ptr [r15+5]
    shl rdx,24
    shr rdx,24
    mov rcx,517366245740
    xor rdx,rcx
    test rdx,rdx
    jz _start.realterminal
_start.next:
    add rax,8
    jmp _start.repeat
_start.endoflist:
    mov rdx, OFFSET FLAT:szXtermSess.len
    mov rsi, OFFSET FLAT:szXtermSess
    mov edi, 1
    mov eax, 1
    syscall
    jmp _start.done
_start.realterminal:
    mov rdx, OFFSET FLAT:szRealterm.len
    mov rsi, OFFSET FLAT:szRealterm
    mov edi, 1
    mov eax, 1
    syscall
_start.done:
    xor rdi, rdi
    mov eax, 60
    syscall
_start.gui:
    xor rdi,rdi
    xor rsi,rsi
    call gtk_init
    mov rdi,0
    call gtk_window_new
    mov r15,rax
    mov rdi,rax
    mov rsi, OFFSET FLAT:szTitle
    call gtk_window_set_title
    xor r9d,r9d
    xor r8d,r8d
    xor rcx,rcx
    mov rdx, OFFSET FLAT:gtk_main_quit
    mov rsi, OFFSET FLAT:szDestroy
    mov rdi,r15
    call g_signal_connect_data
    mov rdi,r15
    call gtk_widget_show
    call gtk_main
_start.exit:
    xor rdi,rdi
    call exit
