# =============================================================================
# Project:      asm-linux-maintenance
# File:         bcd2bin_uint128.s
# Description:  Convert 128 bits of packed decimal digits to unsigned binary.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     bcd2bin_uint128
# Input:        rdi:rsi = packed BCD, most significant half first. AVX2.
# Output:       rdx:rax = unsigned integer; each nibble must be in 0..9.
# Clobbers:     rcx, r8-r10, xmm0-xmm4 and their upper lanes, flags. Leaf.
    .global bcd2bin_uint128
    .type   bcd2bin_uint128, @function
bcd2bin_uint128:
    .cfi_startproc
    # Convert all sixteen byte pairs of digits in parallel. Each byte
    # holds at most 99, so the word multiply cannot carry between bytes.
    vmovq   %rsi, %xmm0
    vpinsrq $1, %rdi, %xmm0, %xmm0
    movl    $15, %eax
    vmovd   %eax, %xmm1
    vpbroadcastb %xmm1, %xmm1
    vpand   %xmm1, %xmm0, %xmm2
    vpsrlw  $4, %xmm0, %xmm3
    vpand   %xmm1, %xmm3, %xmm3
    movl    $10, %eax
    vmovd   %eax, %xmm4
    vpbroadcastw %xmm4, %xmm4
    vpmullw %xmm4, %xmm3, %xmm3
    vpaddb  %xmm2, %xmm3, %xmm0

    # Collapse the two eight-byte groups independently in base 100.
    # Each result is at most 10^16 - 1 and fits an unsigned quadword.
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    .set    .Lindex, 7
    .rept   8
    imulq   $100, %r8, %r8
    imulq   $100, %r9, %r9
    vpextrb $.Lindex+8, %xmm0, %ecx
    vpextrb $.Lindex, %xmm0, %r10d
    addq    %rcx, %r8
    addq    %r10, %r9
    .set    .Lindex, .Lindex-1
    .endr

    movabsq $10000000000000000, %rax
    mulq    %r8                         # Retain both halves of the product
    addq    %r9, %rax
    adcq    $0, %rdx
    ret
    .cfi_endproc
    .size   bcd2bin_uint128, .-bcd2bin_uint128

    .section .note.GNU-stack,"",@progbits
