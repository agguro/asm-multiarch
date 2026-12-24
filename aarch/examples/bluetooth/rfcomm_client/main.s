// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Pack a synthetic address for a channel-one stream greeting.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .equ    SOCKET_TYPE, 1          // SOCK_STREAM
    .equ    PROTOCOL, 3             // BTPROTO_RFCOMM
    .equ    AF_BLUETOOTH, 31
    .section .data
    .balign 2
endpoint:
    .short  AF_BLUETOOTH
destination:
    .skip   6
    .byte   1, 0                    // Channel followed by alignment padding
    .equ    ENDPOINT_LEN, .-endpoint

    .section .rodata
fixed_address:
    .asciz  "02:1A:2B:3C:4D:5E"

    .macro  load_address
    ldr     x0, [sp]
    cmp     x0, #1                  // This variant takes no arguments
    b.ne    .Lerror
    adr     x1, fixed_address
    .endm
    .include "../client.inc"
