# =============================================================================
# Project:      asm-linux-maintenance
# File:         weekend.s
# Author:       Aguas Guerreiro Roberto (agguro)
# Description:  Recognize Saturday and Sunday in ISO weekday numbering.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     is_weekend
# Input:        rdi = ISO weekday, Monday 1 through Sunday 7.
# Output:       rax = one for Saturday or Sunday, otherwise zero.
# Clobbers:     flags. Leaf without memory access.
    .global is_weekend
    .type   is_weekend, @function
is_weekend:
    .cfi_startproc
    leal    2(%rdi), %eax               # Only 6 and 7 reach eight after bias
    shrl    $3, %eax
    ret
    .cfi_endproc
    .size   is_weekend, .-is_weekend

    .section .note.GNU-stack,"",@progbits
