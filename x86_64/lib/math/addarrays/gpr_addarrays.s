# =============================================================================
# Project:      asm-linux-maintenance
# File:         gpr_addarrays.s
# Description:  Add 64-bit integers modulo 2^64 with general registers.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .text

# Function:     gpr_addarrays
# Input:        rdi = destination, rsi and rdx = sources, rcx = size_t count.
#               Add 64-bit integers modulo 2^64 with general registers. Requires AMD64.
# Output:       Store sums in order. Exact aliasing is supported.
# Clobbers:     rdi, rsi, rdx, rcx, rax and flags.
    .global gpr_addarrays
    .type   gpr_addarrays, @function
    .balign 32
gpr_addarrays:
    testq   %rcx, %rcx
    jz      .Ldone
.Lloop:
    movq    (%rsi), %rax
    addq    (%rdx), %rax
    movq    %rax, (%rdi)
    addq    $8, %rsi
    addq    $8, %rdx
    addq    $8, %rdi
    decq    %rcx
    jnz     .Lloop
.Ldone:
    ret
    .size   gpr_addarrays, .-gpr_addarrays

    .section .note.GNU-stack,"",@progbits
