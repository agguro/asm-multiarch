# Source: nasm-archive/libraries/source/system/sleep.asm
# description: running the program will pause execution s seconds.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global sleep
sleep:
    push rbp
    mov rbp,rsp
    push 0
    push rdi
    xor rsi, rsi
    mov rdi, rsp
    mov eax, 35
    syscall
    mov rsp,rbp
    pop rbp
    ret
