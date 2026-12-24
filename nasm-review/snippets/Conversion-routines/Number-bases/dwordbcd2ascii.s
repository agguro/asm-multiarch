# Source: nasm-archive/snippets/Conversion-routines/Number-bases/dwordbcd2ascii.asm
# description: convert 32 bit bcd in rdi to ascii in rax
.intel_syntax noprefix
.code64
.global dwordbcd2ascii

.section .text
__base.text:
dwordbcd2ascii:
    push rcx
    push rdx
    mov eax,edi
    mov edx,eax
    shl rdx,16
    or rax,rdx
    mov rcx,0x0000FFFF0000FFFF
    and rax,rcx
    mov rdx,rax
    shl rdx,8
    or rax,rdx
    mov rcx,0x00FF00FF00FF00FF
    and rax,rcx
    mov rdx,rax
    shl rdx,4
    or rax,rdx
    mov rcx,0x0F0F0F0F0F0F0F0F
    and rax,rcx
    mov rcx,0x3030303030303030
    add rax,rcx
    pop rdx
    pop rcx
    ret
