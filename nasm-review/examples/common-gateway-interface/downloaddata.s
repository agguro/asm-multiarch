# Source: nasm-archive/examples/common-gateway-interface/downloaddata.asm
# Description: Demonstration of a simple downloadable file.
.intel_syntax noprefix
.code64

.section .rodata
__base.rodata:
httpheader:
    .ascii "Content-type: application/octet-stream"
    .byte 10
    .ascii "Content-Disposition: attachment; filename=\"data.bin\""
    .byte 10
    .byte 10
.equ httpheader.len, .-httpheader

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:httpheader.len
    mov rsi, OFFSET FLAT:httpheader
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:_start.len
    mov rsi, OFFSET FLAT:_start
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
.equ _start.len, .-_start
