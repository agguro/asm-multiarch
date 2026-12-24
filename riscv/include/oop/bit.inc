# =============================================================================
# Project:      asm-linux-maintenance
# File:         bit.inc
# Description:  Object layout, construction and method dispatch for one bit.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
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

# Dispatch through the slot itself. Load uses a1. A method returns
# its value in a0. The optional callbacks receive the instance in a0.
    .macro  bit_call name, method
    lla     a0, \name+\method
    ld      t0, 0(a0)
    jalr    t0
    .endm
    .macro  bit_bind name, event, handler
    .if     (\event != on_changed) && (\event != on_set) && (\event != on_reset)
    .error  "bit callback requires an event slot"
    .endif
    lla     t0, \handler
    lla     t1, \name
    sd      t0, \event(t1)
    .endm
