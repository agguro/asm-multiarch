# =============================================================================
# Project:      asm-linux-maintenance
# File:         bin2bcd_lanes.s
# Author:       Aguas Guerreiro Roberto (agguro), original table variants
# Description:  Extract one decimal units digit per independent unsigned word.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .balign 32
.Lten:
    .fill   16, 2, 10
.Lreciprocal:
    .fill   16, 2, 0xcccd

    .section .text

# Compute x - 10 * floor(x * 0xcccd / 2^19) independently in every lane.
    .macro units input, reciprocal, quotient, ten
    vpmulhuw \reciprocal, \input, \quotient
    vpsrlw  $3, \quotient, \quotient
    vpmullw \ten, \quotient, \quotient
    vpsubw  \quotient, \input, \input
    .endm

# Function:     bin2bcd_uint128
# Input:        AVX2, rdi:rsi = eight unsigned 16-bit lanes (high:low).
# Output:       rdx:rax = eight units digits in unchanged lane positions.
# Clobbers:     xmm0-xmm3 and their upper lanes. No stack or memory access.
    .global bin2bcd_uint128
    .type   bin2bcd_uint128, @function
bin2bcd_uint128:
    .cfi_startproc
    vmovq   %rsi, %xmm0
    vpinsrq $1, %rdi, %xmm0, %xmm0
    movl    $0xcccd, %eax
    vmovd   %eax, %xmm1
    vpbroadcastw %xmm1, %xmm1
    movl    $10, %eax
    vmovd   %eax, %xmm3
    vpbroadcastw %xmm3, %xmm3
    units   %xmm0, %xmm1, %xmm2, %xmm3
    vmovq   %xmm0, %rax
    vpextrq $1, %xmm0, %rdx
    ret
    .cfi_endproc
    .size   bin2bcd_uint128, .-bin2bcd_uint128

# Function:     bin2bcd_uint128_table
# Input:        AVX, rdi:rsi = eight unsigned 16-bit lanes.
# Output:       rdx:rax = units digits, preserving lane order.
# Clobbers:     xmm0-xmm2 and their upper lanes. Reads aligned constants.
    .global bin2bcd_uint128_table
    .type   bin2bcd_uint128_table, @function
bin2bcd_uint128_table:
    .cfi_startproc
    vmovq   %rsi, %xmm0
    vpinsrq $1, %rdi, %xmm0, %xmm0
    # Keep the original RIP-relative constant strategy as an alternative.
    vmovdqa .Lreciprocal(%rip), %xmm1
    units   %xmm0, %xmm1, %xmm2, .Lten(%rip)
    vmovq   %xmm0, %rax
    vpextrq $1, %xmm0, %rdx
    ret
    .cfi_endproc
    .size   bin2bcd_uint128_table, .-bin2bcd_uint128_table

# Function:     bin2bcd_uint256
# Input:        AVX2, ymm0 = sixteen unsigned words; rdi = 32 writable bytes.
# Output:       Store one units digit per word in lane order, unaligned OK.
# Clobbers:     rax, ymm0-ymm3 and upper vector state. Leaf, no stack access.
    .global bin2bcd_uint256
    .type   bin2bcd_uint256, @function
bin2bcd_uint256:
    .cfi_startproc
    movl    $0xcccd, %eax
    vmovd   %eax, %xmm1
    vpbroadcastw %xmm1, %ymm1
    movl    $10, %eax
    vmovd   %eax, %xmm3
    vpbroadcastw %xmm3, %ymm3
    units   %ymm0, %ymm1, %ymm2, %ymm3
    vmovdqu %ymm0, (%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bin2bcd_uint256, .-bin2bcd_uint256

# Function:     bin2bcd_uint256_table
# Input:        AVX2, ymm0 = sixteen unsigned words; rdi = 32 writable bytes.
# Output:       Store one units digit per word in lane order, unaligned OK.
# Clobbers:     ymm0-ymm2 and upper vector state. Reads aligned constants.
    .global bin2bcd_uint256_table
    .type   bin2bcd_uint256_table, @function
bin2bcd_uint256_table:
    .cfi_startproc
    vmovdqa .Lreciprocal(%rip), %ymm1
    units   %ymm0, %ymm1, %ymm2, .Lten(%rip)
    vmovdqu %ymm0, (%rdi)
    vzeroupper
    ret
    .cfi_endproc
    .size   bin2bcd_uint256_table, .-bin2bcd_uint256_table

    .section .note.GNU-stack,"",@progbits
