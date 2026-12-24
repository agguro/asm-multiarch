# Source: nasm-archive/examples/interprocess-communication/pipedemo1.asm
# description: The program creates a pipe, writes three message in it,
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
p:
p.read:
    .zero 4*(1)
p.write:
    .zero 4*(1)
inbuf:
    .zero 1*(8)

.section .data
__base.data:
msg1:
    .ascii "hello #1"
msg2:
    .ascii "hello #2"
msg3:
    .ascii "hello #3"
eol:
    .byte 10
pipeerror:
    .ascii "pipe error"
.equ pipeerror.length, .-pipeerror

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:p
    mov eax, 22
    syscall
    and rax, rax
    jns startpipe
    mov rdx, OFFSET FLAT:pipeerror.length
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 1
    mov eax, 1
    syscall
    jmp exit
startpipe:
    mov edi, dword ptr [p.write]
    mov edx, 8
    mov rsi, OFFSET FLAT:msg1
    mov eax, 1
    syscall
    mov edi, dword ptr [p.write]
    mov edx, 8
    mov rsi, OFFSET FLAT:msg2
    mov eax, 1
    syscall
    mov edi, dword ptr [p.write]
    mov edx, 8
    mov rsi, OFFSET FLAT:msg3
    mov eax, 1
    syscall
    xor r8, r8
startpipe.repeat:
    mov edi, dword ptr [p.read]
    mov edx, 8
    mov rsi, OFFSET FLAT:inbuf
    mov eax, 0
    syscall
    mov edx, 8
    mov rsi, OFFSET FLAT:inbuf
    mov edi, 1
    mov eax, 1
    syscall
    mov edx, 1
    mov esi, 10
    mov edi, 1
    mov eax, 1
    syscall
    inc r8
    cmp r8, 3
    jl startpipe.repeat
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
