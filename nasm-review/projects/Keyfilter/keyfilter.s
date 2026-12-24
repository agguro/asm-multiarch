# Source: nasm-archive/projects/Keyfilter/keyfilter.asm
# description: The program displays the ASCII code in hexadecimal of the pressed key.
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

.section .bss
__base.bss:
buffer:
    .zero 8*(8)
.equ buffer.length, .-buffer

.section .rodata
__base.rodata:
intro:
    .ascii "filter - by Agguro 2011 source:  FreeBSD Developers’ Handbook."
    .byte 10
    .ascii "The program shows the ASCII codes of the pressed keys. ESC terminates the "
    .ascii "program with key code or CTRL-C without."
    .byte 10
    .ascii "start typing >> "
.equ intro.length, .-intro
EOL:
EOL.start:
    .ascii "1B"
    .byte 10
EOL.end:

.section .data
__base.data:
output:
    .byte 0
    .byte 0
    .ascii " "
.equ output.length, .-output
termios:
__macro12_strucstart:
.if ((TERMIOS_STRUC.c_iflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_iflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_oflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_oflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_cflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_cflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_lflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_lflag-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
    .long 0
.if ((TERMIOS_STRUC.c_line-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_line-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
    .byte 0
.if ((TERMIOS_STRUC.c_cc-TERMIOS_STRUC)-(.-__macro12_strucstart))
    .zero ((TERMIOS_STRUC.c_cc-TERMIOS_STRUC)-(.-__macro12_strucstart))
.endif
.if (19)
    .zero (19)
.endif
.if (TERMIOS_STRUC_size-(.-__macro12_strucstart))
    .zero (TERMIOS_STRUC_size-(.-__macro12_strucstart))
.endif

.section .text
.global _start
_start:
    mov rsi, OFFSET FLAT:intro
    mov rdx, OFFSET FLAT:intro.length
    call Write
    call termios_canonical_mode_off
    call termios_echo_mode_off
getKeyStroke:
    mov rdx, OFFSET FLAT:buffer.length
    mov rsi, OFFSET FLAT:buffer
    xor rdi, rdi
    mov eax, 0
    syscall
    cmp byte ptr [buffer],0x1B
    je Exit
    mov al,byte ptr [buffer]
toASCII:
    shl rax,4
    shr al,4
    or ax,0x3030
    cmp al,57
    jle toASCII.highNibble
    add al,7
toASCII.highNibble:
    cmp ah,57
    jle toASCII.done
    add ah,7
toASCII.done:
    ror ax,8
    mov word ptr [output],ax
    mov rsi, OFFSET FLAT:output
    mov rdx, OFFSET FLAT:output.length
    call Write
    jmp getKeyStroke
Exit:
    mov rsi, OFFSET FLAT:EOL
    mov rdx, OFFSET FLAT:EOL.end-EOL.start
    call Write
    call termios_canonical_mode_on
    call termios_echo_mode_on
    xor rdi, rdi
    mov eax, 60
    syscall
Write:
    push rcx
    push rax
    push rdi
    mov edi, 1
    mov eax, 1
    syscall
    pop rdi
    pop rax
    pop rcx
    ret
termios_canonical_mode_on:
    push rax
    mov rax,2
    jmp termios_set_localmode_flag
termios_echo_mode_on:
    push rax
    mov rax,8
    jmp termios_set_localmode_flag
termios_set_localmode_flag:
    push rax
    call termios_stdin_read
    or dword ptr [termios+TERMIOS_STRUC.c_lflag],eax
    call termios_stdin_write
    pop rax
    pop rax
    ret
termios_canonical_mode_off:
    push rax
    mov rax,2
    jmp termios_clear_localmode_flag
termios_echo_mode_off:
    push rax
    mov rax,8
    jmp termios_clear_localmode_flag
termios_clear_localmode_flag:
    push rax
    call termios_stdin_read
    not eax
    and [termios+TERMIOS_STRUC.c_lflag],eax
    call termios_stdin_write
    pop rax
    pop rax
    ret
termios_stdin_read:
    push rsi
    mov rsi,0x5401
    jmp termios_stdin_syscall
termios_stdin_write:
    push rsi
    mov rsi,0x5402
    jmp termios_stdin_syscall
termios_stdin_syscall:
    push rax
    push rdi
    push rdx
    mov rdx, OFFSET FLAT:termios
    xor rdi, rdi
    mov eax, 16
    syscall
    pop rdx
    pop rdi
    pop rax
    pop rsi
    ret
