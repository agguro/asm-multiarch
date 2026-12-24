# =============================================================================
# Project:      asm-linux-maintenance
# File:         decimal_line.s
# Description:  Append decimal digits and LF using three packed registers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================
# GNU General Public License version 3. Original 64-bit version 24 August 2014.
# Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

# Also used in the GPL v3 pipes example dated 24 August 2014.
    .section .text
    .p2align 2

# decimal_line takes unsigned a0, message a1 and length a2.
# Append decimal digits and LF in 21 free bytes and return new length a2.
# Preserve a1. Clobber a0, a2-a7 and t0-t2. Leaf with no stack.
    .global decimal_line
    .type   decimal_line, @function
decimal_line:
    add     a3, a1, a2
    mv      a4, zero
    mv      a5, zero
    mv      a6, zero
    li      a7, 10
.Ldivide:
    divu    t1, a0, a7
    remu    t0, a0, a7
    addi    t0, t0, 48
    mv      a0, t1
    # Shift the three-register field right by one byte and insert the
    # next digit at the top. Each low byte crosses into its neighbour.
    srli    a4, a4, 8
    slli    t2, a5, 56
    or      a4, a4, t2
    srli    a5, a5, 8
    slli    t2, a6, 56
    or      a5, a5, t2
    srli    a6, a6, 8
    slli    t2, t0, 56
    or      a6, a6, t2
    bnez    a0, .Ldivide
.Ldigit:
    srli    t0, a6, 56
    beqz    t0, .Lend
    sb      t0, 0(a3)
    addi    a3, a3, 1
    slli    a6, a6, 8
    srli    t2, a5, 56
    or      a6, a6, t2
    slli    a5, a5, 8
    srli    t2, a4, 56
    or      a5, a5, t2
    slli    a4, a4, 8
    j       .Ldigit
.Lend:
    sb      a7, 0(a3)
    addi    a3, a3, 1
    sub     a2, a3, a1
    ret
    .size   decimal_line, .-decimal_line

    .section .note.GNU-stack,"",@progbits
