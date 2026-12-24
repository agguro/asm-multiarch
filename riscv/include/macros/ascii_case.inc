# =============================================================================
# Project:      asm-linux-maintenance
# File:         ascii_case.inc
# Description:  In-place ASCII case bodies selected by FILTER and WIDTH.
#               Preserve a0. Legacy uses two cursors, scalar uses comparison
#               masks and V 1.0 processes aligned groups of 16, 32 or 64 bytes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    UPPER, 1
    .equ    LOWER, 2
    .equ    TOGGLE, 3
    .equ    CASE_BIT, 32
    .if     FILTER == UPPER
    .equ    FIRST, 'a'
    .else
    .equ    FIRST, 'A'
    .endif

    .ifdef  LEGACY
# Save temporary registers and walk distinct load and store cursors.
    addi    sp, sp, -32
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    sd      a3, 16(sp)
    sd      t6, 24(sp)
    mv      a1, a0
    mv      a2, a0
.Lscan:
    lbu     a3, 0(a1)
    addi    a1, a1, 1
    beqz    a3, .Lrestore
    .if     FILTER != UPPER
    li      t6, 'A'
    bltu    a3, t6, .Lcopy
    li      t6, 'Z'
    bleu    a3, t6, .Lchange
    .endif
    .if     FILTER != LOWER
    li      t6, 'a'
    bltu    a3, t6, .Lcopy
    li      t6, 'z'
    bgtu    a3, t6, .Lcopy
    .else
    j       .Lcopy
    .endif
.Lchange:
    xori    a3, a3, CASE_BIT
.Lcopy:
    sb      a3, 0(a2)
    addi    a2, a2, 1
    j       .Lscan
.Lrestore:
    ld      t6, 24(sp)
    ld      a3, 16(sp)
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 32
    ret
    .else

    mv      a1, a0
    .if     WIDTH == 1
.Lscalar:
    lbu     a2, 0(a1)
    beqz    a2, .Ldone
    addi    a3, a2, -FIRST
    li      t6, 25
    .ifdef  BRANCH
    bleu    a3, t6, .Lflip
    addi    a3, a2, -'a'
    li      t6, 25
    bgtu    a3, t6, .Ladvance
.Lflip:
    xori    a2, a2, CASE_BIT
    sb      a2, 0(a1)
.Ladvance:
    addi    a1, a1, 1
    .else
    sltiu   a3, a3, 26
    .if     FILTER == TOGGLE
    addi    a4, a2, -'a'
    li      t6, 25
    sltiu   a4, a4, 26
    or      a3, a3, a4
    .endif
    slli    t0, a3, 5
    xor     a2, a2, t0              # Boolean becomes the ASCII case bit
    sb      a2, 0(a1)
    addi    a1, a1, 1
    .endif
    j       .Lscalar
    .else

    .option push
    .option arch, +v
    li      a4, WIDTH
    li      a5, FIRST
    li      a6, CASE_BIT
    li      a7, 26
    j       .Lalign
.Lbyte:
    lbu     a2, 0(a1)
    beqz    a2, .Ldone
    .if     FILTER == TOGGLE
    andi    a3, a2, -33
    addi    a3, a3, -FIRST
    .else
    addi    a3, a2, -FIRST
    .endif
    li      t6, 25
    bgtu    a3, t6, .Lskip
    xori    a2, a2, CASE_BIT
    sb      a2, 0(a1)
.Lskip:
    addi    a1, a1, 1
.Lalign:
    andi    t5, a1, (WIDTH-1)
    bne     t5, zero, .Lbyte
    .if     WIDTH == 16
    vsetvli zero, a4, e8, m1, ta, mu
    .elseif WIDTH == 32
    vsetvli zero, a4, e8, m2, ta, mu
    .else
    vsetvli zero, a4, e8, m4, ta, mu
    .endif
.Lblock:
    # Never store a whole block containing a terminator. The byte
    # loop stops at the first zero even if later bytes are letters.
    vle8.v  v8, (a1)
    vmseq.vi v0, v8, 0
    vfirst.m a2, v0
    bgez    a2, .Lbyte
    .if     FILTER == TOGGLE
    li      a3, -33
    vand.vx v12, v8, a3
    vsub.vx v12, v12, a5
    .else
    vsub.vx v12, v8, a5
    .endif
    vmsltu.vx v0, v12, a7
    vxor.vx v8, v8, a6, v0.t
    vse8.v  v8, (a1)
    addi    a1, a1, WIDTH
    j       .Lblock
    .option pop
    .endif
.Ldone:
    ret
    .endif
