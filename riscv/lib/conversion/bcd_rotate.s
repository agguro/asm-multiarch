# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd_rotate.s
# Description:  Archive rotations seeded with the high three source bits.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Read unsigned low bits of a0. Packed results use a0 or a1:a0 for
# qwords. Preserve integer scratch registers.
# A temporary sum marks digits >= 5. Add two plus one for each mark.
    .macro  correct reg
    add     a2, \reg, a3
    and     a2, a2, a4
    srli    a2, a2, 2
    add     \reg, \reg, a2
    srli    a2, a2, 1
    add     \reg, \reg, a2
    .endm

    .macro  packed name, bits
    .global \name\()bin2bcd.packed
    .type   \name\()bin2bcd.packed, @function
\name\()bin2bcd.packed:
.Lpack\name:
    addi    sp, sp, -32
    sd      a2, 0(sp)
    sd      a3, 8(sp)
    sd      a4, 16(sp)
    sd      a5, 24(sp)
    li      a3, 0x3333333333333333
    li      a4, 0x8888888888888888
    li      a5, (\bits-3)
    .if     \bits <= 16
# Keep pending bits in the high field, outside the marker mask.
    slli    a2, a0, (67-\bits)
    srli    a0, a0, (\bits-3)
    andi    a0, a0, 7
    or      a0, a0, a2
    slli    a4, a4, (64-\bits)
    srli    a4, a4, (64-\bits)
.Lrotate\@:
    correct a0
    srli    a2, a0, 63
    slli    a0, a0, 1
    or      a0, a0, a2
    addi    a5, a5, -1
    bne     a5, zero, .Lrotate\@
    .else
# Larger widths need separate space for the pending source bits.
    addi    sp, sp, -16
    sd      a6, 0(sp)
    sd      a7, 8(sp)
    slli    a6, a0, (67-\bits)
    srli    a0, a0, (\bits-3)
    andi    a0, a0, 7
    .if     \bits == 64
    li      a1, 0                   # Independent of caller's high word
    .endif
.Lcarry\@:
    correct a0
    .if     \bits == 64
    correct a1
    srli    a7, a0, 63
    slli    a1, a1, 1
    or      a1, a1, a7
    .endif
    srli    a7, a6, 63
    slli    a6, a6, 1
    slli    a0, a0, 1
    or      a0, a0, a7
    addi    a5, a5, -1
    bne     a5, zero, .Lcarry\@
    ld      a6, 0(sp)
    ld      a7, 8(sp)
    addi    sp, sp, 16
    .endif
    ld      a4, 16(sp)
    ld      a5, 24(sp)
    ld      a2, 0(sp)
    ld      a3, 8(sp)
    addi    sp, sp, 32
    ret
    .size   \name\()bin2bcd.packed, .-\name\()bin2bcd.packed
    .endm

# Double spacing successively for groups of four, two and one digit.
    .macro  spread reg
    slli    t0, \reg, 16
    or      \reg, \reg, t0
    li      t0, 0x0000ffff0000ffff
    and     \reg, \reg, t0
    slli    t0, \reg, 8
    or      \reg, \reg, t0
    li      t0, 0x00ff00ff00ff00ff
    and     \reg, \reg, t0
    slli    t0, \reg, 4
    or      \reg, \reg, t0
    li      t0, 0x0f0f0f0f0f0f0f0f
    and     \reg, \reg, t0
    .endm

# Unpacked results use a0 through word, a1:a0 for dword, and the
# explicit destination a1 for the 20-byte qword result.
    .macro  family name, bits
    packed  \name, \bits
    .global \name\()bin2bcd.unpacked
    .type   \name\()bin2bcd.unpacked, @function
\name\()bin2bcd.unpacked:
    addi    sp, sp, -32
    sd      t0, 16(sp)
    sd      a1, 24(sp)
    sd      a2, 0(sp)
    sd      ra, 8(sp)
    call    .Lpack\name
    .if     \bits == 64
    mv      a2, a1
    spread  a2
    .endif
    .if     \bits >= 32
    srli    a1, a0, 32
    spread  a1
    slli    a0, a0, 32
    srli    a0, a0, 32
    .endif
    .if     \bits <= 8
    andi    a2, a0, 15
    srli    a0, a0, 4
    andi    t0, a0, 15
    slli    t0, t0, 8
    or      a2, a2, t0
    srli    a0, a0, 4
    slli    a0, a0, 16
    or      a0, a0, a2
    .else
    spread  a0
    .endif
    .if     \bits == 64
    ld      t0, 24(sp)
    .rept   8
    sb      a0, 0(t0)
    sb      a1, 8(t0)
    srli    a0, a0, 8
    srli    a1, a1, 8
    addi    t0, t0, 1
    .endr
    .rept   4
    sb      a2, 8(t0)
    srli    a2, a2, 8
    addi    t0, t0, 1
    .endr
    ld      a1, 24(sp)
    .endif
    ld      t0, 16(sp)
    ld      a2, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .size   \name\()bin2bcd.unpacked, .-\name\()bin2bcd.unpacked
    .endm
    family  nibble, 4
    family  byte, 8
    family  word, 16
    family  dword, 32
    family  qword, 64

    .section .note.GNU-stack,"",@progbits
