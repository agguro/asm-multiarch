# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx_addarrays.s
# Description:  Add eight unaligned binary32 values with YMM registers.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     avx_addarrays
# Input:        rdi = destination, rsi and rdx = sources.
#               Add eight unaligned binary32 values with YMM registers. Requires AVX.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     ymm0-ymm2 and upper vector halves.
    .global avx_addarrays
    .type   avx_addarrays, @function
    .balign 32
avx_addarrays:
    vmovups (%rsi), %ymm0
    vmovups (%rdx), %ymm1
    vaddps  %ymm1, %ymm0, %ymm2
    vmovups %ymm2, (%rdi)
    vzeroupper
    ret
    .size   avx_addarrays, .-avx_addarrays

    .section .note.GNU-stack,"",@progbits
