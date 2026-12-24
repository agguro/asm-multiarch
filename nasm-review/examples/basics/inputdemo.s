# Source: nasm-archive/examples/basics/inputdemo.asm
# description: The program asks for some input and writes it to stdout.
.intel_syntax noprefix
.code64
.global _start

.section .bss
__base.bss:
buffer:
buffer.start:
    .zero 1*(15)
buffer.dummy:
    .zero 1*(1)
.equ buffer.length, .-buffer.start

.section .rodata
__base.rodata:
question:
question.start:
    .ascii "Enter some text, only first 15 characters will be replied: "
.equ question.length, .-question.start

.section .text
__base.text:
_start:
    mov rsi, OFFSET FLAT:question
    mov rdx, OFFSET FLAT:question.length
    call Write
    mov rdx, OFFSET FLAT:buffer.length
    mov rsi, OFFSET FLAT:buffer
    xor rdi, rdi
    mov eax, 0
    syscall
    push rax
    cmp rax, OFFSET FLAT:buffer.length
    jl WriteAnswer
    cmp byte ptr [rsi+rdx-1],10
    je WriteAnswer
    mov byte ptr [rsi+rdx-1],13
clearSTDIN:
    mov edx, 1
    mov rsi, OFFSET FLAT:buffer.dummy
    xor rdi, rdi
    mov eax, 0
    syscall
    cmp byte ptr [rsi],10
    jne clearSTDIN
WriteAnswer:
    mov rsi, OFFSET FLAT:buffer
    mov rdx, OFFSET FLAT:buffer.length
    call Write
    xor rdi, rdi
    mov eax, 60
    syscall
Write:
    mov edi, 1
    mov eax, 1
    syscall
    ret
