# Source: nasm-archive/libraries/source/datetime/leapyear.asm
# description: the function calculates if a year in rdi (hexadecimal) is leap or not.
.intel_syntax noprefix
.code64
.global leapyear

.section .text
__base.text:
leapyear:
    push rbx
    push rcx
    push rdx
    mov rax,rdi
    xor rcx,rcx
    test rax,3
    jnz leapyear.__at_1
    inc rcx
    xor rdx,rdx
    mov rbx,100
    div rbx
    and rdx,rdx
    jnz leapyear.__at_1
    test rax,3
    jz leapyear.__at_1
    dec rcx
leapyear.__at_1:
    mov rax, rcx
    pop rdx
    pop rcx
    pop rbx
    ret
