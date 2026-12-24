# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2ascii.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Expand valid packed decimal nibbles to fixed-width ASCII.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# Scalar routines take valid packed digits in the low bits of a0.
# Return units in the low byte, with leading zeros and no terminator.
# The four-bit historical and newer names implement the same operation.
    .global bcd2ascii_uint4
    .global nibblebcd2ascii
    .type   bcd2ascii_uint4, @function
    .type   nibblebcd2ascii, @function
bcd2ascii_uint4:
nibblebcd2ascii:
    andi    a0, a0, 15
    ori     a0, a0, '0'
    ret
    .size   bcd2ascii_uint4, .-bcd2ascii_uint4
    .size   nibblebcd2ascii, .-nibblebcd2ascii

# Separate two nibbles in a0 and supply both ASCII prefixes. Clobber t0.
    .global bcd2ascii_uint8
    .type   bcd2ascii_uint8, @function
bcd2ascii_uint8:
    andi    t0, a0, 240
    slli    t0, t0, 4
    andi    a0, a0, 15
    or      a0, a0, t0
    li      t0, 0x3030
    or      a0, a0, t0
    ret
    .size   bcd2ascii_uint8, .-bcd2ascii_uint8

# Collect four digits from most to least significant. Clobber t0 and t1.
    .global bcd2ascii_uint16
    .type   bcd2ascii_uint16, @function
bcd2ascii_uint16:
    slli    t0, a0, 48
    li      a0, 0
    .rept   4
    srli    t1, t0, 60
    slli    t0, t0, 4
    slli    a0, a0, 8
    or      a0, a0, t1
    .endr
    li      t0, 0x30303030
    or      a0, a0, t0
    ret
    .size   bcd2ascii_uint16, .-bcd2ascii_uint16

# Expand one zero-extended word in parallel, opening halfword, byte
# and nibble gaps successively. Save scratch for the historical APIs.
    .macro  spread reg, shift, mask
    slli    t0, \reg, \shift
    or      \reg, \reg, t0
    li      t0, \mask
    and     \reg, \reg, t0
    .endm
    .macro  expand reg
    spread  \reg, 16, 0x0000ffff0000ffff
    spread  \reg, 8, 0x00ff00ff00ff00ff
    spread  \reg, 4, 0x0f0f0f0f0f0f0f0f
    li      t0, 0x3030303030303030
    or      \reg, \reg, t0
    .endm
    .macro  wide width, legacy
    .global bcd2ascii_uint\width
    .global \legacy
    .type   bcd2ascii_uint\width, @function
    .type   \legacy, @function
bcd2ascii_uint\width:
\legacy:
    addi    sp, sp, -16
    sd      t0, 0(sp)
    .if     \width == 64
    srli    a1, a0, 32
    expand  a1
    .endif
    slli    a0, a0, 32
    srli    a0, a0, 32
    expand  a0
    ld      t0, 0(sp)
    addi    sp, sp, 16
    ret
    .size   bcd2ascii_uint\width, .-bcd2ascii_uint\width
    .size   \legacy, .-\legacy
    .endm
    wide    32, dwordbcd2ascii
    wide    64, qwordbcd2ascii

# Rotate the low field right while retaining previously placed digits.
    .macro  rotate_low bits, distance
    slli    t0, a0, (64-\bits)
    srli    t1, t0, (64-\bits+\distance)
    srli    t0, t0, (64-\bits)
    slli    t0, t0, (64-\distance)
    srli    t0, t0, (64-\bits)
    srli    a0, a0, \bits
    slli    a0, a0, \bits
    or      a0, a0, t0
    or      a0, a0, t1
    .endm
    .irp    name, bytebcd2ascii, wordbcd2ascii
    .global \name
    .type   \name, @function
\name:
    addi    sp, sp, -16
    sd      t0, 0(sp)
    sd      t1, 8(sp)
    .ifc    \name,bytebcd2ascii
    andi    a0, a0, 255
    li      t0, 0x3300
    or      a0, a0, t0
    rotate_low 16, 12
    .else
    slli    a0, a0, 48
    srli    a0, a0, 48
    li      t0, 0x33330000
    or      a0, a0, t0
    rotate_low 32, 28
    rotate_low 16, 4
    rotate_low 32, 24
    rotate_low 16, 4
    .endif
    rotate_low 8, 4
    ld      t0, 0(sp)
    ld      t1, 8(sp)
    addi    sp, sp, 16
    ret
    .size   \name, .-\name
    .endr

# Require V 1.0. Read 16 or 32 bytes at a1 and write separate high
# and low planes at a0. Clobber t0-t2, v8-v13, vl and vtype.
    .option push
    .option arch, +v
    .irp    width, 128, 256
    .global bcd2ascii_uint\width
    .type   bcd2ascii_uint\width, @function
bcd2ascii_uint\width:
    li      t0, (\width/8)
    vsetvli t1, t0, e8, m2, ta, ma
    vle8.v  v8, (a1)
    vsrl.vi v10, v8, 4
    vand.vi v12, v8, 15
    li      t2, 48
    vor.vx  v10, v10, t2
    vor.vx  v12, v12, t2
    vse8.v  v10, (a0)
    add     t0, a0, t0
    vse8.v  v12, (t0)
    ret
    .size   bcd2ascii_uint\width, .-bcd2ascii_uint\width
    .endr
    .option pop

    .section .note.GNU-stack,"",@progbits
