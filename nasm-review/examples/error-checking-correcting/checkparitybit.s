# Source: nasm-archive/examples/error-checking-correcting/checkparitybit.asm
# description: check the parity bit against a databit string with the parity variant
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

.section .data
__base.data:

.section .rodata
__base.rodata:
databits1:
    .quad 0b01101110
databits2:
    .quad 0b01101111
bitstring1:
    .ascii "checking 01101110..."
    .byte 10
.equ bitstring1.len, .-bitstring1
bitstring2:
    .ascii "checking 01101111..."
    .byte 10
.equ bitstring2.len, .-bitstring2
variant1:
    .ascii "for parity variant EVEN: result: "
.equ variant1.len, .-variant1
variant2:
    .ascii "for parity variant ODD: result: "
.equ variant2.len, .-variant2
right:
    .ascii "data seems ok."
    .byte 10
.equ right.len, .-right
wrong:
    .ascii "data is definitely wrong."
    .byte 10
.equ wrong.len, .-wrong

.section .text
_start:
    mov rdx, OFFSET FLAT:bitstring1.len
    mov rsi, OFFSET FLAT:bitstring1
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:variant1.len
    mov rsi, OFFSET FLAT:variant1
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [databits1]
    mov rsi,0
    call checkparitybit
    call decision
    mov rdx, OFFSET FLAT:variant2.len
    mov rsi, OFFSET FLAT:variant2
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [databits1]
    mov rsi,1
    call checkparitybit
    call decision
    mov rdx, OFFSET FLAT:bitstring2.len
    mov rsi, OFFSET FLAT:bitstring2
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:variant1.len
    mov rsi, OFFSET FLAT:variant1
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [databits2]
    mov rsi,0
    call checkparitybit
    call decision
    mov rdx, OFFSET FLAT:variant2.len
    mov rsi, OFFSET FLAT:variant2
    mov edi, 1
    mov eax, 1
    syscall
    mov rdi,qword ptr [databits2]
    mov rsi,1
    call checkparitybit
    call decision
    xor rdi, rdi
    mov eax, 60
    syscall
decision:
    test rax,rax
    jz decision.wrong
    mov rdx, OFFSET FLAT:right.len
    mov rsi, OFFSET FLAT:right
    mov edi, 1
    mov eax, 1
    syscall
    ret
decision.wrong:
    mov rdx, OFFSET FLAT:wrong.len
    mov rsi, OFFSET FLAT:wrong
    mov edi, 1
    mov eax, 1
    syscall
    ret
checkparitybit:
    push rdx
    mov rax,rdi
    shr rax,1
    add rax,0
    pushf
    pop rdx
    and rdx,0b100
    shr rdx,2
    xor rdx,1
    xor rdx,rsi
    shl rax,1
    add rdx,rax
    xor rax,rax
    cmp rdx,rdi
    jne checkparitybit.done
    inc rax
checkparitybit.done:
    pop rdx
    ret
