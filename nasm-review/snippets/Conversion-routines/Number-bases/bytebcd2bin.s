# Source: nasm-archive/snippets/Conversion-routines/Number-bases/bytebcd2bin.asm
# description:  bytebcd2bin: packed bcd byte to binary conversion.
.intel_syntax noprefix
.code64
.global bytebcd2bin

.section .text
__base.text:
bytebcd2bin:
    push rcx
    mov rax,rdi
    and al,0xFF
    ror eax,1
    mov rcx,4
bytebcd2bin.repeat:
    mov ah,al
    add ah,0x33
    and ah,0x88
    shr ah,2
    sub al,ah
    shr ah,1
    sub al,ah
    xor ah,ah
    ror eax,1
    loop bytebcd2bin.repeat
    rol eax,5
    pop rcx
    ret
