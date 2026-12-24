# Source: nasm-archive/libraries/source/datetime/semester.asm
# description: calculating in which semester a month is.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global semester
semester:
    mov rax,rdi
    inc al
    shr al,3
    inc al
    ret
