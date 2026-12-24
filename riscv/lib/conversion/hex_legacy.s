# =============================================================================
# Project:      asm-linux-maintenance
# File:         hex_legacy.s
# Description:  Archive uppercase hexadecimal by per-digit carry adjustment.
# Architecture: RISC-V 64 | Linux RV64GC LP64D, optional V 1.0
# =============================================================================

    .section .text
    .p2align 2
# Read low input bits from a0, returning fixed-width ASCII in a0
# or a1:a0 for qwords. Preserve scratch registers except where marked.
# For A–F subtract nine and select the 0x40 prefix instead of 0x30.
    .macro  digit reg
    addi    a3, \reg, 6
    srli    a3, a3, 4
    sub     \reg, \reg, a3
    slli    t0, a3, 3
    sub     \reg, \reg, t0
    addi    a3, a3, 3
    slli    t0, a3, 4
    or      \reg, \reg, t0
    .endm
    .global nibblebin2hexascii
    .type   nibblebin2hexascii, @function
nibblebin2hexascii:
    addi    sp, sp, -32
    sd      t0, 16(sp)
    sd      a3, 0(sp)
    andi    a0, a0, 15
    digit   a0
    ld      a3, 0(sp)
    ld      t0, 16(sp)
    addi    sp, sp, 32
    ret
    .size   nibblebin2hexascii, .-nibblebin2hexascii

    .global bytebin2hexascii
    .type   bytebin2hexascii, @function
bytebin2hexascii:
    addi    sp, sp, -32
    sd      t0, 16(sp)
    sd      a2, 0(sp)
    sd      a3, 8(sp)
    srli    a2, a0, 4
    andi    a2, a2, 15
    andi    a0, a0, 15
    digit   a2
    digit   a0
    slli    t0, a2, 8
    or      a0, a0, t0
    ld      a2, 0(sp)
    ld      a3, 8(sp)
    ld      t0, 16(sp)
    addi    sp, sp, 32
    ret
    .size   bytebin2hexascii, .-bytebin2hexascii

# Spread four or eight nibbles to byte boundaries. Each byte can
# then be adjusted independently because its interim sum is <= 21.
    .macro  spread reg, wide
    .if     \wide
    slli    t0, \reg, 16
    or      \reg, \reg, t0
    li      t0, 0x0000ffff0000ffff
    and     \reg, \reg, t0
    .endif
    slli    t0, \reg, 8
    or      \reg, \reg, t0
    li      t0, 0x00ff00ff00ff00ff
    and     \reg, \reg, t0
    slli    t0, \reg, 4
    or      \reg, \reg, t0
    li      t0, 0x0f0f0f0f0f0f0f0f
    and     \reg, \reg, t0
    .endm
    .macro  adjust reg
    li      a2, 0x0606060606060606
    add     a3, \reg, a2
    li      t0, 0x1010101010101010
    and     a3, a3, t0
    srli    t0, a3, 1
    sub     \reg, \reg, t0
    srli    t0, a3, 4
    sub     \reg, \reg, t0
    li      a2, 0x3030303030303030
    add     a3, a3, a2
    or      \reg, \reg, a3
    .endm

    .macro  scalar name, bits
    .global \name
    .type   \name, @function
\name:
    addi    sp, sp, -32
    sd      t0, 16(sp)
    sd      a2, 0(sp)
    sd      a3, 8(sp)
    .if     \bits == 64
    srli    a1, a0, 32
    spread  a1, 1
    adjust  a1
    .endif
    .if     \bits == 16
    slli    a0, a0, 48
    srli    a0, a0, 48
    spread  a0, 0
    .else
    slli    a0, a0, 32
    srli    a0, a0, 32
    spread  a0, 1
    .endif
    adjust  a0
    .if     \bits == 16
    slli    a0, a0, 32
    srli    a0, a0, 32
    .endif
    ld      a2, 0(sp)
    ld      a3, 8(sp)
    ld      t0, 16(sp)
    addi    sp, sp, 32
    ret
    .size   \name, .-\name
    .endm
    scalar  wordbin2hexascii, 16
    scalar  dwordbin2hexascii, 32
    scalar  qwordbin2hexascii_scalar, 64

# Require HWCAP V. The chaos demo variants allow v8–v11 to
# change. Display order puts the leading digit at the lowest address
# when storing a0 then a1 on a little-endian machine.
    .option push
    .option arch, +v
    .macro  vector name, volatile, display
    .global \name
    .type   \name, @function
\name:
    addi    sp, sp, -32
    sd      t0, 16(sp)
    sd      t1, 24(sp)
    srli    a1, a0, 32
    slli    a0, a0, 32
    srli    a0, a0, 32
    spread  a0, 1
    spread  a1, 1
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    mv      t1, sp
    .if     !\volatile
    # Whole-register stores preserve inactive lanes at any VLEN.
    csrr    t0, vlenb
    slli    t0, t0, 2
    sub     sp, sp, t0
    vs4r.v  v8, (sp)
    .endif
    vsetivli zero, 16, e8, m1, ta, ma
    vle8.v  v8, (t1)
    vadd.vi v9, v8, 6
    vsrl.vi v9, v9, 4
    vsub.vv v8, v8, v9
    vsll.vi v10, v9, 3
    vsub.vv v8, v8, v10
    vadd.vi v9, v9, 3
    vsll.vi v9, v9, 4
    vor.vv  v8, v8, v9
    .if     \display
    vid.v   v10
    vrsub.vi v10, v10, 15
    vrgather.vv v11, v8, v10
    vse8.v  v11, (t1)
    .else
    vse8.v  v8, (t1)
    .endif
    .if     !\volatile
    vl4re8.v v8, (sp)
    mv      sp, t1
    .endif
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    ld      t0, 16(sp)
    ld      t1, 24(sp)
    addi    sp, sp, 32
    ret
    .size   \name, .-\name
    .endm
    .ifdef  chaos_display
    .ifdef  chaos_volatile
    vector  qwordbin2hexascii, 1, 1
    .else
    vector  qwordbin2hexascii, 0, 1
    .endif
    .else
    vector  qwordbin2hexascii, 0, 0
    vector  qwordbin2hexascii_volatile, 1, 0
    vector  qwordbin2hexascii_display, 1, 1
    .endif

    .option pop
    .section .note.GNU-stack,"",@progbits
