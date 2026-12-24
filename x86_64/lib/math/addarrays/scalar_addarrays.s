# =============================================================================
# Project:      asm-linux-maintenance
# File:         scalar_addarrays.s
# Description:  Add binary32 elements one at a time with VADDSS.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     scalar_addarrays
# Input:        rdi = destination, rsi and rdx = sources, rcx = size_t count.
#               Add binary32 elements one at a time with VADDSS. Requires AVX.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     rdi, rsi, rdx, rcx, xmm0-xmm1, their upper halves and flags.
    .global scalar_addarrays
    .type   scalar_addarrays, @function
    .balign 32
scalar_addarrays:
    testq   %rcx, %rcx
    jz      .Ldone
.Lloop:
    vmovss  (%rsi), %xmm0
    vaddss  (%rdx), %xmm0, %xmm1
    vmovss  %xmm1, (%rdi)
    addq    $4, %rsi
    addq    $4, %rdx
    addq    $4, %rdi
    decq    %rcx
    jnz     .Lloop
.Ldone:
    ret
    .size   scalar_addarrays, .-scalar_addarrays

    .section .note.GNU-stack,"",@progbits
