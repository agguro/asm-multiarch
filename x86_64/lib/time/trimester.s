# =============================================================================
# Project:      asm-linux-maintenance
# File:         trimester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the three-month period of a calendar month.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     trimester
# Input:        rdi = month, January 1 through December 12.
# Output:       rax = quarter in 1..4.
# Clobbers:     rcx, flags. Leaf without memory access.
    .global trimester
    .type   trimester, @function
trimester:
    .cfi_startproc
    leal    1(%rdi), %ecx
    shrl    $3, %ecx                    # Add two only for the second half
    leal    (%rdi,%rcx,2), %eax         # Cross multiples of four at 4, 7, 10
    shrl    $2, %eax
    incl    %eax
    ret
    .cfi_endproc
    .size   trimester, .-trimester

    .section .note.GNU-stack,"",@progbits
