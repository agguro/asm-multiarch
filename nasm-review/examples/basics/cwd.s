# Source: nasm-archive/examples/basics/cwd.asm
# description: Linux alternative for pwd.
.intel_syntax noprefix
.code64

.section .data
__base.data:
string:
string.noMemory:
    .ascii "Error: out of memory"
string.lf:
    .byte 10
.equ string.length, .-string.noMemory

.section .text
__base.text:
.global _start
_start:
    xor rdi, rdi
    mov eax, 12
    syscall
    and rax, rax
    js error
    mov r8, rax
repeat:
    add rax, 16
    mov rdi, rax
    mov eax, 12
    syscall
    xor rax, rdi
    jz getcwd
    mov rdi, r8
    mov eax, 12
    syscall
    jmp error
getcwd:
    sub rdi, r8
    mov rsi, rdi
    mov rdi, r8
    mov eax, 79
    syscall
    and rax, rax
    jns printit
    mov rax, rdi
    add rax, rsi
    jmp repeat
printit:
    mov rdx, rax
    mov rsi, r8
    mov edi, 1
    mov eax, 1
    syscall
    mov edx, 1
    mov rsi, OFFSET FLAT:string.lf
    mov edi, 1
    mov eax, 1
    syscall
    jmp exit
error:
    mov rdx, OFFSET FLAT:string.length
    mov rsi, OFFSET FLAT:string.noMemory
    mov edi, 2
    mov eax, 1
    syscall
exit:
    xor rdi, rdi
    mov eax, 60
    syscall
