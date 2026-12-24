# =============================================================================
# Project:      asm-linux-maintenance
# File:         quadrimester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the four-month period of a calendar month.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     quadrimester
# Input:        rdi = month, January 1 through December 12.
# Output:       rax = period in 1..3.
# Clobbers:     flags. Leaf without memory access.
    .global quadrimester
    .type   quadrimester, @function
quadrimester:
    .cfi_startproc
    leal    -1(%rdi), %eax              # Zero-based groups start at 0, 4 and 8
    shrl    $2, %eax
    incl    %eax
    ret
    .cfi_endproc
    .size   quadrimester, .-quadrimester

    .section .note.GNU-stack,"",@progbits
