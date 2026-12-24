# Source: nasm-archive/snippets/Conversion-routines/Number-bases/wordbin2bcd.asm
# description:  wordbin2bcd.packed:   Branch free word to packed bcd conversion.
.intel_syntax noprefix
.code64
.global wordbin2bcd.packed
.global wordbin2bcd.unpacked

.section .text
__base.text:
wordbin2bcd.unpacked:
    call wordbin2bcd.packed
    push rdx
    push rcx
    mov rdx,rax
    shl rdx,16
    or rax,rdx
    mov rcx,0x0000FFFF0000FFFF
    and rax,rcx
    mov rdx,rax
    shl rdx,8
    or rax,rdx
    mov rcx,0x000000FF00FF00FF
    and rax,rcx
    mov rdx,rax
    shl rdx,4
    or rax,rdx
    mov rcx,0x00000F0F0F0F0F0F
    and rax,rcx
    pop rcx
    pop rdx
    ret
wordbin2bcd.packed:
    push rdx
    push rcx
    mov rax,rdi
    and rax,0xFFFF
    mov cl,13
    ror rax,cl
wordbin2bcd.packed.repeat:
    push rcx
    mov rdx,rax
    mov rcx,0x0000000003333333
    add rdx,rcx
    mov rcx,0x0000000008888888
    and rdx,rcx
    shr rdx,3
    add rax,rdx
    shl rdx,1
    add rax,rdx
    rol rax,1
    pop rcx
    loop wordbin2bcd.packed.repeat
    pop rcx
    pop rdx
    ret
