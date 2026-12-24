# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursive Fibonacci by Agguro (2013), fibrecursive and fibrec.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    limit, 50
    .section .rodata
usage:
    .ifdef  short_name
    .ascii  "Recursive Fibonacci - by Agguro - 2013\n"
    .ascii  "Usage: fibrec n, where n must be an integer in [0..50]\n"
    .else
    .ascii  "Recursive Fibonacci (recursion) - by Agguro - 2013\n"
    .ascii  "Usage: fibrecursive n,where n must be an integer in [0..50]\n"
    .endif
usage_end:
prefix:
    .ascii  "fib("
prefix_end:
separator:
    .ascii  ")="
separator_end:
elapsed:
    .ascii  "     Execution time: "
elapsed_end:

    .section .text

    .p2align 2
# Fibonacci takes a0 in [0,50] and returns F(n) in a0. Each non-base
# call saves n-1 and F(n-1) in separate slots. Clobber a0, a1 and t6.
    .type   Fibonacci, @function
Fibonacci:
    .cfi_startproc
    .ifdef  check_entry
    li      t6, 50
    sub     a0, a0, t6
    snez    a0, a0
    li      a7, 93
    ecall
    .endif
    li      t6, 2
    bltu    a0, t6, .Lbase
    addi    sp, sp, -32
    sd      ra, 8(sp)
    .cfi_def_cfa_offset 32
    .cfi_offset ra, -24
    addi    a0, a0, -1
    sd      a0, 16(sp)
    call    Fibonacci
    sd      a0, 24(sp)
    ld      a0, 16(sp)
    addi    a0, a0, -1
    call    Fibonacci
    ld      a1, 24(sp)
    add     a0, a0, a1
    ld      ra, 8(sp)
    addi    sp, sp, 32
    .cfi_restore ra
    .cfi_def_cfa_offset 0
.Lbase:
    ret
    .cfi_endproc
    .size   Fibonacci, .-Fibonacci

    .set    calculate, Fibonacci
    .include "../recursive.inc"
