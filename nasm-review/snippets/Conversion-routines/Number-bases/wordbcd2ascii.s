# Source: nasm-archive/snippets/Conversion-routines/Number-bases/wordbcd2ascii.asm
# description: convert 16 bit packed bcd in rdi to ascii in eax.
.intel_syntax noprefix
.code64
.global wordbcd2ascii

.section .text
__base.text:
wordbcd2ascii:
    mov rax,rdi
    and rax,0xFFFF
    or eax,0x33330000
    rol eax,4
    ror ax,4
    rol eax,8
    ror ax,4
    ror al,4
    ret
