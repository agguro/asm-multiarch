# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx2_addarrays.s
# Description:  Add eight unaligned 32-bit integers modulo 2^32.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     avx2_addarrays
# Input:        rdi = destination, rsi and rdx = sources.
#               Add eight unaligned 32-bit integers modulo 2^32. Requires AVX2.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     ymm0-ymm2 and upper vector halves.
    .global avx2_addarrays
    .type   avx2_addarrays, @function
    .balign 32
avx2_addarrays:
    vmovdqu (%rsi), %ymm0
    vmovdqu (%rdx), %ymm1
    vpaddd  %ymm1, %ymm0, %ymm2
    vmovdqu %ymm2, (%rdi)
    vzeroupper
    ret
    .size   avx2_addarrays, .-avx2_addarrays

    .section .note.GNU-stack,"",@progbits
