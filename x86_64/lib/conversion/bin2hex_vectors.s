# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2hex_vectors.s
# Author:       Aguas Guerreiro Roberto (agguro), original table versions
# Description:  Convert SIMD bytes into planar or interleaved uppercase hex.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .balign 32
.Lmask:
    .fill   32, 1, 15
.Lzero:
    .fill   32, 1, 48
.Lnine:
    .fill   32, 1, 57
.Ladjust:
    .fill   32, 1, 7

    .section .text

# Split each byte into two lanes and add seven only above ASCII '9'.
# All comparisons are signed-safe because operands are in 0x30..0x3f.
    .macro planes input, high, low, tmp, mask, zero, nine, adjust
    vpand   \mask, \input, \low
    vpsrlw  $4, \input, \high
    vpand   \mask, \high, \high
    vpaddb  \zero, \low, \low
    vpaddb  \zero, \high, \high
    vpcmpgtb \nine, \low, \tmp
    vpand   \adjust, \tmp, \tmp
    vpaddb  \tmp, \low, \low
    vpcmpgtb \nine, \high, \tmp
    vpand   \adjust, \tmp, \tmp
    vpaddb  \tmp, \high, \high
    .endm

# Materialize constants via broadcasts without loading data from memory.
    .macro constants mask, zero, nine, adjust
    movl    $15, %eax
    vmovd   %eax, %xmm3
    vpbroadcastb %xmm3, \mask
    movl    $48, %eax
    vmovd   %eax, %xmm4
    vpbroadcastb %xmm4, \zero
    movl    $57, %eax
    vmovd   %eax, %xmm5
    vpbroadcastb %xmm5, \nine
    movl    $7, %eax
    vmovd   %eax, %xmm6
    vpbroadcastb %xmm6, \adjust
    .endm

    .macro split128
    constants %xmm3, %xmm4, %xmm5, %xmm6
    planes  %xmm0, %xmm1, %xmm2, %xmm7, %xmm3, %xmm4, %xmm5, %xmm6
    .endm

    .macro split256
    constants %ymm3, %ymm4, %ymm5, %ymm6
    planes  %ymm0, %ymm1, %ymm2, %ymm7, %ymm3, %ymm4, %ymm5, %ymm6
    .endm

# Function:     bin2hexascii_uint128
# Input:        AVX2, xmm0 = sixteen bytes; rdi = 32 writable bytes.
# Output:       High digits followed by low digits, lane order; no NUL.
# Clobbers:     rax, xmm1-xmm7 and their upper lanes. No stack access.
    .global bin2hexascii_uint128
    .type   bin2hexascii_uint128, @function
bin2hexascii_uint128:
    .cfi_startproc
    split128
    vmovdqu %xmm1, (%rdi)
    vmovdqu %xmm2, 16(%rdi)
    ret
    .cfi_endproc
    .size   bin2hexascii_uint128, .-bin2hexascii_uint128

# Function:     bin2hexascii_uint256
# Input:        AVX2, ymm0 = 32 bytes; rdi = 64 writable bytes.
# Output:       High digits followed by low digits, lane order; no NUL.
# Clobbers:     rax, ymm1-ymm7 and upper vector state. No stack access.
    .global bin2hexascii_uint256
    .type   bin2hexascii_uint256, @function
bin2hexascii_uint256:
    .cfi_startproc
    split256
    vmovdqu %ymm1, (%rdi)
    vmovdqu %ymm2, 32(%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bin2hexascii_uint256, .-bin2hexascii_uint256

# Function:     bin2hexascii_uint128_table
# Input:        AVX, xmm0 = sixteen bytes; rdi = 32 writable bytes.
# Output:       High digits followed by low digits, no NUL.
# Clobbers:     xmm1-xmm3 and their upper lanes. Reads aligned constants.
    .global bin2hexascii_uint128_table
    .type   bin2hexascii_uint128_table, @function
bin2hexascii_uint128_table:
    .cfi_startproc
    planes  %xmm0, %xmm1, %xmm2, %xmm3, .Lmask(%rip), .Lzero(%rip), .Lnine(%rip), .Ladjust(%rip)
    vmovdqu %xmm1, (%rdi)
    vmovdqu %xmm2, 16(%rdi)
    ret
    .cfi_endproc
    .size   bin2hexascii_uint128_table, .-bin2hexascii_uint128_table

# Function:     bin2hexascii_uint256_table
# Input:        AVX2, ymm0 = 32 bytes; rdi = 64 writable bytes.
# Output:       High digits followed by low digits, no NUL.
# Clobbers:     ymm1-ymm3 and upper vector state. Reads aligned constants.
    .global bin2hexascii_uint256_table
    .type   bin2hexascii_uint256_table, @function
bin2hexascii_uint256_table:
    .cfi_startproc
    planes  %ymm0, %ymm1, %ymm2, %ymm3, .Lmask(%rip), .Lzero(%rip), .Lnine(%rip), .Ladjust(%rip)
    vmovdqu %ymm1, (%rdi)
    vmovdqu %ymm2, 32(%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bin2hexascii_uint256_table, .-bin2hexascii_uint256_table

# Function:     bin2hex_uint128
# Input:        AVX2, rdx:rax = sixteen bytes; rdi = 32 writable bytes.
# Output:       Two adjacent digits per byte starting at al, no NUL.
# Clobbers:     rax, xmm0-xmm7 and their upper lanes. No stack access.
    .global bin2hex_uint128
    .type   bin2hex_uint128, @function
bin2hex_uint128:
    .cfi_startproc
    vmovq   %rax, %xmm0
    vpinsrq $1, %rdx, %xmm0, %xmm0
    split128
    vpunpcklbw %xmm2, %xmm1, %xmm0
    vpunpckhbw %xmm2, %xmm1, %xmm3
    vmovdqu %xmm0, (%rdi)
    vmovdqu %xmm3, 16(%rdi)
    ret
    .cfi_endproc
    .size   bin2hex_uint128, .-bin2hex_uint128

# Function:     bin2hex_uint256
# Input:        AVX2, ymm0 = 32 bytes; rdi = 64 writable bytes.
# Output:       Two adjacent digits per byte in input lane order, no NUL.
# Clobbers:     rax, ymm0-ymm7 and upper vector state. No stack access.
    .global bin2hex_uint256
    .type   bin2hex_uint256, @function
bin2hex_uint256:
    .cfi_startproc
    split256
    vpunpcklbw %ymm2, %ymm1, %ymm0
    vpunpckhbw %ymm2, %ymm1, %ymm3
    # Unpack is lane-local: combine the two low halves, then both highs.
    vperm2i128 $0x20, %ymm3, %ymm0, %ymm4
    vperm2i128 $0x31, %ymm3, %ymm0, %ymm5
    vmovdqu %ymm4, (%rdi)
    vmovdqu %ymm5, 32(%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bin2hex_uint256, .-bin2hex_uint256

    .section .note.GNU-stack,"",@progbits
