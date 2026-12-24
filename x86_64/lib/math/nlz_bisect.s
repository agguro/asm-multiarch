# =============================================================================
# Project:      asm-linux-maintenance
# File:         nlz_bisect.s
# Description:  Count leading zeros by bisecting the remaining bit range.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# Source:       Josephus archive, citing Hacker's Delight, second edition.
# =============================================================================

    .section .text

# Function:     nlz_bisect
# Input:        rdi = unsigned quadword; no POPCNT required.
# Output:       rax = leading zero count in 0..64.
# Clobbers:     rcx, rdx, r8, flags. Leaf without memory access.
    .global nlz_bisect
    .type   nlz_bisect, @function
nlz_bisect:
    .cfi_startproc
    movl    $64, %eax
    cmpq    $2, %rdi
    ja      .Lsearch                     # Unsigned: bit 63 can be set
    subq    %rdi, %rax                   # Direct answers for 0, 1, 2
    ret
.Lsearch:
    xorl    %eax, %eax
    movq    %rdi, %r8
    movl    $32, %ecx
    movabsq $0xffffffff00000000, %rdx
.Lhalf:
    testq   %rdx, %r8
    jnz     .Lnarrow
    addq    %rcx, %rax
    shlq    %cl, %r8                     # Discard only a known-zero prefix
.Lnarrow:
    shrq    $1, %rcx
    shlq    %cl, %rdx
    testl   %ecx, %ecx
    jnz     .Lhalf
    ret
    .cfi_endproc
    .size   nlz_bisect, .-nlz_bisect

    .section .note.GNU-stack,"",@progbits
