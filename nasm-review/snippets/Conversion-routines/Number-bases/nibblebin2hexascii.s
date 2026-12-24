# Source: nasm-archive/snippets/Conversion-routines/Number-bases/nibblebin2hexascii.asm
# description: branch free conversion of a nible in rdi to ascii in rax.
.intel_syntax noprefix
.code64
.global nibblebin2hexascii

.section .text
__base.text:
nibblebin2hexascii:
    mov rax,rdi
    and rax,0x0F
    shl ax,4
    add ax,0x0060
    shr al,4
    sub al,6
    and al,0x0F
    sub al,ah
    shl ah,3
    sub al,ah
    add ah,0x18
    shl ah,1
    or al,ah
    xor ah,ah
    ret
