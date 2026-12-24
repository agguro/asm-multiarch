# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint64.s
# Author: Aguas Guerreiro Roberto (agguro)
# Description:  Convert 64 bits of packed decimal digits to unsigned binary.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bcd2bin_uint64
# Input:        Low 64 bits of rdi, each nibble in 0..9.
# Output:       rax = unsigned integer. No validation or error return.
# Clobbers:     rcx, r8, rflags. No memory or stack use.
    .global bcd2bin_uint64
    .type   bcd2bin_uint64, @function
bcd2bin_uint64:
    .cfi_startproc
    # Rotate each most significant digit down in turn. Two LEAs compute
    # accumulator * 10 + digit, with no division or data-dependent branch.
    xorl    %eax, %eax
    .set    .Lblock, 0
    .rept   2
    .rept   8
    rolq    $4, %rdi
    movl    %edi, %ecx
    andl    $15, %ecx
    leal    (%rax,%rax,4), %eax
    leal    (%rcx,%rax,2), %eax
    .endr
    # Each eight-digit block fits in a dword. Retain the first in r8
    # and reuse the same unrolled reduction for the low half.
    .if     .Lblock == 0
    movq    %rax, %r8
    xorl    %eax, %eax
    .endif
    .set    .Lblock, 1
    .endr
    imulq   $100000000, %r8, %r8
    addq    %r8, %rax
    ret
    .cfi_endproc
    .size   bcd2bin_uint64, .-bcd2bin_uint64

    .section .note.GNU-stack,"",@progbits
