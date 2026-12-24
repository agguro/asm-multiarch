# Source: nasm-archive/examples/qt/qtwidgetnasm/asm/sayhello.asm
# description: returns the address of the unicode string 'Hello from Nasm' to the
.intel_syntax noprefix
.code64
.global sayhello

.section .rodata
__base.rodata:
hello:
    .ascii "H"
    .byte 0
    .ascii "e"
    .byte 0
    .ascii "l"
    .byte 0
    .ascii "l"
    .byte 0
    .ascii "o"
    .byte 0
    .ascii " "
    .byte 0
    .ascii "f"
    .byte 0
    .ascii "r"
    .byte 0
    .ascii "o"
    .byte 0
    .ascii "m"
    .byte 0
    .ascii " "
    .byte 0
    .ascii "N"
    .byte 0
    .ascii "a"
    .byte 0
    .ascii "s"
    .byte 0
    .ascii "m"
    .byte 0
    .ascii "."
    .byte 0
    .byte 0
    .byte 0
    .byte 0

.section .text
__base.text:
sayhello:
    mov rax, OFFSET FLAT:hello
    ret
