# Source: nasm-archive/examples/error-checking-correcting/calculateparity.asm
# description: calculate parity bit
.intel_syntax noprefix
.code64

.section .bss
__base.bss:
buffer:
    .zero 1*(1)

.section .data
__base.data:
message:
    .ascii " has parity "
.equ message.len, .-message
message.odd:
    .ascii "odd"
.equ message.odd.len, .-message.odd
message.even:
    .ascii "even"
.equ message.even.len, .-message.even
message.end:
    .ascii "."
    .byte 0x0A
.equ message.end.len, .-message.end

.section .text
__base.text:
.global _start
_start:
    mov rax, 0x123456789ABCDEF
    call printBinary
    call parity
    push rax
    mov rsi, OFFSET FLAT:message
    mov rdx, OFFSET FLAT:message.len
    call print
    pop rax
    and rax, rax
    jnz oddparity
    mov rsi, OFFSET FLAT:message.even
    mov rdx, OFFSET FLAT:message.even.len
    jmp write
oddparity:
    mov rsi, OFFSET FLAT:message.odd
    mov rdx, OFFSET FLAT:message.odd.len
write:
    call print
    mov rsi, OFFSET FLAT:message.end
    mov rdx, OFFSET FLAT:message.end.len
    call print
    xor rdi, rdi
    mov eax, 60
    syscall
parity:
    mov rcx, 32
repeat:
    mov rbx, rax
    shr rbx, cl
    xor rax, rbx
    shr rcx, 1
    cmp rcx, 0
    jne repeat
    and rax, 1
    ret
printBinary:
    push rax
    mov rcx, 64
    clc
printBinary.repeat:
    rcl rax, 1
    adc byte ptr [buffer],0x30
    push rcx
    push rax
    call printBuffer
    pop rax
    pop rcx
    loop printBinary.repeat
    pop rax
    ret
printBuffer:
    mov rsi, OFFSET FLAT:buffer
    mov rdx, 1
print:
    mov edi, 1
    mov eax, 1
    syscall
    and byte ptr [buffer],0
    ret
