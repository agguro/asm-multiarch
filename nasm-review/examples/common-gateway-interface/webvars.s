# Source: nasm-archive/examples/common-gateway-interface/webvars.asm
# Copyright (c) 2000 G. Adam Stanislav
# 1. Redistributions of source code must retain the above copyright
# 2. Redistributions in binary form must reproduce the above copyright
.intel_syntax noprefix
.code64

.section .rodata
__base.rodata:
http:
    .ascii "Content-type: text/html"
    .byte 0x0A
    .byte 0x0A
    .ascii "<html><head><title>Webvars</title></head><body><span>"
.equ http.len, .-http
span:
    .ascii "</span><br /><span>"
.equ span.len, .-span
wrap:
    .ascii "</span></body></html>"
.equ wrap.len, .-wrap

.section .data
__base.data:
envp:
    .quad 0

.section .text
__base.text:
.global _start
_start:
    mov rax,[rsp]
    inc rax
    inc rax
    shl rax,3
    add rax,rsp
    mov [envp],rax
    cld
    mov rdx, OFFSET FLAT:http.len
    mov rsi, OFFSET FLAT:http
    mov edi, 1
    mov eax, 1
    syscall
    mov r15,[envp]
_start.next:
    mov r14,[r15]
    test r14,r14
    jz _start.wrap
    mov rdi,r14
    xor rcx,rcx
    not rcx
    xor rax,rax
    repne scasb
    not rcx
    dec rcx
    mov rdx, rcx
    mov rsi, r14
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:span.len
    mov rsi, OFFSET FLAT:span
    mov edi, 1
    mov eax, 1
    syscall
    add r15,8
    jmp _start.next
_start.wrap:
    mov rdx, OFFSET FLAT:wrap.len
    mov rsi, OFFSET FLAT:wrap
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
