# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pack a synthetic address for a channel-one stream greeting.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .equ    SOCKET_TYPE, 1          # SOCK_STREAM
    .equ    PROTOCOL, 3             # BTPROTO_RFCOMM
    .equ    AF_BLUETOOTH, 31
    .section .data
    .balign 2
endpoint:
    .short  AF_BLUETOOTH
destination:
    .skip   6
    .byte   1, 0                    # Channel followed by alignment padding
endpoint_end:

    .section .rodata
fixed_address:
    .asciz  "02:1A:2B:3C:4D:5E"

    .macro  load_address
    ld      a0, 0(sp)
    li      t6, 1
    bne     a0, t6, .Lerror
    lla     a1, fixed_address
    .endm
    .include "../client.inc"
