# Source: nasm-archive/projects/boot-cdrom/bootcat/bootcat.asm
.intel_syntax noprefix
# org 0
.code16
BootCat:
    .long 1
    .ascii "Phoenix Technologies LTD4"
    .byte 0xE4
    .byte 0x55
    .byte 0xAA
.if (2048-(.-BootCat))
    .zero (2048-(.-BootCat))
.endif
