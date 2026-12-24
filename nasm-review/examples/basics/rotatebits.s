# Source: nasm-archive/examples/basics/rotatebits.asm
# description: rotate the most significant bit in the least significant position
.intel_syntax noprefix
.code64
.balign 16

.section .bss
__base.bss:
reg64:
    .zero 1*(64)

.section .rodata
__base.rodata:
msg:
    .byte 0x0A
.equ msg.length, .-msg

.section .text
__base.text:
.global _start
_start:
    mov rdi,10856
    push rdi
    call bin2ascii
    mov edx, 64
    mov rsi, OFFSET FLAT:reg64
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:msg.length
    mov rsi, OFFSET FLAT:msg
    mov edi, 1
    mov eax, 1
    syscall
    pop rdi
    call Rotatenbitsleft
    mov rdi,rax
    call bin2ascii
    mov edx, 64
    mov rsi, OFFSET FLAT:reg64
    mov edi, 1
    mov eax, 1
    syscall
    mov rdx, OFFSET FLAT:msg.length
    mov rsi, OFFSET FLAT:msg
    mov edi, 1
    mov eax, 1
    syscall
    xor rdi, rdi
    mov eax, 60
    syscall
bin2ascii:
    push rdi
    push rcx
    mov rax,rdi
    mov rdi, OFFSET FLAT:reg64
    mov rcx,64
bin2ascii.repeat:
    xor dl,dl
    rcl rax,1
    adc dl,0x30
    mov byte ptr [rdi],dl
    inc rdi
    loop bin2ascii.repeat
    pop rcx
    pop rdi
    ret
Rotatenbitsleft:
    call NLZ
    mov rcx, rax
    mov rax, rdi
    rol rax, cl
    rcl rax, 1
    inc rcx
    pushfq
    ror rax, cl
    popfq
    rcl rax, 1
    ret
NLZ:
    and rdi, rdi
    jnz NLZ.start
    mov rax, 64
    ret
NLZ.start:
    mov rax, rdi
    xor rbx, rbx
    mov rcx, 32
    mov rdx, 0xFFFFFFFF00000000
NLZ.repeat:
    test rax, rdx
    jnz NLZ.nozeros
    add rbx, rcx
    shl rax, cl
NLZ.nozeros:
    shr rcx, 1
    shl rdx, cl
    and rcx, rcx
    jnz NLZ.repeat
    mov rax, rbx
    ret
