# =============================================================================
# Project:      asm-linux-maintenance
# File:         sse_addarrays.s
# Description:  Add four 16-byte-aligned binary32 elements with VEX XMM instructions.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     sse_addarrays
# Input:        rdi = destination, rsi and rdx = sources.
#               Add four 16-byte-aligned binary32 elements with VEX XMM instructions. Requires AVX.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     xmm0-xmm2 and their upper halves.
    .global sse_addarrays
    .type   sse_addarrays, @function
    .balign 32
sse_addarrays:
    vmovaps (%rsi), %xmm0
    vmovaps (%rdx), %xmm1
    vaddps  %xmm1, %xmm0, %xmm2
    vmovaps %xmm2, (%rdi)
    ret
    .size   sse_addarrays, .-sse_addarrays

    .section .note.GNU-stack,"",@progbits
