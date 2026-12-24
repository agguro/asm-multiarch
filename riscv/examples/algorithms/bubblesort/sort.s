# =============================================================================
# Project:      asm-linux-maintenance
# File:         sort.s
# Author:       Agguro (original demonstration, 2012)
# Description:  Preserve all three pass bounds and the XOR exchange.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .if     STEP < 0 || STEP > 2
    .error  "STEP must be 0, 1 or 2"
    .endif

    .section .text
    .p2align 2

# Assemble little-endian pairs bytewise when LD alignment is unavailable.
    .macro  load_bytes dest, base
    li      \dest, 0
    .irp    i, 7, 6, 5, 4, 3, 2, 1, 0
    lbu     t4, \base+\i(a6)
    slli    \dest, \dest, 8
    or      \dest, \dest, t4
    .endr
    .endm
    .macro  store_bytes src, base
    .irp    i, 0, 1, 2, 3, 4, 5, 6, 7
    sb      \src, \base+\i(a6)
    srli    \src, \src, 8
    .endr
    .endm

# bubble_sort sorts a1 signed 64-bit elements at writable a0, stably.
# Empty arrays permit null. Return comparisons in a0 and swaps in a1,
# modulo 2^64. Clobber a0-a7 and t0-t4. No allocation or error return.
    .global bubble_sort
    .type   bubble_sort, @function
bubble_sort:
    mv      a2, a0
    mv      a3, a1                  # Exclusive bound on right index
    andi    t2, a2, 7
    li      a0, 0
    li      a1, 0
    li      t3, 2
    bltu    a3, t3, .Ldone
.Lpass:
    li      a4, 1
    li      a5, 0                   # Swap flag or last right index
    mv      a6, a2
.Lpair:
    bnez    t2, .Lunaligned
    ld      a7, 0(a6)
    ld      t0, 8(a6)
    j       .Lcompare
.Lunaligned:
    load_bytes a7, 0
    load_bytes t0, 8
.Lcompare:
    addi    a0, a0, 1
    ble     a7, t0, .Ladvance
    xor     a7, a7, t0
    xor     t0, a7, t0
    xor     a7, a7, t0
    bnez    t2, .Lbytes
    sd      a7, 0(a6)
    sd      t0, 8(a6)
    j       .Lswapped
.Lbytes:
    store_bytes a7, 0
    store_bytes t0, 8
.Lswapped:
    addi    a1, a1, 1
    .if     STEP == 2
    mv      a5, a4
    .else
    li      a5, 1
    .endif
.Ladvance:
    addi    a6, a6, 8               # Overlap one element
    addi    a4, a4, 1
    bltu    a4, a3, .Lpair
    beqz    a5, .Ldone
    .if     STEP == 1
    addi    a3, a3, -1              # One more maximum has settled.
    .elseif STEP == 2
    mv      a3, a5                  # The suffix from this index is final.
    .endif
    bgeu    a3, t3, .Lpass
.Ldone:
    ret
    .size   bubble_sort, .-bubble_sort

    .section .note.GNU-stack,"",@progbits
