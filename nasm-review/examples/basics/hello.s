# Source: nasm-archive/examples/basics/hello.asm
# description: writes 'Hello world!" to stdout
.intel_syntax noprefix
.code64

.section .data
__base.data:
message:
    .ascii "Hello world!"
    .byte 10
.equ message.len, .-message

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:message.len
    mov rsi, OFFSET FLAT:message
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
