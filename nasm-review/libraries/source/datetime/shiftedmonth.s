# Source: nasm-archive/libraries/source/datetime/shiftedmonth.asm
# description: Calculates the shifted month from a given month in rdi, which can be used to calculate
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global shiftedmonth
shiftedmonth:
    mov rax,rdi
    and rax,0b1111
    dec ax
    dec ax
    dec ax
    and ax,0b1111010000001111
    not ah
    and al,ah
    inc al
    and ax,0b1111
    ret
