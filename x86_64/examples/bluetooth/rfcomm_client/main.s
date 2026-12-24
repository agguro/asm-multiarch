# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  RFCOMM channel one greeting with a fixed synthetic address.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    socket_type, 1
    .equ    protocol, 3
    .section .data
endpoint:
    .short  31
destination:
    .skip   6
    .byte   1, 0                        # Channel followed by alignment padding
    .equ    endpoint_len, .-endpoint
    .section .rodata
fixed_address:
    .asciz  "02:1A:2B:3C:4D:5E"

    .macro  load_address
    cmpq    $1, (%rsp)
    jne     .Lerror
    leaq    fixed_address(%rip), %rsi
    .endm
    .include "../client.inc"
