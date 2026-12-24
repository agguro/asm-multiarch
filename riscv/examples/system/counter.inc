# =============================================================================
# Project:      asm-linux-maintenance
# File:         counter.inc
# Author:       Karsten Scheibler (original examples), 2004-AUG-09
# Description:  Fixed counter and one-digit hexadecimal observation.
# Architecture: RISC-V 64 | RV64GC Linux process entry
# =============================================================================

    .include "page.inc"
    .section .data
line:
    .ascii  "ebx: 00h\n"
    .equ    LINE_LEN, .-line
    .section .rodata
digits:
    .ascii  "0123456789ABCDEF"

    .section .text
    .p2align 2
# Fixed block. Load the selected initial value, add eight, return
# through s1. The second pass may supply a0 instead of loading it.
counter:
    li      a0, INITIAL
    .rept   8
    addi    a0, a0, 1
    .endr
    jr      s1
    .equ    COUNTER_LEN, .-counter
padding:
    nop

# Copy this counter only. s2 remains the base. Clobber a3-a5, t0 and t6.
    .macro  prepare_counter
    lla     s2, page
    lla     a3, counter
    li      a4, 0
.Lcopy:
    add     t0, a3, a4
    lw      a5, 0(t0)
    add     t0, s2, a4
    sw      a5, 0(t0)
    addi    a4, a4, 4
    li      t6, COUNTER_LEN
    bltu    a4, t6, .Lcopy
    .endm

# Display a0 in 0..15 using the historic register label. Clobber
# a0-a3 and a7. Ignore the write result as in the original exercise.
    .macro  observe
    lla     a1, line
    lla     a2, digits
    add     a2, a2, a0
    lbu     a3, 0(a2)
    sb      a3, 6(a1)
    li      a0, STDOUT
    li      a2, LINE_LEN
    li      a7, SYS_WRITE
    ecall
    .endm
