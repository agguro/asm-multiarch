# =============================================================================
# Project:      asm-linux-maintenance
# File:         u64tohex.s
# Description:  Format uppercase hexadecimal digits with a lowercase 0x prefix.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2
# u64tohex takes unsigned a0, writable buffer a1 and capacity a2.
# Return zero in a0, start in a1 and byte length in a2, without a NUL.
# Short buffers return 1, preserve a1 and a2 and may contain low digits.
# Clobber a0-a6. Leaf with no stack or alignment requirements.
    .global u64tohex
    .type   u64tohex, @function
u64tohex:
    .cfi_startproc
    add     a3, a1, a2
    mv      a4, a3
.Ldigit:
    beq     a4, a1, .Lshort
    andi    a5, a0, 15
    li      a6, 10
    bltu    a5, a6, .Lnumeric
    addi    a5, a5, 7               # Bridge the gap between 9 and A
.Lnumeric:
    addi    a5, a5, 48
    addi    a4, a4, -1
    sb      a5, 0(a4)
    srli    a0, a0, 4
    bnez    a0, .Ldigit
    sub     a5, a4, a1
    li      a6, 2
    bltu    a5, a6, .Lshort
    addi    a4, a4, -2              # Prefix may start at an odd address
    li      a5, 48
    sb      a5, 0(a4)
    li      a5, 120
    sb      a5, 1(a4)
    mv      a1, a4
    sub     a2, a3, a4
    ret
.Lshort:
    li      a0, 1
    ret
    .cfi_endproc
    .size   u64tohex, .-u64tohex

    .section .note.GNU-stack,"",@progbits
