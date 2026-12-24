# =============================================================================
# Project:      asm-linux-maintenance
# File:         engine.inc
# Description:  MT19937-64 scalar expansion, two twist loops and tempering.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# Source:       Takuji Nishimura and Makoto Matsumoto, C version 2004/9/29.
# =============================================================================

    .equ    offset, 156
    .equ    matrix, 0xb5026f5aa96619e9
    .equ    multiplier, 6364136223846793005

    .section .text

    .p2align 2
# Expand the unsigned seed in a0 and mark a twist due. All routines
# use private single-instance storage and volatile registers.
    .type   init_genrand64, @function
init_genrand64:
    lla     a1, state
    sd      a0, 0(a1)
    li      a2, 1
    li      a3, multiplier
.Lfill:
    srli    t0, a0, 62
    xor     a0, a0, t0
    mul     a0, a0, a3
    add     a0, a0, a2
    slli    t2, a2, 3
    add     t2, t2, a1
    sd      a0, 0(t2)
    addi    a2, a2, 1
    li      t6, state_size
    bltu    a2, t6, .Lfill
    lla     a3, index
    sd      a2, 0(a3)
    ret
    .size   init_genrand64, .-init_genrand64

# Combine 33 high bits of the current word with 31 low bits of
# the following word. The old low bit selects the matrix correction.
    .macro  twist
    slli    t2, a2, 3
    add     t2, t2, a1
    ld      a0, 0(t2)
    slli    t2, a4, 3
    add     t2, t2, a1
    ld      a6, 0(t2)
    srli    a0, a0, 31
    slli    a0, a0, 31
    slli    a6, a6, 33
    srli    a6, a6, 33
    or      a0, a0, a6
    slli    t2, a5, 3
    add     t2, t2, a1
    ld      a6, 0(t2)
    andi    t0, a0, 1
    beqz    t0, 1f
    xor     a6, a6, a3
1:
    srli    t0, a0, 1
    xor     a0, a6, t0
    slli    t2, a2, 3
    add     t2, t2, a1
    sd      a0, 0(t2)
    addi    a2, a2, 1
    .endm
    .type   GenerateNumbers, @function
GenerateNumbers:
    lla     a1, state
    li      a2, 0
    li      a3, matrix
    .ifdef  wide
# Subtree variant wraps both indices in a single loop.
.Lword:
    addi    a4, a2, 1
    li      t6, state_size
    remu    a4, a4, t6
    addi    a5, a2, offset
    remu    a5, a5, t6
    twist
    li      t6, state_size
    bltu    a2, t6, .Lword
    .else
# Archive variant splits the loop at the wrap point. The final
# word reads the already updated first word as its successor.
.Lforward:
    addi    a4, a2, 1
    addi    a5, a2, offset
    twist
    li      t6, (state_size-offset)
    bltu    a2, t6, .Lforward
.Lwrapped:
    addi    a4, a2, 1
    addi    a5, a2, -(state_size-offset)
    twist
    li      t6, (state_size-1)
    bltu    a2, t6, .Lwrapped
    li      a4, 0
    li      a5, (offset-1)
    twist
    .endif
    ret
    .size   GenerateNumbers, .-GenerateNumbers

# Return a tempered quadword in a0. Index 313 requests the archive
# fallback seed, while index 312 needs only a fresh twist.
    .type   ExtractNumber, @function
    .set    genrand64_int64, ExtractNumber
ExtractNumber:
    lla     t0, index
    ld      a2, 0(t0)
    li      t6, state_size
    bltu    a2, t6, .Lextract
    addi    sp, sp, -16
    sd      t0, 0(sp)
    sd      ra, 8(sp)
    li      t6, (state_size+1)
    bne     a2, t6, .Lrefresh
    li      a0, 5489
    call    init_genrand64
.Lrefresh:
    call    GenerateNumbers
    ld      t0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    li      a2, 0
.Lextract:
    lla     a1, state
    slli    t2, a2, 3
    add     t2, t2, a1
    ld      a0, 0(t2)
    addi    a2, a2, 1
    sd      a2, 0(t0)
    li      a3, 0x5555555555555555
    srli    t0, a0, 29
    and     a3, a3, t0
    xor     a0, a0, a3
    li      a3, 0x71d67fffeda60000
    slli    t0, a0, 17
    and     a3, a3, t0
    xor     a0, a0, a3
    li      a3, 0xfff7eee000000000
    slli    t0, a0, 37
    and     a3, a3, t0
    xor     a0, a0, a3
    srli    t0, a0, 43
    xor     a0, a0, t0
    ret
    .size   ExtractNumber, .-ExtractNumber
