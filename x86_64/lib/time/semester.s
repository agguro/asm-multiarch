# =============================================================================
# Project:      asm-linux-maintenance
# File:         semester.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Identify the six-month period of a calendar month.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     semester
# Input:        rdi = month, January 1 through December 12.
# Output:       rax = half in 1..2.
# Clobbers:     flags. Leaf without memory access.
    .global semester
    .type   semester, @function
semester:
    .cfi_startproc
    leal    1(%rdi), %eax               # Only July through December set bit 3
    shrl    $3, %eax
    incl    %eax
    ret
    .cfi_endproc
    .size   semester, .-semester

    .section .note.GNU-stack,"",@progbits
