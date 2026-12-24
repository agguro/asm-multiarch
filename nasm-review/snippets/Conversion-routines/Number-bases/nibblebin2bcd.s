# Source: nasm-archive/snippets/Conversion-routines/Number-bases/nibblebin2bcd.asm
# description:  nibblebin2bcd.packed:   Branch free nibble to packed bcd conversion.
.intel_syntax noprefix
.code64
.global nibblebin2bcd.packed
.global nibblebin2bcd.unpacked

.section .text
__base.text:
nibblebin2bcd.unpacked:
    call nibblebin2bcd.packed
    shl ax,4
    shr al,4
    ret
nibblebin2bcd.packed:
    mov rax,rdi
    ror rax,1
    push rdx
    mov dl,al
    add dl,3
    and dl,8
    shr dl,3
    add al,dl
    shl dl,1
    add al,dl
    rol rax,1
    pop rdx
    ret
