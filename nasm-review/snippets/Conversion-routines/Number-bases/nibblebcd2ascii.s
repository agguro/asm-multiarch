# Source: nasm-archive/snippets/Conversion-routines/Number-bases/nibblebcd2ascii.asm
# description: Convert a bcd nibble in lower 4 bits of rdi to ascii in rax.
.intel_syntax noprefix
.code64
.global nibblebcd2ascii

.section .text
__base.text:
nibblebcd2ascii:
    mov rax,rdi
    and rax,0x0F
    or al,0x30
    ret
