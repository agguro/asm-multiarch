# =============================================================================
# Project:      asm-linux-maintenance
# File:         iso.s
# Description:  Single-directory ISO 9660 image with an El Torito boot record.
# Architecture: x86 BIOS | GNU as
# =============================================================================

    .equ    blocks, 28
    .include "../iso/volume.inc"
    record  23, 2048, 0, BOOTLOAD.BIN
    record  24, kernel_size, 0, KERNEL.BIN
    .if     pem
    record  25, first_size, 0, PEM1.BIN
    record  26, second_size, 0, PEM2.BIN
    record  27, third_size, 0, PEM3.BIN
    .else
    record  25, first_size, 0, SHELL.BIN
    .endif
    .org    22*block, 0
    .incbin "catalog.bin"
    .incbin "boot.bin"
kernel:
    .incbin "kernel.bin"
    .equ    kernel_size, .-kernel
    .org    25*block, 0
first:
    .if     pem
    .incbin "build/pem1/payload.bin"
    .equ    first_size, .-first
    .org    26*block, 0
second:
    .incbin "build/pem2/payload.bin"
    .equ    second_size, .-second
    .org    27*block, 0
third:
    .incbin "build/pem3/payload.bin"
    .equ    third_size, .-third
    .else
    .incbin "payload.bin"
    .equ    first_size, .-first
    .endif
    .org    28*block, 0
    .section .note.GNU-stack,"",@progbits
