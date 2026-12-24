# Source: nasm-archive/examples/libraries/static/static.asm
# description: static library (archivefile) demo
.intel_syntax noprefix
.code64
.global writestring

.section .rodata
__base.rodata:
message:
    .ascii "hello, you are in the static library"
    .byte 10
.equ message.len, .-message

.section .text
__base.text:
writestring:
    mov rdx, OFFSET FLAT:message.len
    mov rsi, OFFSET FLAT:message
    mov edi, 1
    mov eax, 1
    syscall
    ret
