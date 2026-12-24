# =============================================================================
# Project:      asm-linux-maintenance
# File:         popcount.s
# Description:  Count either clear or set bits of a quadword without branching.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     popcount
# Input:        rdi = value, rsi = zero for clear bits, nonzero for set bits.
# Output:       rax = count in 0..64. Requires POPCNT.
# Clobbers:     rdx, flags. Leaf; no stack or memory access.
    .global popcount
    .type   popcount, @function
popcount:
    .cfi_startproc
    xorl    %edx, %edx
    testq   %rsi, %rsi
    setz    %dl
    negq    %rdx                        # All ones only for the clear-bit query
    xorq    %rdi, %rdx
    popcntq %rdx, %rax
    ret
    .cfi_endproc
    .size   popcount, .-popcount

    .section .note.GNU-stack,"",@progbits
