# Source: nasm-archive/snippets/Conversion-routines/Number-bases/bytebcd2ascii.asm
# description: Convert a 8 bit packed bcd in lower 8 bits of rdi to ascii in rax.
.intel_syntax noprefix
.code64
.global bytebcd2ascii

.section .text
__base.text:
bytebcd2ascii:
    mov rax,rdi
    and rax,0xFF
    mov ah,0x33
    rol ax,4
    rol al,4
    ret
