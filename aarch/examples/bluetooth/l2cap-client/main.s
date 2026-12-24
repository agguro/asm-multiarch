// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Prepare an L2CAP sequenced-packet endpoint for PSM 0x1001.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .equ    SOCKET_TYPE, 5          // SOCK_SEQPACKET
    .equ    PROTOCOL, 0             // BTPROTO_L2CAP
    .equ    AF_BLUETOOTH, 31
    .section .data
    .balign 2
endpoint:
    .short  AF_BLUETOOTH, 0x1001
destination:
    .skip   6
    .short  0                       // CID
    .byte   0, 0                    // Address type and padding
    .equ    ENDPOINT_LEN, .-endpoint

    .section .rodata
usage:
    .ascii  "usage: l2cap-client <bt_addr>\n"
    .equ    USAGE_LEN, .-usage

    .macro  load_address
    ldr     x0, [sp]
    cmp     x0, #2
    b.eq    .Largument
    mov     x0, #STDERR
    adr     x1, usage
    mov     x2, #USAGE_LEN
    bl      write_span
    mov     x0, #2
    b       .Lexit
.Largument:
    ldr     x1, [sp, #16]           // argv[1] follows argc and argv[0]
    .endm
    .include "../client.inc"
