# Source: nasm-archive/snippets/Conversion-routines/Number-bases/wordbin2hexascii.asm
# description: branch free conversion of a word in di to ascii in eax.
.intel_syntax noprefix
.code64
.global wordbin2hexascii

.section .text
__base.text:
wordbin2hexascii:
    push rbx
    push rcx
    mov ax,di
    ror rax,8
    rol ax,4
    shr al,4
    rol rax,16
    shr ax,4
    shr al,4
    mov ebx,0x06060606
    mov ecx,0xF0F0F0F0
    add eax,ebx
    and ecx,eax
    sub eax,ebx
    shr ecx,1
    sub eax,ecx
    shr ecx,3
    sub eax,ecx
    shr ebx,1
    add ebx,ecx
    shl ebx,4
    or eax,ebx
    pop rcx
    pop rbx
    ret
