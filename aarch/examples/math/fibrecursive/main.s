// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Recursive Fibonacci by Agguro (2013), fibrecursive and fibrec.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .equ    usage_len, .-usage
prefix:
    .ascii  "fib("
    .equ    prefix_len, .-prefix
separator:
    .ascii  ")="
    .equ    separator_len, .-separator
elapsed:
    .ascii  "     Execution time: "
    .equ    elapsed_len, .-elapsed

    .section .text

    .p2align 2
// Fibonacci takes x0 in [0,50] and returns F(n) in x0. Each non-base
// call saves n-1 and F(n-1) in separate slots. Clobber x0, x1 and flags.
    .type   Fibonacci, %function
Fibonacci:
    .cfi_startproc
    .ifdef  check_entry
    cmp     x0, #50                 // Boundary probe exits at first entry
    cset    w0, ne
    mov     x8, #93
    svc     #0
    .endif
    cmp     x0, #2
    b.lo    .Lbase
    stp     x29, x30, [sp, #-32]!
    .cfi_def_cfa_offset 32
    .cfi_offset x29, -32
    .cfi_offset x30, -24
    mov     x29, sp
    sub     x0, x0, #1
    str     x0, [sp, #16]
    bl      Fibonacci
    str     x0, [sp, #24]
    ldr     x0, [sp, #16]
    sub     x0, x0, #1
    bl      Fibonacci
    ldr     x1, [sp, #24]
    add     x0, x0, x1
    ldp     x29, x30, [sp], #32
    .cfi_restore x29
    .cfi_restore x30
    .cfi_def_cfa_offset 0
.Lbase:
    ret
    .cfi_endproc
    .size   Fibonacci, .-Fibonacci

    .set    calculate, Fibonacci
    .include "../recursive.inc"
