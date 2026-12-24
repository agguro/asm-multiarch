# =============================================================================
# Project:      asm-linux-maintenance
# File:         addarrays.s
# Description:  Add two aligned eight-float vectors with AVX.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     AddArrays
# Input:        rdi = destination, rsi and rdx = sources. Each points to
#               eight floats at a 32-byte boundary. Requires usable AVX.
# Output:       Eight packed sums. Either source may also be the destination.
# Clobbers:     ymm0-ymm2 and upper vector halves via vzeroupper.
    .global AddArrays
    .type   AddArrays, @function
    .balign 32
AddArrays:
    vmovaps (%rsi), %ymm0
    vmovaps (%rdx), %ymm1
    vaddps  %ymm1, %ymm0, %ymm2
    vmovaps %ymm2, (%rdi)
    vzeroupper
    ret
    .size   AddArrays, .-AddArrays

    .section .note.GNU-stack,"",@progbits
