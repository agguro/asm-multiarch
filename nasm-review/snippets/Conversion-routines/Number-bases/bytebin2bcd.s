# Source: nasm-archive/snippets/Conversion-routines/Number-bases/bytebin2bcd.asm
# description:  bytebin2bcd.packed:   Branch free byte to packed bcd conversion.
.intel_syntax noprefix
.code64
.global bytebin2bcd.packed
.global bytebin2bcd.unpacked

.section .text
__base.text:
bytebin2bcd.unpacked:
    call bytebin2bcd.packed
    shl rax,8
    ror ax,4
    ror al,4
    ret
bytebin2bcd.packed:
    push rcx
    push rdx
    mov rax,rdi
    and rax,0xFF
    mov cl,5
    ror rax,cl
bytebin2bcd.packed.repeat:
    push rcx
    mov rdx,rax
    add rdx,0x33
    and rdx,0x88
    and rdx,rcx
    shr rdx,3
    add rax,rdx
    shl rdx,1
    add rax,rdx
    pop rcx
    rol rax,1
    loop bytebin2bcd.packed.repeat
    pop rdx
    pop rcx
    ret
