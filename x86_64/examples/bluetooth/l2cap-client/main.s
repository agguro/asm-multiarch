# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Address a sequenced-packet greeting to L2CAP PSM 0x1001.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    socket_type, 5
    .equ    protocol, 0
    .section .data
endpoint:
    .short  31, 0x1001                  # Bluetooth byte order is little-endian.
destination:
    .skip   6
    .short  0                           # CID
    .byte   0, 0                        # Address type and padding
    .equ    endpoint_len, .-endpoint
    .section .rodata
usage:
    .ascii  "usage: l2cap-client <bt_addr>\n"
    .equ    usage_len, .-usage

    .macro  load_address
    cmpq    $2, (%rsp)
    je      1f
    movl    $2, %edi
    leaq    usage(%rip), %rsi
    movl    $usage_len, %edx
    call    write_span
    movl    $2, %edi
    jmp     .Lexit
1:
    movq    16(%rsp), %rsi
    .endm
    .include "../client.inc"
