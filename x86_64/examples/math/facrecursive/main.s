# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursive Factorial by Agguro (2013), facrecursive and facrec.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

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

# Function:     Factorial
# Input:        rax = n in [0,20].
# Output:       rdx:rax = n! (high half always zero within this domain).
# Clobbers:     rcx, flags.
    .type   Factorial, @function
Factorial:
    testq   %rax, %rax
    jnz     .Lrecurse
    movl    $1, %eax
    xorl    %edx, %edx
    ret
.Lrecurse:
    pushq   %rax                        # Save n and align the recursive call
    decq    %rax
    call    Factorial
    popq    %rcx
    imulq   %rcx                        # n times the returned (n-1)!
    ret
    .size   Factorial, .-Factorial

    .set    calculate, Factorial
    .include "../recursive.inc"
