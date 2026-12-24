# Source: nasm-archive/examples/qt/qtwidgetnasm/asm/qchar.asm
# description:
.intel_syntax noprefix
.code64
.global getunicode
.global setunicode

.section .text
__base.text:
getunicode:
    xor rax,rax
    mov ax,word ptr [rdi]
    ret
setunicode:
    mov ax,0x0047
    ret
