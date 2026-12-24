# Source: nasm-archive/libraries/source/datetime/quadrimester.asm
# description: calculating in which quadrimester a month is.
.intel_syntax noprefix
.code64

.section .text
__base.text:
.global quadrimester
quadrimester:
    mov rax,rdi
    dec al
    shr al,2
    inc al
    ret
