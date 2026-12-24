# =============================================================================
# Project:      asm-linux-maintenance
# File:         catalog.s
# Description:  Agguro and Phoenix El Torito validation records and default entry.
# Architecture: BIOS | little endian | GNU as
# =============================================================================
    .section .text
    .global _start
_start:
    .long   1
    .if     pem
    .ascii  "Phoenix Technologies LTD"
    .short  0xe434
    .else
    .ascii  "Agguro Bootable CD      "
    .short  0xc523                      # Two spaces occupied the checksum slot.
    .endif
    .short  0xaa55
    .byte   0x88, 0                     # Bootable, no emulation
    .short  0, 0, 4                     # Default segment and four virtual sectors
    .long   23
    .org    2048
    .section .note.GNU-stack,"",@progbits
