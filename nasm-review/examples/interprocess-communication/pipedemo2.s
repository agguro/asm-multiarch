# Source: nasm-archive/examples/interprocess-communication/pipedemo2.asm
# description: Same program as pipedemo1, but this time with Fork.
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
    .zero 1*(1)
.equ inbuf.length, .-inbuf

.section .data
__base.data:
childmsg:
    .ascii "hello #1"
    .byte 0x0A
.equ childmsg.length, .-childmsg
parentmsg:
    .ascii "Parent received: "
    .byte 0x0A
.equ parentmsg.length, .-parentmsg
pipeerror:
    .ascii "pipe call error"
.equ pipeerror.length, .-pipeerror
forkerror:
    .ascii "fork error"
.equ forkerror.length, .-forkerror

.section .text
__base.text:
.global _start
_start:
    mov rdi, OFFSET FLAT:p
    mov eax, 22
    syscall
    jns fork
    mov rdx, OFFSET FLAT:pipeerror.length
    mov rsi, OFFSET FLAT:pipeerror
    mov edi, 1
    mov eax, 1
    syscall
    jmp exit
fork:
    mov eax, 57
    syscall
    and rax, rax
    jz parent
    jnz child
    mov rdx, OFFSET FLAT:forkerror.length
    mov rsi, OFFSET FLAT:forkerror
    mov edi, 1
    mov eax, 1
    syscall
    jmp exit
child:
    mov eax, 3
    syscall
    mov edi, dword ptr [p.write]
    mov rdx, OFFSET FLAT:childmsg.length
    mov rsi, OFFSET FLAT:childmsg
    mov eax, 1
    syscall
    inc byte ptr [childmsg+childmsg.length-2]
    mov eax, 1
    syscall
    inc byte ptr [childmsg+childmsg.length-2]
    mov eax, 1
    syscall
    jmp exit
parent:
    mov edi, dword ptr [p.write]
    mov eax, 3
    syscall
    mov edi, dword ptr [p.read]
    mov rdx, OFFSET FLAT:childmsg.length*3
    mov rsi, OFFSET FLAT:inbuf
    mov eax, 0
    syscall
    mov rdx, OFFSET FLAT:parentmsg.length
    mov rsi, OFFSET FLAT:parentmsg
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:childmsg.length*3
    mov rsi, OFFSET FLAT:inbuf
    mov edi, 1
    mov eax, 1
    syscall
    xor r10, r10
    xor rdx, rdx
    xor rsi, rsi
    xor rdi, rdi
    mov eax, 61
    syscall
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
