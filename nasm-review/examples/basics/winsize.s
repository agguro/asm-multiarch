# Source: nasm-archive/examples/basics/winsize.asm
# description: Shows the screen dimensions of a terminal in rows/columns.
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
.global _start

.section .bss
__base.bss:
buffer:
    .zero 1*(5)
buffer.end:
.equ buffer.length, .-buffer
lf:
    .zero 1*(1)

.section .data
__base.data:
winsize:
__macro12_strucstart:
.if ((WINSIZE_STRUC.rows-WINSIZE_STRUC)-(.-__macro12_strucstart))
    .zero ((WINSIZE_STRUC.rows-WINSIZE_STRUC)-(.-__macro12_strucstart))
.endif
    .quad 0
.if ((WINSIZE_STRUC.cols-WINSIZE_STRUC)-(.-__macro12_strucstart))
    .zero ((WINSIZE_STRUC.cols-WINSIZE_STRUC)-(.-__macro12_strucstart))
.endif
    .quad 0
.if ((WINSIZE_STRUC.xpixels-WINSIZE_STRUC)-(.-__macro12_strucstart))
    .zero ((WINSIZE_STRUC.xpixels-WINSIZE_STRUC)-(.-__macro12_strucstart))
.endif
    .quad 0
.if ((WINSIZE_STRUC.ypixels-WINSIZE_STRUC)-(.-__macro12_strucstart))
    .zero ((WINSIZE_STRUC.ypixels-WINSIZE_STRUC)-(.-__macro12_strucstart))
.endif
    .quad 0
.if (WINSIZE_STRUC_size-(.-__macro12_strucstart))
    .zero (WINSIZE_STRUC_size-(.-__macro12_strucstart))
.endif
array:
    .ascii "rows    : "
    .ascii "columns : "
    .ascii "xpixels : "
    .ascii "ypixels : "
.equ array.length, .-array
.equ array.items, 4
.equ array.itemsize, array.length / array.items

.section .text
_start:
    mov byte ptr [lf], 10
    mov rdx, OFFSET FLAT:winsize
    mov esi, 0x5413
    mov edi, 1
    mov eax, 16
    syscall
    mov rsi, OFFSET FLAT:array
    mov rcx, OFFSET FLAT:array.items
_start.nextVariable:
    push rcx
    push rdx
    mov rdx, OFFSET FLAT:array.itemsize
    mov edi, 1
    mov eax, 1
    syscall
    pop rax
    push rax
    mov ax,word ptr [rax]
    mov rdi, OFFSET FLAT:buffer.end-1
_start.repeat:
    xor rbx,rbx
    mov bx,10
    xor rdx,rdx
    div bx
    xchg rax,rdx
    or al,48
    std
    stosb
    xchg rax,rdx
    cmp al,0
    jnz _start.repeat
    push rsi
    mov rsi,rdi
    mov rdx, OFFSET FLAT:buffer.end
    sub rdx,rsi
    inc rsi
    mov edi, 1
    mov eax, 1
    syscall
    pop rsi
    pop rdx
    add rdx,2
    add rsi, OFFSET FLAT:array.itemsize
    pop rcx
    loop _start.nextVariable
    xor rdi, rdi
    mov eax, 60
    syscall
