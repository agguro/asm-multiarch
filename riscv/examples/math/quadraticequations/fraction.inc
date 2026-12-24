# =============================================================================
# Project:      asm-linux-maintenance
# File:         fraction.inc
# Description:  Fraction objects with relative method offsets and binary GCD.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    numerator, 0
    .equ    denominator, 8
    .equ    sign, 16
    .equ    load_method, 20
    .equ    simplify_method, 24
    .equ    write_method, 28
    .equ    stride, 32

    .section .data
    .balign 8
coefficients:
    .rept   3
    .quad   0, 0
    .long   1
    .long   fraction_load-.
    .long   fraction_simplify-.
    .long   fraction_write-.
    .endr

    .section .text

    .p2align 2
# Resolve the signed offset relative to its own field. a0 is the object.
    .macro  invoke method
    addi    t0, a0, \method
    lw      t1, 0(t0)
    add     t0, t0, t1
    jalr    t0
    .endm

# fraction_load takes object a0 and signed ratio a1/a2. Save unsigned
# magnitudes and sign. Preserve a0. Reject zero denominators.
    .type   fraction_load, @function
fraction_load:
    beqz    a2, .Lbad
    xor     a3, a1, a2
    srai    a3, a3, 63
    ori     a3, a3, 1
# Magnitude 2^63 is valid as an unsigned value.
    bgez    a1, 1f
    neg     a1, a1
1:
    bgez    a2, 1f
    neg     a2, a2
1:
    sd      a1, 0(a0)
    sd      a2, 8(a0)
    sw      a3, sign(a0)
    ret
    .size   fraction_load, .-fraction_load

# Reduce the object at a0 with Stein's binary GCD. Clobber a1-a6.
    .type   fraction_simplify, @function
fraction_simplify:
    ld      a1, 0(a0)
    ld      a2, 8(a0)
    bnez    a1, .Lcommon
    li      a2, 1
    sd      a2, denominator(a0)
    ret
.Lcommon:
    mv      a3, zero
.Lboth:
    or      a4, a1, a2
    andi    a4, a4, 1
    bnez    a4, .Lodd_u
    srli    a1, a1, 1
    srli    a2, a2, 1
    addi    a3, a3, 1
    j       .Lboth
.Lodd_u:
    andi    a4, a1, 1
    bnez    a4, .Lodd_v
    srli    a1, a1, 1
    j       .Lodd_u
.Lodd_v:
    andi    a4, a2, 1
    bnez    a4, .Lorder
    srli    a2, a2, 1
    j       .Lodd_v
.Lorder:
    bleu    a1, a2, .Lsubtract
    xor     a2, a1, a2
    xor     a1, a1, a2
    xor     a2, a1, a2
.Lsubtract:
    sub     a2, a2, a1
    bne     a2, zero, .Lodd_v
    sll     a4, a1, a3              # Restore common powers of two
    ld      a5, 0(a0)
    ld      a6, 8(a0)
    divu    a5, a5, a4
    divu    a6, a6, a4
    sd      a5, 0(a0)
    sd      a6, 8(a0)
    ret
    .size   fraction_simplify, .-fraction_simplify

# Private decimal writer. Append unsigned a0 at a1, advancing a1.
# Allow 20 bytes. Clobber a0-a5. Reserve aligned scratch.
    .type   decimal, @function
decimal:
    mv      a2, sp
    addi    sp, sp, -32
    li      a3, 10
.Ldivide:
    divu    a4, a0, a3
    remu    a5, a0, a3
    addi    a5, a5, '0'
    addi    a2, a2, -1
    sb      a5, 0(a2)
    mv      a0, a4
    bnez    a0, .Ldivide
    addi    a3, sp, 32
.Lcopy:
    lbu     a0, 0(a2)
    addi    a2, a2, 1
    sb      a0, 0(a1)
    addi    a1, a1, 1
    bltu    a2, a3, .Lcopy
    addi    sp, sp, 32
    ret
    .size   decimal, .-decimal

# fraction_write takes object a0, cursor a1 and degree a2 (2,1,0)
# or standalone mode -1 or -2 (force plus). Return advanced cursor a0.
# Allow 45 bytes. May change volatile registers.
    .type   fraction_write, @function
fraction_write:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    sd      s2, 16(sp)
    mv      s1, a0
    mv      s2, a2
    ld      a0, 0(s1)
    bnez    a0, .Lsign
    bgez    s2, .Lfinish
.Lsign:
    lw      a2, sign(s1)
    li      a3, '-'
    bltz    a2, .Lemit
    li      t6, 2
    beq     s2, t6, .Lnum
    li      t6, -1
    beq     s2, t6, .Lnum
    li      a3, '+'
.Lemit:
    sb      a3, 0(a1)
    addi    a1, a1, 1
.Lnum:
    li      t6, 1
    bne     a0, t6, .Lshow
    bgt     s2, zero, .Lvariable
.Lshow:
    call    decimal
    ble     s2, zero, .Lslash
.Lvariable:
    li      a3, 'x'
    sb      a3, 0(a1)
    addi    a1, a1, 1
    li      t6, 2
    bne     s2, t6, .Lslash
    li      a3, 0xb2c2              # UTF-8 superscript two
    sb      a3, 0(a1)
    srli    a3, a3, 8
    sb      a3, 1(a1)
    addi    a1, a1, 2
.Lslash:
    ld      a0, denominator(s1)
    bltz    s2, .Lshow_den
    li      t6, 1
    beq     a0, t6, .Lfinish
.Lshow_den:
    li      a3, '/'
    sb      a3, 0(a1)
    addi    a1, a1, 1
    call    decimal
.Lfinish:
    mv      a0, a1
    ld      s2, 16(sp)
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    ret
    .size   fraction_write, .-fraction_write
