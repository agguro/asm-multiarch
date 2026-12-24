# =============================================================================
# Project:      asm-linux-maintenance
# File:         constant.inc
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  The tui/pseudo_random/libchaos constant hook.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     _do_math
# Input:        None. The dummy hook ignores the stored seed.
# Output:       rax = fixed test pattern.
# Clobbers:     None beyond the result.
    .global _do_math
    .type   _do_math, @function
_do_math:
    movabsq $0xdeadbeefcafebabe, %rax
    ret
    .size   _do_math, .-_do_math
