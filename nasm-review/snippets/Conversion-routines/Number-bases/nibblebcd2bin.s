# Source: nasm-archive/snippets/Conversion-routines/Number-bases/nibblebcd2bin.asm
# description:  nibblebcd2bin: packed bcd nibble to binary conversion.
.intel_syntax noprefix
.code64
.global nibblebcd2bin

.section .text
__base.text:
nibblebcd2bin:
    mov rax,rdi
    and al,0x0F
    mov ah,al
    add ah,3
    and ah,0x08
    shr ah,2
    sub al,ah
    ror ah,1
    sub al,ah
    xor ah,ah
    ret
