# =============================================================================
# Project:      asm-linux-maintenance
# File:         floppy.s
# Description:  Assemble the FATs and root entry without mounting a device.
# Architecture: x86 BIOS | 1.44 MiB FAT12 image | AT&T Syntax
# =============================================================================

    .section .text
    .global _start
_start:
    .incbin "boot.bin"
    .rept   2
    .byte   0xf0, 0xff, 0xff, 0xff, 0x0f
    .zero   9*512-5
    .endr
    .ascii  "KERNEL  BIN"
    .byte   0x20
    .zero   14
    .short  2
    .long   kernel_end-kernel
    .org    33*512
kernel:
    .incbin "kernel.bin"
kernel_end:
    .org    34*512                      # Exactly one allocated cluster
    .org    2880*512
    .section .note.GNU-stack,"",@progbits
