# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Prepare an L2CAP sequenced-packet endpoint for PSM 0x1001.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# =============================================================================

    .equ    SOCKET_TYPE, 5          # SOCK_SEQPACKET
    .equ    PROTOCOL, 0             # BTPROTO_L2CAP
    .equ    AF_BLUETOOTH, 31
    .section .data
    .balign 2
endpoint:
    .short  AF_BLUETOOTH, 0x1001
destination:
    .skip   6
    .short  0                       # CID
    .byte   0, 0                    # Address type and padding
endpoint_end:

    .section .rodata
usage:
    .ascii  "usage: l2cap-client <bt_addr>\n"
    .equ    USAGE_LEN, .-usage

    .macro  load_address
    ld      a0, 0(sp)
    li      t6, 2
    beq     a0, t6, .Largument
    li      a0, STDERR
    lla     a1, usage
    li      a2, USAGE_LEN
    call    write_span
    li      a0, 2
    j       .Lexit
.Largument:
    ld      a1, 16(sp)              # argv[1] follows argc and argv[0]
    .endm
    .include "../client.inc"
