# Source: nasm-archive/snippets/Conversion-routines/Number-bases/wordbcd2bin.asm
# description:  wordbcd2bin: packed bcd word to binary conversion.
.intel_syntax noprefix
.code64
.global wordbcd2bin

.section .text
__base.text:
wordbcd2bin:
    push rcx
    push rdx
    mov rax,rdi
    and ax,0xFFFF
    ror eax,1
    mov rcx,10
wordbcd2bin.repeat:
    mov dx,ax
    add dx,0x3333
    and dx,0x8888
    shr dx,2
    sub ax,dx
    shr dx,1
    sub ax,dx
    ror eax,1
    loop wordbcd2bin.repeat
    rol eax,11
    pop rdx
    pop rcx
    ret
