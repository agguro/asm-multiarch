# =============================================================================
# Project:      asm-linux-maintenance
# File:         floppy.s
# Description:  Wrap a 1.44 MiB floppy in an El Torito ISO.
# Architecture: x86 BIOS | GNU as
# =============================================================================

    .equ    pem, 0
    .equ    blocks, 23+720
    .include "../iso/volume.inc"
    record  23, 1474560, 0, BOOT.FLP
    .org    22*block, 0
    .long   1
    .ascii  "Agguro Bootable CD      "
    .short  0xc523, 0xaa55
    .byte   0x88, 2                     # Bootable, 1.44 MiB floppy emulation
    .short  0, 0, 1                     # BIOS loads the first virtual sector
    .long   23
    .org    23*block, 0
    .incbin "floppy.bin"
    .org    blocks*block, 0
    .section .note.GNU-stack,"",@progbits
