# Source: nasm-archive/examples/basics/waitforenterkeypress.asm
# description: Displays a message, in this case "press ENTER to exit..." and wait until the user hits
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
    .zero 1*(5)
.equ buffer.length, .-buffer

.section .rodata
__base.rodata:
message:
    .ascii "Press ENTER to exit..."
.equ message.length, .-message

.section .data
__base.data:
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
    mov rdx, OFFSET FLAT:message.length
    mov rsi, OFFSET FLAT:message
    mov edi, 1
    mov eax, 1
    syscall
    call TermIOS.Canonical.OFF
    call TermIOS.Echo.OFF
_start.repeat:
    mov rdx, OFFSET FLAT:buffer.length
    mov rsi, OFFSET FLAT:buffer
    xor rdi, rdi
    mov eax, 0
    syscall
    mov al,byte ptr [rsi]
    cmp al,0x0A
    jne _start.repeat
    mov qword ptr [rsi],10
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer
    mov edi, 1
    mov eax, 1
    syscall
    call TermIOS.Canonical.ON
    call TermIOS.Echo.ON
    xor rdi, rdi
    mov eax, 60
    syscall
TermIOS.Canonical:
TermIOS.Canonical.ON:
    mov rax,2
    jmp TermIOS.LocalModeFlag.SET
TermIOS.Canonical.OFF:
    mov rax,2
    jmp TermIOS.LocalModeFlag.CLEAR
TermIOS.Echo:
TermIOS.Echo.ON:
    mov rax,8
    jmp TermIOS.LocalModeFlag.SET
TermIOS.Echo.OFF:
    mov rax,8
    jmp TermIOS.LocalModeFlag.CLEAR
TermIOS.LocalModeFlag:
TermIOS.LocalModeFlag.SET:
    call TermIOS.STDIN.READ
    or dword ptr [termios+TERMIOS_STRUC.c_lflag],eax
    call TermIOS.STDIN.WRITE
    ret
TermIOS.LocalModeFlag.CLEAR:
    call TermIOS.STDIN.READ
    not eax
    and [termios+TERMIOS_STRUC.c_lflag],eax
    call TermIOS.STDIN.WRITE
    ret
TermIOS.STDIN:
TermIOS.STDIN.READ:
    mov rsi,0x5401
    jmp TermIOS.IOCTL
TermIOS.STDIN.WRITE:
    mov rsi,0x5402
TermIOS.IOCTL:
    push rax
    mov rdx, OFFSET FLAT:termios
    xor rdi, rdi
    mov eax, 16
    syscall
    pop rax
    ret
