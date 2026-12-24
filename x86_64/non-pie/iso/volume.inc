# =============================================================================
# Project:      asm-linux-maintenance
# File:         volume.inc
# Description:  Single-directory ISO 9660 image with an El Torito boot record.
# Architecture: x86 BIOS | GNU as
# =============================================================================

    .section .text
    .global _start
_start:
    .equ    block, 2048
    .macro  both value
    .long   \value
    .byte   ((\value)>>24)&255, ((\value)>>16)&255, ((\value)>>8)&255, (\value)&255
    .endm
    .macro  record sector, size, flags, file
    .byte   2f-1f+2, 0
1:
    both    \sector
    both    \size
    .byte   100, 1, 1, 0, 0, 0, 0
    .byte   \flags, 0, 0
    .byte   1, 0, 0, 1
    .byte   4f-3f
3:
    .if     \flags
    .byte   \file
    .else
    .ascii  "\file"
    .ascii  ";1"
    .endif
4:
    .balign 2, 0
2:
    .endm
    .org    16*block, 0
    .byte   1
    .ascii  "CD001"
    .byte   1, 0
    .fill   32, 1, 32
    .if     pem
    .ascii  "PEM1"
    .else
    .ascii  "AGGURO"
    .endif
    .org    16*block+72, 32
    .zero   8
    both    blocks
    .zero   32
    .byte   1,0,0,1, 1,0,0,1, 0,8,8,0
    both    10
    .long   19, 0
    .byte   0, 0, 0, 20
    .long   0
    record  21, 2048, 2, 0
    .org    16*block+813, 32
    .rept   4
    .ascii  "0000000000000000"
    .byte   0
    .endr
    .byte   1
    .org    17*block, 0
    .byte   0
    .ascii  "CD001"
    .byte   1
    .ascii  "EL TORITO SPECIFICATION"
    .org    17*block+71, 0
    .long   22
    .org    18*block, 0
    .byte   255
    .ascii  "CD001"
    .byte   1
    .org    19*block, 0
    .byte   1,0,21,0,0,0,1,0,0,0
    .org    20*block, 0
    .byte   1,0,0,0,0,21,0,1,0,0
    .org    21*block, 0
    record  21, 2048, 2, 0
    record  21, 2048, 2, 1
    record  22, 2048, 0, BOOTCAT.BIN
