# =============================================================================
# Project:      asm-linux-maintenance
# File:         avx512_addarrays.s
# Description:  Add sixteen unaligned binary32 values with ZMM registers.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     avx512_addarrays
# Input:        rdi = destination, rsi and rdx = sources.
#               Add sixteen unaligned binary32 values with ZMM registers. Requires AVX-512F.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     zmm0-zmm2 and upper vector halves.
    .global avx512_addarrays
    .type   avx512_addarrays, @function
    .balign 32
avx512_addarrays:
    vmovups (%rsi), %zmm0
    vmovups (%rdx), %zmm1
    vaddps  %zmm1, %zmm0, %zmm2
    vmovups %zmm2, (%rdi)
    vzeroupper
    ret
    .size   avx512_addarrays, .-avx512_addarrays

    .section .note.GNU-stack,"",@progbits
