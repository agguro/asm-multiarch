# Source: nasm-archive/libraries/source/datetime/trimester.asm
# description: calculating in which trimester a month is.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global trimester
trimester:
    mov rax,rdi
    mov ah, al
    inc ah
    shr ah,3
    shl ah,1
    add al,ah
    shr al,2
    inc al
    xor ah,ah
    ret
