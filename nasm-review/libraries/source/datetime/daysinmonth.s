# Source: nasm-archive/libraries/source/datetime/daysinmonth.asm
# description: Allthough easy solvable with a table of monthnumber as index and the days as values,
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global daysinmonth
daysinmonth:
    mov rax,rdi
    mov ah,al
    shr ah,3
    xor ah,al
    and ah,1
    or ah,28
    dec al
    dec al
    or al,0xF0
    dec al
    shr al,3
    and al,2
    or ah,al
    shr ax,8
    ret
