# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursive Fibonacci by Agguro (2013), fibrecursive and fibrec.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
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

# Function:     Fibonacci
# Input:        rax = n in [0,50]. Time grows exponentially.
# Output:       rax = F(n) with F(0) = 0 and F(1) = 1.
# Clobbers:     flags.
    .type   Fibonacci, @function
Fibonacci:
    cmpq    $2, %rax
    jb      .Lbase
    pushq   %rbp
    movq    %rsp, %rbp
    subq    $16, %rsp                   # n-1 and F(n-1) survive nested calls
    decq    %rax
    movq    %rax, (%rsp)
    call    Fibonacci
    movq    %rax, 8(%rsp)
    movq    (%rsp), %rax
    decq    %rax
    call    Fibonacci
    addq    8(%rsp), %rax               # Use F(n-2) directly from rax
    leave
.Lbase:
    ret
    .size   Fibonacci, .-Fibonacci

    .set    calculate, Fibonacci
    .include "../recursive.inc"
