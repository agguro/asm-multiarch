# =============================================================================
# Project:      asm-linux-maintenance
# File:         bit.inc
# Description:  Object layout, construction and method dispatch for one bit.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    bit_value, 0
    .equ    bit_set, 8
    .equ    bit_reset, 16
    .equ    bit_invert, 24
    .equ    bit_get, 32
    .equ    bit_load, 40
    .equ    on_changed, 48
    .equ    on_set, 56
    .equ    on_reset, 64
    .equ    bit_size, 72

    .macro  bit_object name
    .balign 8
    .set    \name, .
    .quad   0
    .quad   BITSet, BITReset, BITInvert, BITGet, BITLoad
    .quad   0, 0, 0
    .endm

    .macro  bit_call name, method
    leaq    \name+\method(%rip), %rax
    call    *(%rax)
    .endm

    .macro  bit_bind name, event, handler
    leaq    \handler(%rip), %rdx
    movq    %rdx, \name+\event(%rip)
    .endm
