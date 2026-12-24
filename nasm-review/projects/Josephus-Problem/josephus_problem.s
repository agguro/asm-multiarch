# Source: nasm-archive/projects/Josephus-Problem/josephus_problem.asm
# description:  application of the nlz routine on 64 bits register embedded
.intel_syntax noprefix
.code64
.balign 16

.section .data
__base.data:
msg:
    .ascii "This program must be viewed in a debugger."
    .byte 10
.equ msg.length, .-msg

.section .text
__base.text:
.global _start
_start:
    mov rdi, 10
    call rotateLeft
    mov rdx, OFFSET FLAT:msg.length
    mov rsi, OFFSET FLAT:msg
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
rotateLeft:
    call nlz
    push rcx
    mov rcx, rax
    mov rax, rdi
    rol rax, cl
    rcl rax, 1
    inc rcx
    pushfq
    ror rax, cl
    popfq
    rcl rax, 1
    pop rcx
    ret
nlz:
    cmp rdi,2
    jg nlz.start
    mov rax, 64
    sub rax,rdi
    ret
nlz.start:
    push rbx
    push rdx
    push rcx
    mov rax, rdi
    xor rbx, rbx
    mov rcx, 32
    mov rdx, 0xFFFFFFFF00000000
nlz.repeat:
    test rax, rdx
    jnz nlz.nozeros
    add rbx, rcx
    shl rax, cl
nlz.nozeros:
    shr rcx, 1
    shl rdx, cl
    and rcx, rcx
    jnz nlz.repeat
    mov rax, rbx
    pop rcx
    pop rdx
    pop rbx
    ret
