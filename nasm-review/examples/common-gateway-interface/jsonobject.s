# Source: nasm-archive/examples/common-gateway-interface/jsonobject.asm
# Description: reply data in the form of a JSON object.
.intel_syntax noprefix
.code64

.section .rodata
__base.rodata:
obj:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "{ \"name\": \"agguro\", \"website\": \"http://www.linuxnasm.be\", \"email\": \"admin@linuxnasm.be\", \"value\": 7 }"
.equ obj.len, .-obj

.section .text
__base.text:
.global _start
_start:
    mov rdx, OFFSET FLAT:obj.len
    mov rsi, OFFSET FLAT:obj
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
