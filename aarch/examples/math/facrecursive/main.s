// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Recursive Factorial by Agguro (2013), facrecursive and facrec.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    limit, 20
    .section .rodata
usage:
    .ascii  "Recursive Factorial - by Agguro - 2013\n"
    .ifdef  short_name
    .ascii  "Usage: facrec n\n"
    .else
    .ascii  "Usage: facrecursive n\n"
    .endif
    .ascii  "n must be an integer in [0..20]\n"
    .equ    usage_len, .-usage
    .equ    prefix_len, 0
separator:
    .ascii  "!="
    .equ    separator_len, .-separator
elapsed:
    .ascii  "\nExecution time: "
    .equ    elapsed_len, .-elapsed

    .section .text

    .p2align 2
// Factorial takes n in x0, 0 through 20. Return n! in x1:x0.
// The high half is zero throughout this range. Clobber x0-x2 and flags.
    .type   Factorial, %function
Factorial:
    .cfi_startproc
    cbnz    x0, .Lrecurse
    mov     x0, #1
    mov     x1, xzr
    ret
.Lrecurse:
    stp     x0, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset x30, -8
    sub     x0, x0, #1
    bl      Factorial
    ldp     x2, x30, [sp], #16
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    umulh   x1, x0, x2
    mul     x0, x0, x2              // Multiply by n on the return path
    ret
    .cfi_endproc
    .size   Factorial, .-Factorial

    .set    calculate, Factorial
    .include "../recursive.inc"
